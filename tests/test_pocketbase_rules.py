import http.client
import http.cookies
import json
import os
from pathlib import Path
import socket
import shutil
import subprocess
import time
import urllib.error
import urllib.request
import uuid

import pytest

ROOT = Path(__file__).resolve().parents[1]
PB_BIN = os.environ.get('PB_BIN')
pytestmark = pytest.mark.skipif(not PB_BIN, reason='set PB_BIN to a PocketBase 0.40 binary')
ADMIN = ('admin@test.local', 'admin-password-123')
WORD = 'qul-v4-hafs:2:255:1'


def call(base, method, path, body=None, token=None):
    request = urllib.request.Request(
        base + path,
        method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={'Content-Type': 'application/json', **({'Authorization': token} if token else {})},
    )
    try:
        with urllib.request.urlopen(request) as response:
            raw = response.read()
            result = json.loads(raw) if raw else None
            proof = os.environ.get('PROOF_IDENTIFIERS')
            if proof and method == 'POST' and isinstance(result, dict):
                identifier = result.get('id') or result.get('record', {}).get('id')
                if identifier:
                    with open(proof, 'a') as log:
                        log.write(json.dumps({'endpoint': path, 'id': identifier,
                                              'uuid': result.get('uuid'),
                                              'cleanup': 'temporary PocketBase data directory removed after server stops'}) + '\n')
            return response.status, result
    except urllib.error.HTTPError as error:
        raw = error.read()
        return error.code, json.loads(raw) if raw else None


@pytest.fixture(scope='module')
def server(tmp_path_factory, request):
    data = tmp_path_factory.mktemp('pb_data')
    web = tmp_path_factory.mktemp('web')
    (web / 'public' / 'assets').mkdir(parents=True)
    (web / 'public' / 'index.html').write_text('<html>shell</html>')
    (web / 'public' / 'assets' / 'AssetManifest.bin.json').write_text('"manifest"')
    (web / 'public' / 'assets' / 'assets' / 'mushaf').mkdir(parents=True)
    (web / 'public' / 'assets' / 'assets' / 'mushaf' / '50.json').write_text('{"page": 50, "stale": 1}')
    (web / 'private' / 'mushaf').mkdir(parents=True)
    (web / 'private' / 'mushaf' / '50.json').write_text('{"page": 50}')
    (web / 'private' / 'mushaf' / 'font.ttf').write_bytes(b'FONT-FIXTURE')
    (web / 'escape-sentinel.txt').write_bytes(b'OUTSIDE-PRIVATE-SENTINEL')
    (web / 'private' / 'mushaf' / 'outside-file').symlink_to(web / 'escape-sentinel.txt')
    (web / 'private' / 'mushaf' / 'outside-dir').symlink_to(web, target_is_directory=True)
    (web / 'private' / 'mushaf' / 'index.html').symlink_to(web / 'escape-sentinel.txt')
    web_root = web
    root_link = getattr(request, 'param', None)
    if root_link:
        (web / 'private' / 'mushaf' / '50.json').write_bytes(b'OUTSIDE-PRIVATE-SENTINEL')
        if root_link == 'private':
            (web / 'private').rename(web / 'outside-private')
            (web / 'private').symlink_to(web / 'outside-private', target_is_directory=True)
        else:
            web_root = web.with_name(web.name + '-link')
            web_root.symlink_to(web, target_is_directory=True)
    with socket.socket() as probe:
        probe.bind(('127.0.0.1', 0))
        port = probe.getsockname()[1]
    args = [f'--dir={data}', f'--migrationsDir={ROOT}/server/pb_migrations',
            f'--hooksDir={ROOT}/server/pb_hooks']
    subprocess.run([PB_BIN, 'migrate', 'up', *args], check=True, capture_output=True)
    subprocess.run([PB_BIN, 'superuser', 'upsert', *ADMIN, f'--dir={data}'],
                   check=True, capture_output=True)
    process = subprocess.Popen([PB_BIN, 'serve', '--automigrate=false', f'--http=127.0.0.1:{port}', *args],
                               stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                               env={**os.environ, 'MUSHAF_WEB_DIR': str(web_root)})
    base = f'http://127.0.0.1:{port}'
    for _ in range(100):
        try:
            urllib.request.urlopen(base + '/api/health')
            break
        except OSError:
            time.sleep(0.1)
    status, auth = call(base, 'POST', '/api/collections/_superusers/auth-with-password',
                        {'identity': ADMIN[0], 'password': ADMIN[1]})
    assert status == 200
    status, settings = call(base, 'GET', '/api/settings', None, auth['token'])
    assert settings['rateLimits']['enabled'] is True
    labels = {rule['label']: rule['maxRequests'] for rule in settings['rateLimits']['rules']}
    assert labels['word_actions:create'] == 300
    assert labels['plan_actions:create'] == 300
    assert labels['day_log_actions:create'] == 300
    assert '*:auth' in labels
    assert settings['meta']['appURL'] == 'https://mushaf.ahmadjz.tech'
    assert settings['batch']['enabled'] is False
    assert settings['trustedProxy'] == {'headers': ['X-Forwarded-For'], 'useLeftmostIP': False}
    call(base, 'PATCH', '/api/settings', {'rateLimits': {'enabled': False}}, auth['token'])
    yield base, auth['token']
    process.terminate()
    process.wait()
    shutil.rmtree(data)
    if web_root != web:
        web_root.unlink()
    shutil.rmtree(web)


