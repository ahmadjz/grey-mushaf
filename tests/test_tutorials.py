import fcntl
import hashlib
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import time
import urllib.error
import urllib.request

import pytest

ROOT = Path(__file__).resolve().parents[1]
PB_BIN = os.environ.get('PB_BIN')
pytestmark = pytest.mark.skipif(not PB_BIN, reason='set PB_BIN to PocketBase 0.40.4')
VIDEO = b'\x00\x00\x00\x20ftypisom' + bytes(range(256)) * 4
ENTRY = {'file': 'reveal.mp4', 'title': 'إظهار الكلمات 1',
         'description': 'اضغط مطولًا لإظهار الكلمة، ثم انقر لإعادتها إلى الرمادي.'}


def get(base, path, headers=None, method='GET'):
    request = urllib.request.Request(base + path, headers=headers or {}, method=method)
    try:
        response = urllib.request.urlopen(request)
    except urllib.error.HTTPError as error:
        response = error
    with response:
        return response.status, response.headers, response.read()


@pytest.fixture(scope='module')
def tutorials(tmp_path_factory):
    work = tmp_path_factory.mktemp('tutorials')
    web = work / 'web'
    media = web / 'tutorials'
    media.mkdir(parents=True)
    (web / 'public').mkdir()
    (web / 'public/index.html').write_text('<html>Flutter shell</html>')
    (web / 'private').mkdir()
    (web / 'private/secret.mp4').write_bytes(b'PRIVATE')
    (media / 'reveal.mp4').write_bytes(VIDEO)
    (media / 'unlisted.mp4').write_bytes(b'UNLISTED')
    (media / 'linked.mp4').symlink_to(web / 'private/secret.mp4')
    (media / 'manifest.json').write_text(json.dumps([ENTRY]))
    with socket.socket() as probe:
        probe.bind(('127.0.0.1', 0))
        port = probe.getsockname()[1]
    args = [f'--dir={work}/data', f'--hooksDir={ROOT}/server/pb_hooks',
            f'--migrationsDir={ROOT}/server/pb_migrations']
    subprocess.run([PB_BIN, 'migrate', 'up', *args], check=True, capture_output=True)
    with (work / 'server.log').open('wb') as log:
        process = subprocess.Popen([PB_BIN, 'serve', f'--http=127.0.0.1:{port}', *args],
            stdout=log, stderr=subprocess.STDOUT, env={**os.environ, 'MUSHAF_WEB_DIR': str(web)})
        base = f'http://127.0.0.1:{port}'
        try:
            for _ in range(100):
                try:
                    if get(base, '/api/health')[0] == 200:
                        break
                except OSError:
                    time.sleep(.05)
            yield base, media
        finally:
            process.terminate()
            process.wait(timeout=10)
            shutil.rmtree(work)


def test_public_page_and_download_page_link(tutorials):
    base, _ = tutorials
    for path in ['/tutorials', '/tutorials/']:
        status, headers, body = get(base, path)
        text = body.decode()
        assert status == 200 and headers['Content-Type'].startswith('text/html')
        assert '<h1>شروحات</h1>' in text and 'dir="rtl"' in text
        assert ENTRY['title'] in text and ENTRY['description'] in text
        assert 'controls playsinline preload="none"' in text
        assert '/tutorials/videos/reveal.mp4' in text
        assert '/tutorials/videos/reveal.mp4?download=1' in text and 'تحميل الفيديو' in text
        assert 'autoplay' not in text
        assert headers['Cache-Control'] == 'no-cache'
    assert 'href="/tutorials"' in get(base, '/app')[2].decode()


def test_real_bytes_mime_ranges_and_download(tutorials):
    base, _ = tutorials
    path = '/tutorials/videos/reveal.mp4'
    status, headers, body = get(base, path)
    assert status == 200 and body == VIDEO
    assert headers['Content-Type'] == 'video/mp4'
    assert headers['Accept-Ranges'] == 'bytes'
    assert headers['X-Content-Type-Options'] == 'nosniff'
    status, headers, body = get(base, path, {'Range': 'bytes=12-31'})
    assert status == 206 and body == VIDEO[12:32]
    assert headers['Content-Range'] == f'bytes 12-31/{len(VIDEO)}'
    status, headers, body = get(base, path + '?download=1')
    assert status == 200 and body == VIDEO
    assert headers['Content-Disposition'] == 'attachment; filename="reveal.mp4"'
    status, headers, body = get(base, path + '?download=1', {'Range': 'bytes=-20'})
    assert status == 206 and body == VIDEO[-20:]
    assert headers['Content-Disposition'].startswith('attachment;')
    assert get(base, path, {'Range': 'bytes=99999-'})[0] == 416
    status, headers, body = get(base, path, method='HEAD')
    assert status == 200 and body == b'' and int(headers['Content-Length']) == len(VIDEO)


