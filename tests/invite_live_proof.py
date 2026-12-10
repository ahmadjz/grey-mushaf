"""Run local Android and Chrome proofs; never accesses the VPS."""
import email
import json
import os
from pathlib import Path
import re
import subprocess
import threading
import time

from invite_support import LocalPB, PASSWORD, ROOT
from playwright.sync_api import expect, sync_playwright

OUT = ROOT / 'docs/runs/shots'
FLUTTER = '/home/ahmadjz/development/flutter/bin/flutter'
ADB = '/home/ahmadjz/Android/Sdk/platform-tools/adb'
STAGE = OUT / 'invite-web'
os.environ['MUSHAF_WEB_DIR'] = str(STAGE)
pb = LocalPB()
(STAGE / 'private/mushaf').mkdir(parents=True, exist_ok=True)
(STAGE / 'private/mushaf/proof.json').write_text('{}')
identifiers = []


def run(command, log_name, cwd=ROOT, env=None):
    path = OUT / log_name
    with path.open('w') as log:
        result = subprocess.run(command, cwd=cwd, env=env or os.environ, stdout=log, stderr=subprocess.STDOUT)
    print(f'{log_name}: exit={result.returncode}', flush=True)
    if result.returncode:
        print('\n'.join(path.read_text().splitlines()[-50:]), flush=True)
        raise RuntimeError(log_name)


def local_renderer(context):
    # Use the renderer shipped with this build, avoiding external CDN failures.
    def serve(route):
        relative = route.request.url.split('/flutter-canvaskit/', 1)[1].split('/', 1)[1]
        route.fulfill(path=str(STAGE / 'public/canvaskit' / relative),
            headers={'Access-Control-Allow-Origin': '*'})
    context.route('https://www.gstatic.com/flutter-canvaskit/**', serve)


def browser_shot(page, name):
    raw = OUT / f'invite-chrome-{name}.png'
    page.screenshot(path=str(raw))
    subprocess.run(['magick', str(raw), '-resize', '720x720>',
        str(OUT / f'invite-chrome-{name}-preview.png')], check=True)


def mail_token(marker, recipient):
    for _ in range(100):
        for raw in reversed(pb.smtp.messages):
            message = email.message_from_bytes(raw)
            if recipient not in str(message['To']): continue
            part = next(p for p in message.walk() if p.get_content_type() == 'text/html')
            match = re.search(re.escape(marker) + r'#([^"<>\s]+)', part.get_payload(decode=True).decode())
            if match: return match[1]
        time.sleep(.1)
    raise AssertionError('missing captured mail')


def capture_android(stop):
    log = OUT / 'invite-emulator.log'
    captured = set()
    while not stop.is_set():
        text = log.read_text(errors='replace') if log.exists() else ''
        for phase in re.findall(r'INVITE_SHOT (invite|signup|resend|forgot)', text):
            if phase in captured: continue
            captured.add(phase)
            raw = OUT / f'invite-android-{phase}-raw.png'
            with raw.open('wb') as output:
                subprocess.run([ADB, '-s', 'emulator-5554', 'exec-out', 'screencap', '-p'], stdout=output, check=True)
            subprocess.run(['magick', str(raw), '-resize', '720x720>', str(OUT / f'invite-android-{phase}-preview.png')], check=True)
        stop.wait(.2)