def sign_up(base, admin, verified=True):
    email = f'{uuid.uuid4().hex[:10]}@test.local'
    password = 'user-password-123'
    status, user = call(base, 'POST', '/api/collections/users/records',
                        {'email': email, 'password': password, 'passwordConfirm': password}, admin)
    assert status == 200, user
    if verified:
        assert call(base, 'PATCH', f'/api/collections/users/records/{user["id"]}',
                    {'verified': True}, admin)[0] == 200
        status, auth = call(base, 'POST', '/api/collections/users/auth-with-password',
                            {'identity': email, 'password': password})
        assert status == 200, auth
        return user['id'], auth['token']
    return user['id'], email, password


def word_action(user, **overrides):
    return {'user': user, 'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()),
            'created_at': 1000, 'word': WORD, 'black': True, 'counted': True, **overrides}


def test_an_unverified_account_can_sign_in(server):
    base, admin = server
    _, email, password = sign_up(base, admin, verified=False)
    status, _ = call(base, 'POST', '/api/collections/users/auth-with-password',
                     {'identity': email, 'password': password})
    assert status == 200


def test_another_user_cannot_read_or_write_my_records(server):
    base, admin = server
    me, mine = sign_up(base, admin)
    other, theirs = sign_up(base, admin)
    status, record = call(base, 'POST', '/api/collections/word_actions/records',
                          word_action(me), mine)
    assert status == 200, record

    for collection in ['word_actions', 'mark_actions', 'bookmark_actions']:
        status, listing = call(base, 'GET', f'/api/collections/{collection}/records', None, theirs)
        assert status == 200 and listing['items'] == []
    path = '/api/collections/word_actions/records'
    assert call(base, 'GET', f'{path}?filter=(user="{me}")&expand=user', None, theirs)[1]['items'] == []
    assert call(base, 'GET', f'{path}?filter=(uuid="{record["uuid"]}")', None, theirs)[1]['totalItems'] == 0
    assert call(base, 'GET', f'{path}/{record["id"]}', None, theirs)[0] == 404
    assert call(base, 'GET', f'/api/collections/users/records/{me}', None, theirs)[0] == 404
    assert call(base, 'GET', '/api/collections/users/records', None, theirs)[1]['totalItems'] == 1
    assert call(base, 'POST', path, word_action(me), theirs)[0] in (400, 403)
    assert call(base, 'GET', path, None, None)[1]['items'] == []
    assert call(base, 'POST', path, word_action(me), None)[0] in (400, 403)
    assert call(base, 'GET', f'{path}?filter=(user="{other}")', None, theirs)[1]['items'] == []


def test_actions_are_append_only(server):
    base, admin = server
    me, mine = sign_up(base, admin)
    path = '/api/collections/word_actions/records'
    _, record = call(base, 'POST', path, word_action(me), mine)
    assert call(base, 'PATCH', f'{path}/{record["id"]}', {'black': False}, mine)[0] in (403, 404)
    assert call(base, 'DELETE', f'{path}/{record["id"]}', None, mine)[0] in (403, 404)