@pytest.mark.parametrize('path', [
    '/tutorials/videos/unlisted.mp4', '/tutorials/videos/manifest.json',
    '/tutorials/videos/%2e%2e/private/secret.mp4',
    '/tutorials/videos/..%2f..%2fprivate%2fsecret.mp4',
])
def test_media_cannot_expose_other_files(tutorials, path):
    status, _, body = get(tutorials[0], path)
    assert status == 404
    assert b'PRIVATE' not in body and b'UNLISTED' not in body


def test_manifest_changes_apply_without_restart_and_escape_html(tutorials):
    base, media = tutorials
    manifest = media / 'manifest.json'
    try:
        entry = {**ENTRY, 'title': '<script>1</script>', 'file': 'next.mp4'}
        (media / 'next.mp4').write_bytes(VIDEO)
        manifest.write_text(json.dumps([entry]))
        page = get(base, '/tutorials')[2].decode()
        assert '&lt;script&gt;1&lt;/script&gt;' in page and '<script>1</script>' not in page
        assert get(base, '/tutorials/videos/next.mp4')[2] == VIDEO
        assert get(base, '/tutorials/videos/reveal.mp4')[0] == 404
    finally:
        manifest.write_text(json.dumps([ENTRY]))


@pytest.mark.parametrize('entry', [
    {**ENTRY, 'file': '../private/secret.mp4'}, {**ENTRY, 'file': 'linked.mp4'},
    {**ENTRY, 'file': 'missing.mp4'}, {**ENTRY, 'title': 1},
    {**ENTRY, 'title': 'الخطوة ١'},
])
def test_invalid_manifest_fails_closed(tutorials, entry):
    base, media = tutorials
    manifest = media / 'manifest.json'
    try:
        manifest.write_text(json.dumps([entry]))
        assert get(base, '/tutorials')[0] == 503
        status, _, body = get(base, '/tutorials/videos/' + entry['file'])
        assert status >= 400 and b'PRIVATE' not in body
    finally:
        manifest.write_text(json.dumps([ENTRY]))


def publish_command(source, manifest, destination, *flags):
    return ['bash', str(ROOT / 'scripts/publish_tutorials.sh'),
            str(manifest), str(source), '--local', str(destination), *flags]


def publish(source, manifest, destination, *flags):
    return subprocess.run(publish_command(source, manifest, destination, *flags),
                          capture_output=True, text=True)


def test_publisher_verifies_files_before_switching_manifest(tmp_path):
    source = tmp_path / 'source'
    destination = tmp_path / 'tutorials'
    source.mkdir()
    destination.mkdir()
    manifest = tmp_path / 'manifest.json'
    manifest.write_text(json.dumps([ENTRY]))
    (source / ENTRY['file']).write_bytes(VIDEO)
    result = publish(source, manifest, destination)
    assert result.returncode == 0, result.stderr
    assert json.loads((destination / 'manifest.json').read_text()) == [ENTRY]
    assert (destination / ENTRY['file']).read_bytes() == VIDEO
    before = (destination / 'manifest.json').read_bytes()
    # A missing upload or a reused filename with changed bytes cannot disturb the live list.
    manifest.write_text(json.dumps([ENTRY, {**ENTRY, 'file': 'missing.mp4'}]))
    assert publish(source, manifest, destination).returncode != 0
    assert (destination / 'manifest.json').read_bytes() == before
    manifest.write_text(json.dumps([ENTRY]))
    (source / ENTRY['file']).write_bytes(b'changed')
    assert publish(source, manifest, destination).returncode != 0
    assert (destination / ENTRY['file']).read_bytes() == VIDEO
    assert (destination / 'manifest.json').read_bytes() == before
    # Append a fresh filename while old links remain valid.
    (source / ENTRY['file']).write_bytes(VIDEO)
    (source / 'next.mp4').write_bytes(VIDEO + b'next')
    manifest.write_text(json.dumps([ENTRY, {**ENTRY, 'file': 'next.mp4'}]))
    result = publish(source, manifest, destination)
    assert result.returncode == 0, result.stderr
    assert (destination / 'next.mp4').read_bytes() == VIDEO + b'next'
    assert (destination / ENTRY['file']).read_bytes() == VIDEO


def test_publisher_rejects_duplicate_and_unsafe_entries(tmp_path):
    manifest = tmp_path / 'manifest.json'
    destination = tmp_path / 'tutorials'
    destination.mkdir()
    (tmp_path / 'reveal.mp4').write_bytes(VIDEO)
    for entries in [[ENTRY, ENTRY], [{**ENTRY, 'file': '../secret.mp4'}],
                    [{**ENTRY, 'title': 'شرح ١'}], [{**ENTRY, 'description': 4}]]:
        manifest.write_text(json.dumps(entries))
        assert publish(tmp_path, manifest, destination).returncode != 0
        assert not (destination / 'manifest.json').exists()


