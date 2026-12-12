import hashlib
import http.client
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import time

import pytest
from test_tutorials import get

ROOT = Path(__file__).resolve().parents[1]


@pytest.fixture(scope='module')
def dataset_server(tmp_path_factory):
    binary = os.environ.get('PB_BIN') or str(ROOT / 'docs/runs/shots/invite-tools/pocketbase')
    assert Path(binary).is_file(), 'PB_BIN must point to a local PocketBase binary for this HTTP gate'
    work = tmp_path_factory.mktemp('mutashabihat-http')
    web = work / 'web'; media = web / 'mutashabihat'
    (media / 'releases/1').mkdir(parents=True)
    (web / 'public').mkdir(); (web / 'public/index.html').write_text('Flutter shell')
    (web / 'private').mkdir(); (web / 'private/secret.json').write_text('PRIVATE')
    (web / 'private/mushaf').mkdir()
    (web / 'private/mushaf/pages.json').write_bytes(b'PUBLIC-MUSHAF-PAGES')
    (media / '.upload-partial').mkdir(); (media / '.upload-partial/secret.json').write_text('STAGING')
    raw = b'{"schema":1,"version":1,"entries":[]}'
    (media / 'releases/1/mutashabihat.json').write_bytes(raw)
    manifest = {'schema': 1, 'version': 1, 'url': 'releases/1/mutashabihat.json',
                'sha256': hashlib.sha256(raw).hexdigest(), 'bytes': len(raw)}
    (media / 'version.json').write_text(json.dumps(manifest))
    (work / 'migrations').mkdir()
    with socket.socket() as probe:
        probe.bind(('127.0.0.1', 0)); port = probe.getsockname()[1]
    args = [binary, 'serve', f'--http=127.0.0.1:{port}', f'--dir={work}/data',
            f'--hooksDir={ROOT}/server/pb_hooks', f'--migrationsDir={work}/migrations']
    with (work / 'server.log').open('wb') as log:
        process = subprocess.Popen(args, stdout=log, stderr=subprocess.STDOUT,
            env={**os.environ, 'MUSHAF_WEB_DIR': str(web)})
        base = f'http://127.0.0.1:{port}'
        try:
            for _ in range(100):
                try:
                    if get(base, '/api/health')[0] == 200: break
                except OSError: time.sleep(.05)
            else: pytest.fail((work / 'server.log').read_text()[-4000:])
            yield base, media, manifest, raw
        finally:
            process.terminate(); process.wait(timeout=10); shutil.rmtree(work)


def test_json_get_head_hash_freshness_and_old_release(dataset_server):
    base, media, manifest, raw = dataset_server
    prefix = '/datasets/mutashabihat/'
    for path in ['version.json', manifest['url']]:
        status, headers, body = get(base, prefix + path)
        assert status == 200 and headers['Content-Type'] == 'application/json'
        assert headers['X-Content-Type-Options'] == 'nosniff'
        if path == 'version.json': assert headers['Cache-Control'] == 'no-store'
        else:
            assert body == raw and len(body) == manifest['bytes']
            assert hashlib.sha256(body).hexdigest() == manifest['sha256']
        status, head_headers, body = get(base, prefix + path, method='HEAD')
        assert status == 200 and body == b''
        assert int(head_headers['Content-Length']) > 0
    try:
        (media / 'releases/2').mkdir()
        newer = raw.replace(b'"version":1', b'"version":2')
        (media / 'releases/2/mutashabihat.json').write_bytes(newer)
        updated = {**manifest, 'version': 2, 'url': 'releases/2/mutashabihat.json',
                   'sha256': hashlib.sha256(newer).hexdigest(), 'bytes': len(newer)}
        (media / 'version.json').write_text(json.dumps(updated))
        assert json.loads(get(base, prefix + 'version.json')[2])['version'] == 2
        assert get(base, prefix + manifest['url'])[2] == raw
        status, headers, body = get(base, '/assets/assets/mushaf/pages.json')
        assert (status, body) == (200, b'PUBLIC-MUSHAF-PAGES')
        assert 'private' in headers['Cache-Control'] and 'no-store' in headers['Cache-Control']
    finally: (media / 'version.json').write_text(json.dumps(manifest))


@pytest.mark.parametrize('path', [
    '.upload-partial/secret.json', 'releases/01/mutashabihat.json',
    'releases/0/mutashabihat.json', 'releases/-1/mutashabihat.json',
    'releases/1.0/mutashabihat.json', 'releases/2147483648/mutashabihat.json',
    'releases/1/version.json', 'releases/1/secret.json',
    'releases/1/%2e%2e/%2e%2e/%2e%2e/private/secret.json',
    '%2e%2e%2fprivate%2fsecret.json', 'releases/1/mutashabihat.json/extra',
])
def test_route_confinement(dataset_server, path):
    status, _, body = get(dataset_server[0], '/datasets/mutashabihat/' + path)
    assert status in (400, 404) and b'PRIVATE' not in body and b'STAGING' not in body


@pytest.mark.parametrize('target', ['version.json', 'releases/1/mutashabihat.json', 'releases/1', 'releases', '.'])
def test_symlink_components_refused(dataset_server, target):
    base, media, _, _ = dataset_server
    path = media / target if target != '.' else media
    backup = path.with_name(path.name + '.saved')
    path.rename(backup); path.symlink_to(backup, target_is_directory=backup.is_dir())
    try:
        request = 'version.json' if target in ('version.json', '.') else 'releases/1/mutashabihat.json'
        status, _, body = get(base, '/datasets/mutashabihat/' + request)
        assert status == 404 and b'PRIVATE' not in body
    finally: path.unlink(); backup.rename(path)