def test_records_must_be_well_formed(server):
    base, admin = server
    me, mine = sign_up(base, admin)
    words = '/api/collections/word_actions/records'
    marks = '/api/collections/mark_actions/records'
    pages = '/api/collections/bookmark_actions/records'
    assert call(base, 'POST', words, word_action(me, black=False, counted=False, created_at=0), mine)[0] == 200
    assert call(base, 'POST', words, word_action(me, black=False, counted=True), mine)[0] == 400
    assert call(base, 'POST', words, word_action(me, word='2:255:1'), mine)[0] == 400
    assert call(base, 'POST', words, word_action(me, uuid='not-a-uuid'), mine)[0] == 400

    def mark(**fields):
        body = {'user': me, 'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()),
                'created_at': 5, 'word': WORD, **fields}
        return call(base, 'POST', marks, body, mine)[0]

    assert mark(kind='line', style='doubleLine', color='red') == 200
    assert mark(kind='shape', style='', color='') == 200
    assert mark(kind='shape') == 200
    assert mark(kind='line', style='circle', color='red') == 400
    assert mark(kind='line', style='singleLine', color='') == 400
    assert mark(kind='shape', style='', color='blue') == 400
    assert mark(kind='line', style='singleLine', color='pink') == 400

    def bookmark(**fields):
        body = {'user': me, 'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()),
                'created_at': 5, **fields}
        return call(base, 'POST', pages, body, mine)[0]

    assert bookmark(page=604, saved=False) == 200
    assert bookmark(page=605, saved=True) == 400
    assert bookmark(page=0, saved=True) == 400


def test_a_repeated_uuid_is_refused_per_user_only(server):
    base, admin = server
    me, mine = sign_up(base, admin)
    other, theirs = sign_up(base, admin)
    path = '/api/collections/word_actions/records'
    action = word_action(me)
    assert call(base, 'POST', path, action, mine)[0] == 200
    status, error = call(base, 'POST', path, action, mine)
    assert status == 400
    assert error['data']['uuid']['code'] == 'validation_not_unique'
    assert call(base, 'POST', path, {**action, 'user': other}, theirs)[0] == 200


def test_seq_grows_per_user_and_the_future_is_clamped(server):
    base, admin = server
    me, mine = sign_up(base, admin)
    path = '/api/collections/word_actions/records'
    seqs = []
    for body in [word_action(me), word_action(me, seq=999), word_action(me, created_at=10**15)]:
        status, record = call(base, 'POST', path, body, mine)
        assert status == 200, record
        seqs.append(record['seq'])
    assert seqs == [1, 2, 3]
    assert record['created_at'] <= time.time() * 1000 + 1000
    _, listing = call(base, 'GET', f'{path}?filter=(seq>1)&sort=seq', None, mine)
    assert [item['seq'] for item in listing['items']] == [2, 3]


def test_only_the_owner_creates_accounts(server):
    base, admin = server
    password = 'user-password-123'
    body = {'email': 'stranger@test.local', 'password': password, 'passwordConfirm': password}
    assert call(base, 'POST', '/api/collections/users/records', body)[0] in (400, 403)
    _, mine = sign_up(base, admin)
    assert call(base, 'POST', '/api/collections/users/records', body, mine)[0] in (400, 403)


def fetch(base, method, path, token=None, cookie=None):
    headers = {}
    if token:
        headers['Authorization'] = token
    if cookie:
        headers['Cookie'] = f'mushaf_session={cookie}'
    connection = http.client.HTTPConnection(base.removeprefix('http://'))
    connection.request(method, path, headers=headers)
    response = connection.getresponse()
    body = response.read()
    connection.close()
    return response.status, response.headers, body


def session_cookie(headers):
    cookie = http.cookies.SimpleCookie(headers['Set-Cookie'])['mushaf_session']
    return cookie


MUSHAF_PAGE = '/assets/assets/mushaf/50.json'


def test_signed_out_gets_the_shell_and_mushaf(server):
    base, _ = server
    status, _, body = fetch(base, 'GET', '/')
    assert (status, body) == (200, b'<html>shell</html>')
    assert fetch(base, 'GET', '/surah/2')[2] == b'<html>shell</html>'
    assert fetch(base, 'GET', '/assets/AssetManifest.bin.json')[0] == 200
    status, headers, body = fetch(base, 'GET', MUSHAF_PAGE)
    assert (status, body) == (200, b'{"page": 50}')
    assert 'private' in headers['Cache-Control']
    assert fetch(base, 'GET', '/assets/assets/mushaf/font.ttf')[2] == b'FONT-FIXTURE'
    assert 'no-store' in headers['Cache-Control']