@pytest.fixture
def append_candidate(tmp_path):
    source, destination = tmp_path / 'source', tmp_path / 'live'
    source.mkdir()
    destination.mkdir()
    live = destination / 'manifest.json'
    live.write_text(json.dumps([ENTRY]))
    (destination / ENTRY['file']).write_bytes(VIDEO)
    addition = {**ENTRY, 'file': 'new.mp4', 'title': 'شرح جديد'}
    candidate = tmp_path / 'candidate.json'
    candidate.write_text(json.dumps([ENTRY, addition]))
    (source / addition['file']).write_bytes(VIDEO + b'new')
    return source, destination, live, candidate, addition


@pytest.mark.parametrize('guarded', [False, True])
def test_publisher_refuses_omitted_live_entries(append_candidate, guarded):
    source, destination, live, candidate, addition = append_candidate
    before = live.read_bytes()
    candidate.write_text(json.dumps([addition]))
    flags = ['--expected-live-sha256', hashlib.sha256(before).hexdigest()] if guarded else []
    result = publish(source, candidate, destination, *flags)
    assert result.returncode != 0
    assert 'preserve existing entries' in result.stderr
    assert live.read_bytes() == before
    assert not (destination / addition['file']).exists()


def test_guarded_append_uses_existing_files_in_place(append_candidate):
    source, destination, live, candidate, addition = append_candidate
    (destination / ENTRY['file']).unlink()
    (destination / ENTRY['file']).symlink_to(source / addition['file'])
    flags = ['--expected-live-sha256', hashlib.sha256(live.read_bytes()).hexdigest()]
    result = publish(source, candidate, destination, *flags)
    assert result.returncode != 0
    assert 'not a regular video' in result.stderr
    assert not (destination / addition['file']).exists()
    (destination / ENTRY['file']).unlink()
    existing = destination / ENTRY['file']
    existing.write_bytes(VIDEO)
    inode = existing.stat().st_ino
    result = publish(source, candidate, destination, *flags)
    assert result.returncode == 0, result.stderr
    assert json.loads(live.read_bytes()) == [ENTRY, addition]
    assert existing.stat().st_ino == inode
    assert (destination / addition['file']).read_bytes() == VIDEO + b'new'


def test_guard_is_checked_inside_publish_lock(append_candidate):
    source, destination, live, candidate, addition = append_candidate
    flags = ['--expected-live-sha256', hashlib.sha256(live.read_bytes()).hexdigest()]
    with (destination / '.publish.lock').open('wb') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        proc = subprocess.Popen(publish_command(source, candidate, destination, *flags),
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        try:
            deadline = time.monotonic() + 8
            while not list(destination.glob('.upload-*/manifest.json')):
                assert proc.poll() is None, proc.communicate()
                assert time.monotonic() < deadline
                time.sleep(0.02)
            # Semantically identical list, different raw bytes. Only the guard can refuse it.
            live.write_bytes(live.read_bytes() + b'\n')
            before = live.read_bytes()
        finally:
            fcntl.flock(lock, fcntl.LOCK_UN)
            _, stderr = proc.communicate(timeout=10)
    assert proc.returncode != 0
    assert 'live manifest changed' in stderr
    assert live.read_bytes() == before
    assert not (destination / addition['file']).exists()


def test_publisher_uses_hook_utf16_limits(append_candidate):
    source, destination, live, candidate, addition = append_candidate
    before = live.read_bytes()
    (source / ENTRY['file']).write_bytes(VIDEO)
    candidate.write_text(json.dumps([ENTRY, {**addition, 'title': '😀' * 81}]))
    result = publish(source, candidate, destination)
    assert result.returncode != 0
    assert 'invalid tutorial text' in result.stderr
    assert live.read_bytes() == before
    assert not (destination / addition['file']).exists()


def test_publisher_accepts_utf16_title_limit(append_candidate):
    source, destination, _, candidate, addition = append_candidate
    candidate.write_text(json.dumps([ENTRY, {**addition, 'title': '😀' * 80}]))
    result = publish(source, candidate, destination)
    assert result.returncode == 0, result.stderr


@pytest.mark.parametrize('number', ['NaN', 'Infinity', '-Infinity', '1e1000'])
def test_publisher_rejects_nonfinite_nested_metadata(append_candidate, number):
    source, destination, live, candidate, addition = append_candidate
    before = live.read_bytes()
    candidate.write_text(json.dumps([ENTRY, {**addition, 'extra': {'numbers': ['NUMBER']}}])
                         .replace('"NUMBER"', number))
    result = publish(source, candidate, destination)
    assert result.returncode != 0
    assert 'invalid manifest JSON' in result.stderr
    assert live.read_bytes() == before
    assert not (destination / addition['file']).exists()