try:
    # The normal production staging split keeps all mushaf assets private.
    env = {**os.environ, 'PATH': '/home/ahmadjz/development/flutter/bin:' + os.environ['PATH'], 'SYNC_URL': pb.base}
    run(['bash', 'scripts/deploy_web.sh', str(STAGE)], 'invite-web-build.log', env=env)
    stop = threading.Event()
    watcher = threading.Thread(target=capture_android, args=(stop,), daemon=True); watcher.start()
    try:
        run(['heavy', FLUTTER, 'drive', '-d', 'emulator-5554', '--driver=test_driver/proof_driver.dart',
            '--target=integration_test/invite_auth_proof_test.dart',
            '--dart-define=SYNC_URL=' + pb.base.replace('127.0.0.1', '10.0.2.2')],
            'invite-emulator.log', ROOT / 'app', {**os.environ, 'PROOF_OUT': str(OUT / 'invite-emulator.json')})
    finally:
        stop.set(); watcher.join()
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path='/usr/bin/google-chrome', headless=True,
            args=['--no-sandbox', '--disable-dev-shm-usage'])
        context = browser.new_context(viewport={'width': 720, 'height': 1000})
        local_renderer(context)
        page = context.new_page()
        private = []; csp = []
        page.on('request', lambda request: private.append(request.url) if '/assets/assets/' in request.url else None)
        page.on('console', lambda message: csp.append(message.text) if 'Content Security Policy' in message.text else None)
        # Prove both real email landing pages first, including the emulator-created account.
        for reset in [False, True]:
            marker = '/auth/reset-password' if reset else '/auth/verify'
            token = mail_token(marker, 'emulator@test.local')
            page.goto(pb.base + marker + '#' + token)
            page.wait_for_function('location.hash === ""')
            if reset:
                page.locator('#password').fill('replacement-password-123')
                page.locator('#confirm').fill('replacement-password-123')
            page.locator('#submit').click()
            page.locator('#message').filter(has_text='تم تعيين' if reset else 'تم تفعيل').wait_for()
            assert context.cookies() == []
            browser_shot(page, 'reset' if reset else 'verify')
            print(f'Chrome {marker}: POST success, token stripped, no session', flush=True)
        assert not private and not csp
        # Flutter semantics are enabled explicitly to exercise the actual browser controls.
        def shell():
            page.goto(pb.base)
            page.locator('flt-semantics-placeholder').evaluate('(element) => element.click()')
            page.get_by_role('textbox', name='البريد الإلكتروني').wait_for()
        def enter(field, value):
            # Flutter's semantics input needs real focus and keyboard events.
            field.click()
            expect(field).to_be_focused()
            # Allow Flutter to finish applying focus before the first keystroke.
            field.page.wait_for_timeout(250)
            field.press('ControlOrMeta+A')
            field.press_sequentially(value, delay=80)
            expect(field).to_have_value(value)

        shell()
        enter(page.get_by_role('textbox', name='البريد الإلكتروني'), 'owner@test.local')
        enter(page.get_by_role('textbox', name='كلمة المرور', exact=True), PASSWORD)
        page.get_by_role('button', name='إنشاء حساب', exact=True).click()
        _, invitation = pb.invite()
        enter(page.get_by_role('textbox', name='رمز الدعوة'), invitation['code'])
        enter(page.get_by_role('textbox', name='الاسم', exact=True), 'صديق الويب')
        enter(page.get_by_role('textbox', name='البريد الإلكتروني'), 'chrome@test.local')
        enter(page.get_by_role('textbox', name='كلمة المرور', exact=True), PASSWORD)
        browser_shot(page, 'signup')
        with page.expect_response(lambda response: response.url.endswith('/api/mushaf/signup')) as signup:
            page.get_by_role('button', name='إنشاء الحساب', exact=True).click()
        submitted = signup.value.request.post_data_json
        assert submitted['email'] == 'chrome@test.local'
        assert submitted['password'] == PASSWORD
        assert signup.value.status == 201
        print('Chrome signup: HTTP 201', flush=True)
        page.locator('flt-semantics-host').get_by_text('أرسلنا رسالة التفعيل.', exact=False).wait_for()
        enter(page.get_by_role('textbox', name='كلمة المرور', exact=True), PASSWORD)
        with page.expect_response(lambda response: response.url.endswith('/users/auth-with-password')) as login:
            page.get_by_role('button', name='تسجيل الدخول', exact=True).click()
        assert login.value.request.post_data_json == {'identity': 'chrome@test.local', 'password': PASSWORD}
        print(f'Chrome unverified login: HTTP {login.value.status}', flush=True)
        assert login.value.status == 403
        # Live status updates can be painted without a text span in the semantics
        # host. Assert the exact announcement and retain the canvas for inspection.
        expect(page.locator('flt-announcement-polite')).to_have_text('لم يتم تفعيل هذا الحساب بعد')
        browser_shot(page, 'unverified')
        print('Chrome unverified message: exact Arabic live announcement and canvas screenshot', flush=True)
        page.get_by_role('button', name='إعادة إرسال رسالة التفعيل', exact=True).click()
        expect(page.locator('flt-announcement-polite')).to_contain_text('إن كان الحساب بحاجة إلى تفعيل')
        browser_shot(page, 'resend')
        page.get_by_role('button', name='نسيت كلمة المرور', exact=True).click()
        page.get_by_role('button', name='إرسال رابط الاستعادة', exact=True).click()
        expect(page.locator('flt-announcement-polite')).to_contain_text('فستصلك رسالة لتعيين كلمة مرور جديدة')
        browser_shot(page, 'forgot')
        assert not private and not context.cookies()
        print('Chrome signup/resend/forgot: controls work; zero mushaf requests; no cookies', flush=True)
        # Whole flow through lib/main.dart: real AccountScreen, WebShell,
        # reader assets, SqliteRevealStore and SyncEngine (no proof entry point).
        page.goto(pb.base + '/auth/verify#' + mail_token('/auth/verify', 'chrome@test.local'))
        page.wait_for_function('location.hash === ""')
        page.locator('#submit').click()
        page.locator('#message').filter(has_text='تم تفعيل').wait_for()
        shell()
        enter(page.get_by_role('textbox', name='البريد الإلكتروني'), 'chrome@test.local')
        enter(page.get_by_role('textbox', name='كلمة المرور', exact=True), PASSWORD)
        with page.expect_response(lambda response: response.url.endswith('/users/auth-with-password')) as friend_login:
            page.get_by_role('button', name='تسجيل الدخول', exact=True).click()
        assert friend_login.value.status == 200
        friend_id = friend_login.value.json()['record']['id']
        page.get_by_role('button', name='الصفحة التالية', exact=True).wait_for(timeout=90000)
        # The production reader starts with its top bar hidden; tap blank page space.
        page.mouse.click(360, 100)
        page.get_by_role('button', name='القائمة', exact=True).wait_for()
        assert any('/assets/assets/mushaf/' in url for url in private)
        browser_shot(page, 'friend-reader')
        print(f'Chrome production friend {friend_id}: verified sign-in -> reader and protected mushaf assets', flush=True)
        # Reload before signing out so the account is read from the real database.
        page.reload()
        page.locator('flt-semantics-placeholder').evaluate('(element) => element.click()')
        page.get_by_role('button', name='الصفحة التالية', exact=True).wait_for(timeout=90000)
        # The production reader starts with its top bar hidden; tap blank page space.
        page.mouse.click(360, 100)
        page.get_by_role('button', name='القائمة', exact=True).wait_for()
        page.get_by_role('button', name='القائمة', exact=True).click()
        page.locator('flt-semantics-host').get_by_text('الإعدادات', exact=True).click()
        page.get_by_role('button', name='تسجيل الخروج', exact=True).click()
        expect(page.get_by_role('button', name='إنشاء حساب', exact=True)).to_be_disabled()
        shell()
        expect(page.get_by_role('button', name='إنشاء حساب', exact=True)).to_be_disabled()
        page.locator('flt-semantics-host').get_by_text(
            'يحتوي هذا الجهاز على كلمات حساب آخر. سجّل الدخول بذلك الحساب.', exact=True).wait_for()
        browser_shot(page, 'friend-bound')
        assert not context.cookies()
        print('Chrome production persisted binding: reload -> settings sign-out -> reload -> signup disabled with R83 message', flush=True)
        context.close()
        # Exercise the owner's same production account widget without loading the reader.
        run(['heavy', FLUTTER, 'build', 'web', '--release', '--target=tool/invite_account_proof.dart',
            '--output=build/invite-account-proof', '--dart-define=SYNC_URL=' + pb.base],
            'invite-account-web-build.log', ROOT / 'app')
        run(['rsync', '-a', '--delete', '--delete-excluded', '--exclude=/assets/assets',
            str(ROOT / 'app/build/invite-account-proof') + '/', str(STAGE / 'public') + '/'], 'invite-account-stage.log')
        owner_context = browser.new_context(viewport={'width': 720, 'height': 1000})
        local_renderer(owner_context)
        owner_page = owner_context.new_page()
        owner_page.goto(pb.base)
        owner_page.locator('flt-semantics-placeholder').evaluate('(element) => element.click()')
        enter(owner_page.get_by_role('textbox', name='البريد الإلكتروني'), 'owner@test.local')
        enter(owner_page.get_by_role('textbox', name='كلمة المرور', exact=True), PASSWORD)
        owner_page.get_by_role('button', name='تسجيل الدخول', exact=True).click()
        owner_page.get_by_role('button', name='دعوة صديق', exact=True).click()
        owner_page.locator('flt-semantics-host').get_by_text('صالح لسبعة أيام ولمرة واحدة', exact=True).wait_for()
        browser_shot(owner_page, 'invite')
        print('Chrome owner invite: server capability, code generation, share/copy actions visible', flush=True)
        browser.close()
    identifiers = pb.request('GET', '/api/collections/users/records?perPage=100', token=pb.admin)[1]['items']
    proof = {'assertions': ['Android four screens and R83 guard', 'Chrome signup/resend/forgot', 'Production verified friend -> reader -> persisted R83 binding after sign-out/reload', 'verify and reset POSTs, token stripping, zero private requests, no session'],
        'accounts': [{'id': user['id'], 'email': user['email']} for user in identifiers],
        'cleanup': 'All accounts, tokens, invites and capture messages removed with isolated data directory and process shutdown'}
    (OUT / 'invite-live-summary.json').write_text(json.dumps(proof, ensure_ascii=False))
finally:
    # Always retain only identifiers, never token values, including after a failed UI assertion.
    try:
        users = pb.request('GET', '/api/collections/users/records?perPage=100', token=pb.admin)[1]['items']
        (OUT / 'invite-live-identifiers.json').write_text(json.dumps({'accounts': [{'id': u['id'], 'email': u['email']} for u in users],
            'superuser': pb.request('GET', '/api/collections/_superusers/records', token=pb.admin)[1]['items'][0]['id'],
            'invites': [r['id'] for r in pb.request('GET', '/api/collections/invites/records?perPage=100', token=pb.admin)[1]['items']],
            'tokens': 'auth by account ID; verification/reset by account ID and purpose; all invalidated by isolated data removal',
            'cleanup': 'isolated data and SMTP messages removed after processes stop'}, ensure_ascii=False))
    finally:
        pb.close()