def test_legacy_session_endpoints_still_work_but_reading_survives_sign_out(server):
    base, admin = server
    _, token = sign_up(base, admin)
    status, headers, _ = fetch(base, 'POST', '/api/mushaf/session', token=token)
    assert status == 204
    cookie = session_cookie(headers)
    assert cookie['httponly'] and cookie['secure'] and cookie['samesite'] == 'Strict'
    assert cookie['path'] == '/'
    status, headers, body = fetch(base, 'GET', MUSHAF_PAGE, cookie=cookie.value)
    assert (status, body) == (200, b'{"page": 50}')
    assert 'no-store' in headers['Cache-Control'] and 'private' in headers['Cache-Control']
    status, headers, _ = fetch(base, 'DELETE', '/api/mushaf/session')
    assert status == 204
    assert session_cookie(headers).value == ''
    assert headers['Set-Cookie'].lower().count('max-age=0') == 1
    assert fetch(base, 'GET', MUSHAF_PAGE)[2] == b'{"page": 50}'


def test_only_a_users_token_makes_a_session(server):
    base, admin = server
    assert fetch(base, 'POST', '/api/mushaf/session')[0] == 401
    assert fetch(base, 'POST', '/api/mushaf/session', token='garbage')[0] == 401
    assert fetch(base, 'POST', '/api/mushaf/session', token=admin)[0] in (401, 403)
    for cookie in ('garbage', admin):
        assert fetch(base, 'GET', MUSHAF_PAGE, cookie=cookie)[2] == b'{"page": 50}'


def test_the_cookie_alone_never_reads_or_writes_records(server):
    base, admin = server
    user, token = sign_up(base, admin)
    cookie = session_cookie(fetch(base, 'POST', '/api/mushaf/session', token=token)[1]).value
    assert fetch(base, 'GET', '/api/collections/word_actions/records', cookie=cookie)[2].count(b'"items":[]') == 1
    connection = http.client.HTTPConnection(base.removeprefix('http://'))
    connection.request('POST', '/api/collections/word_actions/records',
                       body=json.dumps(word_action(user)),
                       headers={'Content-Type': 'application/json', 'Cookie': f'mushaf_session={cookie}'})
    assert connection.getresponse().status in (400, 401, 403)
    connection.close()


@pytest.mark.parametrize('path', [
    '/assets%2Fassets/mushaf/50.json',
    '/assets/assets%2Fmushaf%2F50.json',
    '/assets//assets/mushaf/50.json',
    '/assets/./assets/mushaf/50.json',
    '/x/../assets/assets/mushaf/50.json',
    '/Assets/assets/mushaf/50.json',
    '/mushaf/50.json',
    '/private/mushaf/50.json',
    '/../private/mushaf/50.json',
    '/%2e%2e/private/mushaf/50.json',
    '/ASSETS%2Fassets/mushaf/50.json',
    '/assets%2fASSETS%2fmushaf%2f50.json',
])
def test_alternate_paths_never_serve_a_stale_public_copy(server, path):
    base, _ = server
    status, headers, body = fetch(base, 'GET', path)
    assert b'stale' not in body
    if body == b'{"page": 50}':
        assert status == 200 and 'no-store' in headers['Cache-Control']


def test_a_stale_copy_in_the_public_folder_is_never_served(server):
    base, _ = server
    for path in ('/assets%2Fassets/mushaf/50.json', '/assets/assets%2Fmushaf/50.json',
                 '/assets/%2e/assets/mushaf/50.json', '/x/%2e%2e/assets/assets/mushaf/50.json',
                 '/assets%2F%2Fassets/mushaf/50.json', '/%2Fassets/assets/mushaf/50.json',
                 '/assets/%2E/./assets/mushaf/50.json', '/.%2Fassets/assets/mushaf/50.json',
                 '/x%2F..%2Fassets/assets/mushaf/50.json', '/assets%2F.%2Fassets/mushaf/50.json'):
        status, headers, body = fetch(base, 'GET', path)
        for _ in range(3):
            if status not in (301, 307, 308):
                break
            status, headers, body = fetch(base, 'GET', headers['Location'])
        assert b'stale' not in body
        assert status == 404 or (status == 200 and body == b'{"page": 50}' and 'no-store' in headers['Cache-Control'])


def test_unknown_api_paths_stay_api_errors(server):
    base, _ = server
    for path in ('/api/', '/api/not-a-route', '/api/mushaf/nothing', '/%2FAPI/x'):
        status, _, body = fetch(base, 'GET', path)
        assert status == 404 and b'shell' not in body


def test_the_cookie_ends_when_the_token_does(server):
    base, admin = server
    _, token = sign_up(base, admin)
    cookie = session_cookie(fetch(base, 'POST', '/api/mushaf/session', token=token)[1])
    assert 0 < int(cookie['max-age']) <= 604800


