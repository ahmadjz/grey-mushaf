"""Local Android signup proof against isolated PB/SMTP. No VPS access."""
import email
import json
import os
import re
import subprocess
import threading
from invite_support import LocalPB, ROOT

OUT = ROOT / 'docs/runs/shots'
FLUTTER = '/home/ahmadjz/development/flutter/bin/flutter'
ADB = '/home/ahmadjz/Android/Sdk/platform-tools/adb'
serial = os.environ.get('ANDROID_SERIAL', 'emulator-5554')

def run(command, name, cwd=ROOT, env=None):
    with (OUT/name).open('w') as log:
        result = subprocess.run(command, cwd=cwd, env=env or os.environ, stdout=log, stderr=subprocess.STDOUT)
    (OUT/(name+'.exit')).write_text(str(result.returncode)+'\n')
    print(f'{name}: exit={result.returncode}', flush=True)
    if result.returncode:
        print('\n'.join((OUT/name).read_text().splitlines()[-50:]), flush=True)
        raise RuntimeError(name)


def verify_email_link(base, raw):
    """Use the email page and its submit handler; never retain the link/token."""
    from playwright.sync_api import expect, sync_playwright
    message = email.message_from_bytes(raw)
    part = next(p for p in message.walk() if p.get_content_type() == 'text/html')
    html = part.get_payload(decode=True).decode()
    fragment = re.search(r'/auth/verify#([^"<>\s]+)', html).group(1)
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path='/usr/bin/google-chrome',
            headless=True, args=['--no-sandbox', '--disable-dev-shm-usage'])
        try:
            page = browser.new_page()
            page.goto(base + '/auth/verify#' + fragment)
            assert page.evaluate('location.hash') == '', 'page must clear token from address'
            with page.expect_response(lambda r: r.url.endswith('/confirm-verification')) as response:
                page.locator('#submit').click()
            assert response.value.status == 204, 'email page confirmation refused'
            expect(page.locator('#message')).to_have_text('تم تأكيد بريدك الإلكتروني. يمكنك العودة إلى التطبيق.')
            expect(page.locator('#form')).to_be_hidden()
        finally:
            browser.close()


def capture(stop, pb, errors):
    captured = set()
    confirmed = False
    while not stop.wait(.2):
        log = OUT/'open-signup-emulator.log'
        text = log.read_text(errors='replace') if log.exists() else ''
        if not confirmed and 'OPEN_SIGNUP_VERIFY' in text:
            try:
                raw = next(raw for raw in reversed(pb.smtp.messages)
                    if b'emulator@test.local' in raw)
                verify_email_link(pb.base, raw)
                confirmed = True
                print('Captured mail: real /auth/verify page submitted (204); token not retained', flush=True)
            except Exception as error:
                errors.append(type(error).__name__)
                return
        for phase in os.environ.get('PROOF_CAPTURE_PHASES', 'signed-in,confirmed').split(','):
            if phase in captured or f'OPEN_SIGNUP_SHOT {phase}' not in text: continue
            captured.add(phase)
            raw = OUT/f'open-signup-android-{phase}-raw.png'
            with raw.open('wb') as output:
                subprocess.run([ADB,'-s',serial,'exec-out','screencap','-p'], stdout=output, check=True)
            subprocess.run(['magick',str(raw),'-resize','720x>',str(OUT/f'open-signup-android-{phase}-preview.png')],check=True)


if __name__ == '__main__':
    os.environ['PB_BIN'] = str(ROOT / os.environ.get('PB_BIN', 'docs/runs/shots/invite-tools/pocketbase'))
    os.environ['PROOF_IDENTIFIERS'] = str(OUT / 'open-signup-live-identifiers.jsonl')
    pb = LocalPB(owner='')
    stop = threading.Event()
    errors = []
    watcher = threading.Thread(target=capture,args=(stop,pb,errors),daemon=True)
    try:
        run([FLUTTER,'devices'],'open-signup-live-devices.log',ROOT/'app')
        (OUT / 'open-signup-emulator.log').write_text('')
        watcher.start()
        fallback = os.environ.get('PROOF_FLUTTER_TEST') == '1'
        command = ['heavy', FLUTTER, 'test', '--concurrency=2', '-d', serial,
            'integration_test/open_signup_proof_test.dart'] if fallback else [
            'heavy', 'env', 'GRADLE_OPTS=-Dorg.gradle.daemon=false', FLUTTER, 'drive',
            '--profile', '--no-dds', '--keep-app-running', '-d', serial, '--driver=test_driver/proof_driver.dart',
            '--target=integration_test/open_signup_proof_test.dart']
        run([*command, '--dart-define=SYNC_URL='+pb.base.replace('127.0.0.1','10.0.2.2')],
            'open-signup-emulator.log', ROOT/'app',
            {**os.environ,'PROOF_OUT':str(OUT/'open-signup-emulator.json')})
        messages = [email.message_from_bytes(raw) for raw in pb.smtp.messages]
        count = sum('emulator@test.local' in str(message['To']) for message in messages)
        assert count >= 1, 'signup confirmation mail not captured'
        users = pb.request('GET', '/api/collections/users/records?perPage=100', token=pb.admin)[1]['items']
        user = next(user for user in users if user['email'] == 'emulator@test.local')
        records = pb.request('GET', '/api/collections/word_actions/records?perPage=100', token=pb.admin)[1]['items']
        uploaded = next(record for record in records if record['uuid'] == '11111111-2222-4333-8444-555555555555')
        assert uploaded['user'] == user['id'] and uploaded['black'] is True
        with (OUT / 'open-signup-live-identifiers.jsonl').open('a') as ledger:
            ledger.write(json.dumps({'collection': 'word_actions', 'id': uploaded['id'],
                'uuid': uploaded['uuid'], 'cleanup': 'isolated data directory removed in finally'}) + '\n')
        assert not errors, errors
        assert user['verified'] is True
        for phase in os.environ.get('PROOF_CAPTURE_PHASES', 'signed-in,confirmed').split(','):
            assert (OUT/f'open-signup-android-{phase}-preview.png').is_file(), 'missing capture: '+phase
        print(json.dumps({'signup_user_id': user['id'], 'verified_after_captured_mail': True, 'uploaded_record_id': uploaded['id'], 'captured_mail_count': count, 'cleanup': 'isolated data directory removed in finally'}), flush=True)
        if not fallback:
            proof=json.loads((OUT/'open-signup-emulator.json').read_text())
            print(json.dumps({key:proof.get(key) for key in ['phase','pid','assertions','cleanup']},ensure_ascii=False),flush=True)
    finally:
        stop.set()
        if watcher.is_alive(): watcher.join()
        pb.close()
