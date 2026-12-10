"""Local production-web proof. Requires PB_BIN, Flutter and Playwright; never deploys."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import urllib.request

from invite_support import LocalPB, PASSWORD, ROOT
from playwright.sync_api import expect, sync_playwright

OUT = ROOT / 'docs/runs/shots'
STAGE = OUT / 'tutorials-proof-web'
FLUTTER = '/home/ahmadjz/development/flutter/bin/flutter'
os.environ['PB_BIN'] = str(Path(os.environ['PB_BIN']).resolve())
os.environ['MUSHAF_WEB_DIR'] = str(STAGE)
os.environ['PROOF_IDENTIFIERS'] = str(OUT / 'tutorials-live-identifiers.jsonl')


def run(command, name, cwd=ROOT, env=None):
    with (OUT / name).open('w') as log:
        result = subprocess.run(command, cwd=cwd, env=env or os.environ,
            stdout=log, stderr=subprocess.STDOUT)
    (OUT / (name + '.exit')).write_text(str(result.returncode) + '\n')
    print(f'{name}: exit {result.returncode}', flush=True)
    if result.returncode:
        print('\n'.join((OUT / name).read_text().splitlines()[-50:]), flush=True)
        raise RuntimeError(name)


def digest(path):
    with path.open('rb') as stream:
        return hashlib.file_digest(stream, 'sha256').hexdigest()


captures = 0


def shot(page, name):
    global captures
    assert captures < 2
    captures += 1
    raw = OUT / f'tutorials-{name}-raw.png'
    page.screenshot(path=str(raw))
    subprocess.run(['magick', str(raw), '-resize', '720x>',
        str(OUT / f'tutorials-{name}-preview.png')], check=True)


pb = LocalPB()
try:
    run([FLUTTER, 'devices'], 'tutorials-devices.log', ROOT / 'app')
    run(['heavy', FLUTTER, 'build', 'web', '--release', '--dart-define=SYNC_URL=' + pb.base],
        'tutorials-web-build.log', ROOT / 'app')
    for folder in ['public', 'private', 'tutorials']:
        (STAGE / folder).mkdir(parents=True, exist_ok=True)
    run(['rsync', '-a', '--delete', '--delete-excluded', '--no-links', '--exclude', '/assets/assets',
        str(ROOT / 'app/build/web') + '/', str(STAGE / 'public') + '/'], 'tutorials-stage-public.log')
    run(['rsync', '-a', '--delete', '--no-links', str(ROOT / 'app/build/web/assets/assets') + '/',
        str(STAGE / 'private') + '/'], 'tutorials-stage-private.log')
    run(['bash', 'scripts/publish_tutorials.sh', 'server/tutorials/manifest.json',
        str(Path.home() / 'Videos'), '--local', str(STAGE / 'tutorials')], 'tutorials-publish-local.log')
    entries = json.loads((ROOT / 'server/tutorials/manifest.json').read_text())
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path='/usr/bin/google-chrome', headless=True,
            ignore_default_args=['--disable-popup-blocking'],
            args=['--no-sandbox', '--disable-dev-shm-usage'])
        context = browser.new_context(viewport={'width': 430, 'height': 932}, color_scheme='light')
        # Use the renderer shipped with this build, without an external CDN dependency.
        def renderer(route):
            relative = route.request.url.split('/flutter-canvaskit/', 1)[1].split('/', 1)[1]
            route.fulfill(path=str(STAGE / 'public/canvaskit' / relative),
                headers={'Access-Control-Allow-Origin': '*'})
        context.route('https://www.gstatic.com/flutter-canvaskit/**', renderer)
        # Keep the app's production URL intact; redirect only its destination to local PB.
        context.route('https://mushaf.ahmadjz.tech/tutorials', lambda route:
            route.fulfill(status=302, headers={'Location': pb.base + '/tutorials'}))
        context.add_init_script("""(() => {
          const original = window.open;
          window.tutorialLaunches = [];
          window.open = function(...args) {
            window.tutorialLaunches.push({url: args[0], active: navigator.userActivation.isActive});
            return original.apply(this, args);
          };
        })();""")
        page = context.new_page()
        assert page.goto(pb.base + '/tutorials').status == 200
        expect(page.get_by_role('heading', name='شروحات', exact=True)).to_be_visible()
        assert context.cookies() == []
        assert page.locator('video').count() == 3
        assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
        shot(page, 'page')
        for index, entry in enumerate(entries):
            video = page.locator('video').nth(index)
            video.evaluate('(video) => video.play()')
            page.wait_for_function('(i) => document.querySelectorAll("video")[i].currentTime > .1', arg=index)
            result = video.evaluate("""async video => {
              video.pause();
              const target = video.duration * .75;
              await new Promise(resolve => {
                video.addEventListener('seeked', resolve, {once:true});
                video.currentTime = target;
              });
              return {duration: video.duration, target, time: video.currentTime, error: video.error};
            }""")
            assert result['error'] is None and abs(result['time'] - result['target']) < .5
            with page.expect_download() as downloaded:
                page.get_by_role('link', name='تحميل الفيديو', exact=True).nth(index).click()
            download = downloaded.value
            assert download.suggested_filename == entry['file']
            target = OUT / ('tutorials-download-' + entry['file'])
            download.save_as(target)
            assert digest(target) == digest(Path.home() / 'Videos' / entry['file'])
            request = urllib.request.Request(pb.base + '/tutorials/videos/' + entry['file'],
                headers={'Range': 'bytes=100-199'})
            with urllib.request.urlopen(request) as response:
                assert response.status == 206 and response.headers['Content-Type'] == 'video/mp4'
                assert response.read() == (Path.home() / 'Videos' / entry['file']).read_bytes()[100:200]
            print(f'Anonymous video {entry["file"]}: playback, seek {result["time"]:.1f}s/{result["duration"]:.1f}s, 206 bytes, download SHA-256 match', flush=True)
        page.emulate_media(color_scheme='dark')
        assert page.evaluate('getComputedStyle(document.body).backgroundColor') == 'rgb(17, 17, 17)'
        print('Public page: 430px RTL without horizontal overflow; light/dark; zero sign-in cookies', flush=True)
        page.goto(pb.base)
        page.locator('flt-semantics-placeholder').evaluate('(element) => element.click()')
        for label, value in [('البريد الإلكتروني', 'owner@test.local'), ('كلمة المرور', PASSWORD)]:
            field = page.get_by_role('textbox', name=label, exact=True)
            field.click()
            expect(field).to_be_focused()
            page.wait_for_timeout(250)
            field.press('ControlOrMeta+A')
            field.press_sequentially(value, delay=30)
            expect(field).to_have_value(value)
        page.get_by_role('button', name='تسجيل الدخول', exact=True).click()
        expect(page.get_by_role('button', name='تسجيل الدخول', exact=True)).not_to_be_visible(timeout=30000)
        # The reader starts with its bars hidden; a blank margin tap reveals them.
        page.wait_for_timeout(1500)
        menu = page.get_by_role('button', name='القائمة', exact=True)
        if not menu.count():
            page.mouse.click(3, 450)
        expect(menu).to_be_visible(timeout=30000)
        menu.click()
        tutorial = page.get_by_role('menuitem', name='شروحات', exact=True)
        if not tutorial.count():
            tutorial = page.get_by_label('شروحات', exact=True)
        expect(tutorial).to_be_visible()
        shot(page, 'menu')
        with context.expect_page() as opened:
            tutorial.click()
        popup = opened.value
        popup.wait_for_url(pb.base + '/tutorials')
        expect(popup.get_by_role('heading', name='شروحات', exact=True)).to_be_visible()
        assert page.evaluate('window.tutorialLaunches') == [
            {'url': 'https://mushaf.ahmadjz.tech/tutorials', 'active': True}]
        assert page.url == pb.base + '/'
        print('Production web Reader: ⋮ → شروحات opens browser page; user activation true; popup blocking enabled; reader remains open', flush=True)
        browser.close()
finally:
    shutil.copyfile(pb.directory / 'server.log', OUT / 'tutorials-live-server.log')
    pb.close()
    # Keep only public recordings and captures; private build assets stay outside Git.
    print('Local PB stopped; all test accounts/tokens removed with isolated data; identifiers in tutorials-live-identifiers.jsonl', flush=True)