@pytest.mark.parametrize('collection,kind,data,date', [
    ('plan_actions', 'review', {'ranges': [[1, 10]], 'amount': 2, 'days': 5}, None),
    ('plan_actions', 'hifz', {'ranges': [[11, 20]], 'unit': 'half', 'recent': 10}, None),
    ('plan_actions', 'review', {'removed': True}, None),
    ('plan_actions', 'review', {'ranges': [[1, 10]], 'amount': 2, 'days': 5, 'start': 3, 'startDate': '2026-12-01', 'startAt': 5}, None),
    ('plan_actions', 'hifz', {'removed': True}, None),
    ('plan_actions', 'quick', {'ranges': [[10, 30]], 'amount': 2, 'days': 3}, None),
    ('plan_actions', 'quick', {'ranges': [[10, 30]], 'amount': 2, 'days': 3, 'start': 12, 'startDate': '2026-12-06', 'startAt': 1}, None),
    ('plan_actions', 'quick', {'removed': True}, None),
    ('day_log_actions', 'quick', {'pages': [10, 11], 'at': 2}, '2026-12-06'),
    ('day_log_actions', 'review', {'pages': [1, 2]}, '2026-11-30'),
    ('day_log_actions', 'hifz', {'start': '2:1:1', 'end': '2:2:5'}, '2026-11-30'),
    ('day_log_actions', 'recent', {'done': True}, '2026-11-30'),
])
def test_planner_actions_owner_only_immutable_and_sequenced(server, collection, kind, data, date):
    base, admin = server
    me, mine = sign_up(base, admin)
    other, theirs = sign_up(base, admin)
    path = f'/api/collections/{collection}/records'
    body = {'user': me, 'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()),
            'created_at': 9999999999999, 'kind': kind, 'data': data}
    if date:
        body['date'] = date
    status, record = call(base, 'POST', path, body, mine)
    assert status == 200, record
    assert record['seq'] == 1 and record['created_at'] < body['created_at']
    assert call(base, 'POST', path, body, mine)[0] == 400
    body['uuid'] = str(uuid.uuid4())
    assert call(base, 'POST', path, body, mine)[1]['seq'] == 2
    assert call(base, 'GET', path, None, theirs)[1]['items'] == []
    assert call(base, 'GET', f'{path}/{record["id"]}', None, theirs)[0] == 404
    assert call(base, 'GET', path)[1]['items'] == []
    assert call(base, 'POST', path, body, theirs)[0] in (400, 403)
    assert call(base, 'POST', path, body)[0] in (400, 403)
    assert call(base, 'PATCH', f'{path}/{record["id"]}', {'data': {}}, mine)[0] in (403, 404)
    assert call(base, 'DELETE', f'{path}/{record["id"]}', None, mine)[0] in (403, 404)
    body.update(uuid=str(uuid.uuid4()), kind='invalid')
    assert call(base, 'POST', path, body, mine)[0] == 400


@pytest.mark.parametrize('collection,kind,data,date', [
    ('plan_actions', 'review', {}, None),
    ('plan_actions', 'quick', {'removed': False}, None),
    ('plan_actions', 'quick', {'removed': True, 'days': 3}, None),
    ('plan_actions', 'quick', {'ranges': [[10, 30]], 'amount': 2, 'days': 8}, None),
    ('plan_actions', 'quick', {'ranges': [[10, 30]], 'amount': 2, 'days': 3, 'start': 12}, None),
    ('day_log_actions', 'quick', {'pages': []}, '2026-12-06'),
    ('day_log_actions', 'quick', {'pages': [605]}, '2026-12-06'),
    ('day_log_actions', 'quick', {'pages': [10], 'at': 'bad'}, '2026-12-06'),
    ('day_log_actions', 'quick', {'removed': True}, '2026-12-06'),
    ('plan_actions', 'review', {'ranges': [[10, 1]], 'amount': 2, 'days': 5}, None),
    ('plan_actions', 'review', {'ranges': [[1, 10]], 'amount': 0, 'days': 5}, None),
    ('plan_actions', 'hifz', {'ranges': [[1, 10]], 'unit': 'bad', 'recent': 1}, None),
    ('plan_actions', 'review', {'removed': False}, None),
    ('plan_actions', 'review', {'ranges': [[1, 10]], 'amount': 2, 'days': 5, 'start': 3}, None),
    ('plan_actions', 'review', {'ranges': [[1, 10]], 'amount': 2, 'days': 5, 'start': 3, 'startDate': '2026-02-30', 'startAt': 1}, None),
    ('day_log_actions', 'review', {'pages': [1], 'at': 'x'}, '2026-11-30'),
    ('plan_actions', 'hifz', {'removed': True, 'unit': 'half'}, None),
    ('day_log_actions', 'review', {'removed': True}, '2026-11-30'),
    ('day_log_actions', 'recent', {'done': True}, '2026-02-30'),
    ('day_log_actions', 'recent', {'done': 1}, '2026-11-30'),
    ('day_log_actions', 'review', {'pages': [605]}, '2026-11-30'),
    ('day_log_actions', 'hifz', {'start': '2:3:1', 'end': '2:2:1'}, '2026-11-30'),
])
def test_planner_payload_validation(server, collection, kind, data, date):
    base, admin = server
    me, mine = sign_up(base, admin)
    body = {'user': me, 'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()),
            'created_at': 1000, 'kind': kind, 'data': data}
    if date:
        body['date'] = date
    assert call(base, 'POST', f'/api/collections/{collection}/records', body, mine)[0] == 400


@pytest.mark.parametrize('days', [None, 0, 8, 1.5, '5', True])
def test_hifz_rejects_invalid_days(server, days):
    base, admin = server
    me, mine = sign_up(base, admin)
    body = {'user': me, 'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()),
            'created_at': 1000, 'kind': 'hifz',
            'data': {'ranges': [[1, 10]], 'unit': 'half', 'recent': 10, 'days': days}}
    assert call(base, 'POST', '/api/collections/plan_actions/records', body, mine)[0] == 400


CONFIG = '/api/collections/app_config/records/appconfig000001'


def multipart(base, method, path, fields, files, token):
    boundary = uuid.uuid4().hex
    body = b''
    for name, value in fields.items():
        body += (f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"\r\n\r\n'
                 f'{value}\r\n').encode()
    for name, (filename, content) in files.items():
        body += (f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"; '
                 f'filename="{filename}"\r\nContent-Type: application/vnd.android.package-archive'
                 f'\r\n\r\n').encode() + content + b'\r\n'
    body += f'--{boundary}--\r\n'.encode()
    request = urllib.request.Request(base + path, method=method, data=body, headers={
        'Content-Type': f'multipart/form-data; boundary={boundary}', 'Authorization': token})
    try:
        with urllib.request.urlopen(request) as response:
            return response.status, json.loads(response.read())
    except urllib.error.HTTPError as error:
        return error.code, json.loads(error.read() or b'null')


def get_page(base, path):
    try:
        with urllib.request.urlopen(base + path) as response:
            return response.status, response.headers.get('Content-Type'), response.read()
    except urllib.error.HTTPError as error:
        return error.code, error.headers.get('Content-Type'), error.read()


def release(version, *changes):
    return {'version': version, 'date': '2026-12-04', 'changes': list(changes) or ['تحسينات']}


def test_only_the_owner_changes_the_update_config(server):
    base, admin = server
    _, mine = sign_up(base, admin)
    for token in [None, mine]:
        assert call(base, 'GET', '/api/collections/app_config/records', None, token)[0] == 403
        assert call(base, 'POST', '/api/collections/app_config/records',
                    {'latest_apk_version': '9.0.0', 'min_supported_apk_version': '9.0.0'}, token)[0] in (400, 403)
        assert call(base, 'PATCH', CONFIG, {'min_supported_apk_version': '1.0.0'}, token)[0] in (403, 404)
        assert call(base, 'DELETE', CONFIG, None, token)[0] in (403, 404)
    assert call(base, 'GET', CONFIG)[0] == 200


def test_a_published_apk_drives_the_update_prompt_and_page(server):
    base, admin = server
    status, seeded = call(base, 'GET', '/api/mushaf/config?version=1.0.0')
    assert status == 200, seeded
    assert seeded == {'latest_apk_version': '1.0.0', 'min_supported_apk_version': '1.0.0',
                      'update': 'none', 'download_url': 'https://mushaf.ahmadjz.tech/app',
                      'apk_url': None, 'changelog': []}
    assert call(base, 'GET', '/api/mushaf/config?version=1.0')[0] == 400
    status, kind, page = get_page(base, '/app')
    assert status == 200 and kind.startswith('text/html') and 'لا يوجد ملف للتحميل بعد' in page.decode()
    description = ('<p>مصحف التثبيت: مصحف المدينة (١٤٤١) بكلمات باهتة، تُظهر فيه الكلمات التي تنساها وتعلّمها'
                   ' لتراها كلما راجعت، مع ورد يومي لمراجعة المحفوظ والحفظ الجديد وإحصائيات،'
                   ' ومزامنة بين الهاتف والجهاز اللوحي والويب.</p>')
    assert '<h1>مصحف التثبيت</h1>\n' + description in page.decode()
    assert '<svg class="icon"' in page.decode() and 'rel="icon"' in page.decode()
    assert '<a class="button secondary" href="/">جرّبه في المتصفح مباشرة</a>' in page.decode()
    assert 'بلا حساب، وتسجيل الدخول اختياري لمزامنة علاماتك' in page.decode()
    assert 'يحتاج حسابًا' not in page.decode()
    assert call(base, 'PATCH', CONFIG, {'latest_apk_version': '1.1.0'}, admin)[0] == 400

    changelog = json.dumps([release('1.0.0', 'أول إصدار'), release('1.1.0', '<script>x</script>')])
    status, published = multipart(base, 'PATCH', CONFIG, {'latest_apk_version': '1.1.0', 'changelog': changelog},
                                  {'apk': ('mushaf-1.1.0.apk', b'APK-BYTES')}, admin)
    assert status == 200, published

    status, config = call(base, 'GET', '/api/mushaf/config?version=1.0.0')
    assert config['update'] == 'optional'
    assert [entry['version'] for entry in config['changelog']] == ['1.1.0']
    assert config['apk_url'].startswith('https://mushaf.ahmadjz.tech/api/files/app_config/appconfig000001/')
    assert call(base, 'GET', '/api/mushaf/config?version=1.1.0')[1]['update'] == 'none'
    assert call(base, 'GET', '/api/mushaf/config?version=2.0.0')[1]['update'] == 'none'
    status, _, apk = get_page(base, config['apk_url'].replace('https://mushaf.ahmadjz.tech', ''))
    assert (status, apk) == (200, b'APK-BYTES')

    status, kind, page = get_page(base, '/app')
    text = page.decode()
    assert status == 200 and kind.startswith('text/html')
    assert '1.1.0' in text and 'أول إصدار' in text and 'dir="rtl"' in text
    assert config['apk_url'].replace('https://mushaf.ahmadjz.tech', '') in text
    assert '<script>x' not in text and '&lt;script&gt;x' in text

    assert call(base, 'PATCH', CONFIG, {'min_supported_apk_version': '1.1.0'}, admin)[0] == 200
    assert call(base, 'GET', '/api/mushaf/config?version=1.0.0')[1]['update'] == 'required'

    for body in [{'min_supported_apk_version': '1.2.0'},
                 {'apk': None},
                 {'changelog': json.dumps([{'version': '1.1', 'date': '2026-12-04', 'changes': ['x']}])},
                 {'changelog': json.dumps([release('1.1.0'), release('1.1.0')])}]:
        assert call(base, 'PATCH', CONFIG, body, admin)[0] == 400, body
    status, _ = multipart(base, 'PATCH', CONFIG, {'latest_apk_version': '1.0.5'},
                          {'apk': ('old.apk', b'OLD')}, admin)
    assert status == 400
    status, _ = multipart(base, 'PATCH', CONFIG, {'latest_apk_version': '1.2.0'},
                          {'apk': ('new.apk', b'NEW')}, admin)
    assert status == 400


def test_telegram_download_is_public_and_beside_the_apk(server):
    base, admin = server
    link = '<a class="button secondary" href="https://t.me/thabit_mushaf">تحميل من تيليجرام</a>'
    for path in ['/app', '/app/']:
        status, _, page = get_page(base, path)
        assert status == 200 and link in page.decode()
    status, published = multipart(base, 'PATCH', CONFIG,
                                 {'latest_apk_version': '1.2.0', 'changelog': json.dumps([release('1.2.0')])},
                                 {'apk': ('telegram.apk', b'TELEGRAM-APK')}, admin)
    assert status == 200, published
    text = get_page(base, '/app')[2].decode()
    assert text.index('download>تحميل الإصدار') < text.index(link) < text.index('جرّبه في المتصفح مباشرة')
    assert call(base, 'GET', '/api/mushaf/config')[1]['download_url'].endswith('/app')



def test_two_unverified_users_own_status_and_all_action_collections(server):
    base, admin = server
    sessions = []
    for _ in range(2):
        user, email, password = sign_up(base, admin, verified=False)
        status, auth = call(base, 'POST', '/api/collections/users/auth-with-password', {'identity': email, 'password': password})
        assert status == 200
        sessions.append((user, auth['token']))
    for (me, mine), (other, theirs) in [sessions, sessions[::-1]]:
        own = f'/api/collections/users/records/{me}'
        assert call(base, 'GET', own, token=mine)[1]['verified'] is False
        assert call(base, 'GET', own, token=theirs)[0] == 404
        assert call(base, 'PATCH', own, {'verified': True}, mine)[0] >= 400
        assert call(base, 'GET', own, token=mine)[1]['verified'] is False
        assert call(base, 'DELETE', own, token=mine)[0] >= 400
        status, headers, _ = fetch(base, 'POST', '/api/mushaf/session', token=mine)
        assert status == 204
        assert fetch(base, 'GET', MUSHAF_PAGE, cookie=session_cookie(headers).value)[0] == 200
        for name, fields in [
            ('word_actions', {'word': WORD, 'black': True, 'counted': False}),
            ('mark_actions', {'word': WORD, 'kind': 'line', 'style': 'singleLine', 'color': 'red'}),
            ('bookmark_actions', {'page': 50, 'saved': True}),
            ('plan_actions', {'kind': 'quick', 'data': {'ranges': [[50, 60]], 'amount': 2, 'days': 3}}),
            ('day_log_actions', {'kind': 'quick', 'date': '2026-12-11', 'data': {'pages': [50]}}),
        ]:
            path = f'/api/collections/{name}/records'
            body = {'user': me, 'uuid': str(uuid.uuid4()), 'device': str(uuid.uuid4()), 'created_at': 1000, **fields}
            status, record = call(base, 'POST', path, body, mine)
            assert status == 200, record
            assert call(base, 'GET', path+'/'+record['id'], token=mine)[0] == 200
            assert call(base, 'GET', path+'/'+record['id'], token=theirs)[0] == 404
            assert call(base, 'GET', path+f'?filter=(user="{me}")', token=theirs)[1]['items'] == []
            assert call(base, 'POST', path, {**body, 'uuid': str(uuid.uuid4())}, theirs)[0] >= 400


def test_expired_session_is_refused_but_public_reading_still_works(server):
    base, admin = server
    collection = call(base, 'GET', '/api/collections/users', token=admin)[1]
    options = dict(collection['authToken'])
    assert call(base, 'PATCH', '/api/collections/users', {'authToken': {'duration': 10}}, admin)[0] == 200
    try:
        _, token = sign_up(base, admin)
        time.sleep(10.3)
        assert fetch(base, 'POST', '/api/mushaf/session', token=token)[0] in (401, 403)
        assert fetch(base, 'GET', MUSHAF_PAGE, cookie=token)[2] == b'{"page": 50}'
    finally:
        assert call(base, 'PATCH', '/api/collections/users', {'authToken': options}, admin)[0] == 200


@pytest.mark.parametrize('path', [
    '/assets/assets/../escape-sentinel.txt',
    '/assets/assets/./../escape-sentinel.txt',
    '/assets/assets/mushaf/../../escape-sentinel.txt',
    '/assets/assets/%2e%2e/escape-sentinel.txt',
    '/assets/assets/%2e%2e%2fescape-sentinel.txt',
    '/assets/assets/mushaf/%2e%2e/%2e%2e/escape-sentinel.txt',
    '/assets/assets/%252e%252e%252fescape-sentinel.txt',
])
def test_public_assets_cannot_escape_private_directory(server, path):
    base, _ = server
    status, headers, body = fetch(base, 'GET', path)
    for _ in range(3):
        assert b'OUTSIDE-PRIVATE-SENTINEL' not in body
        if status not in (301, 307, 308):
            break
        status, headers, body = fetch(base, 'GET', headers['Location'])
    assert b'OUTSIDE-PRIVATE-SENTINEL' not in body
    assert status in (400, 404)


@pytest.mark.parametrize('path', [
    '/assets/assets/mushaf/',
    '/assets/assets/mushaf/outside-file',
    '/assets/assets/mushaf/outside-dir/escape-sentinel.txt',
])
def test_public_assets_refuse_symlink_escape(server, path):
    base, _ = server
    status, _, body = fetch(base, 'GET', path)
    assert status == 404
    assert b'OUTSIDE-PRIVATE-SENTINEL' not in body
    status, headers, body = fetch(base, 'GET', MUSHAF_PAGE)
    assert (status, body) == (200, b'{"page": 50}')
    assert 'no-store' in headers['Cache-Control']


@pytest.mark.parametrize('server', ['private', 'web'], indirect=True)
def test_public_assets_refuse_symlinked_roots(server):
    base, _ = server
    status, _, body = fetch(base, 'GET', MUSHAF_PAGE)
    assert status == 404
    assert b'OUTSIDE-PRIVATE-SENTINEL' not in body
