import concurrent.futures
import email
import json
import os
import re
import shutil
import time
from urllib.request import urlopen

import pytest
from invite_support import LocalPB, OWNER_ID, PASSWORD, ROOT

pytestmark = pytest.mark.skipif(not os.environ.get('PB_BIN'), reason='set PB_BIN to PocketBase 0.40.4')


@pytest.fixture
def pb():
    instance = LocalPB()
    try:
        yield instance
    finally:
        instance.close()


def records(pb, name):
    return pb.request('GET', f'/api/collections/{name}/records?perPage=100', token=pb.admin)[1]['items']


def test_fixture_collection_changes_leave_source_migrations_unchanged(tmp_path):
    migrations = tmp_path / 'migrations'
    shutil.copytree(ROOT / 'server/pb_migrations', migrations)
    before = {path.name: path.read_bytes() for path in migrations.glob('*.js')}
    instance = LocalPB(migrations=migrations)
    try:
        status, result = instance.request('PATCH', '/api/collections/users',
            {'passwordResetToken': {'duration': 10}}, instance.admin)
        assert status == 200, result
        assert {path.name: path.read_bytes() for path in migrations.glob('*.js')} == before
    finally:
        instance.close()


def token_from(pb, marker):
    for _ in range(100):
        for raw in reversed(pb.smtp.messages):
            message = email.message_from_bytes(raw)
            content = next(part for part in message.walk() if part.get_content_type() == 'text/html').get_payload(decode=True).decode()
            match = re.search(re.escape(marker) + r'#([^"<>\s]+)', content)
            if match: return match[1], content
        time.sleep(.03)
    raise AssertionError('mail missing')


def test_owner_invites_are_private_and_users_cannot_delete(pb):
    status, invitation = pb.invite()
    assert status == 201, invitation
    code = invitation['code']
    assert re.fullmatch('[ABCDEFGHJKLMNPQRSTUVWXYZ]{20}', code)
    invite = records(pb, 'invites')[0]
    assert code not in json.dumps(invite)
    assert invite['created_by'] == OWNER_ID
    from datetime import datetime
    parse = lambda value: datetime.fromisoformat(value.replace('Z', '+00:00'))
    assert (parse(invite['expires_at']) - parse(invite['created'])).total_seconds() == 604800
    friend = pb.user()
    friend_token = pb.login(friend['email'])
    for auth in [None, friend_token, pb.owner_token]:
        for method, suffix, body in [('GET', '', None), ('GET', '/' + invite['id'], None),
            ('POST', '', {'code_hash': 'x'}), ('PATCH', '/' + invite['id'], {'used_at': 'x'}),
            ('DELETE', '/' + invite['id'], None)]:
            assert pb.request(method, '/api/collections/invites/records' + suffix, body, auth)[0] >= 400
    assert pb.request('DELETE', f'/api/collections/users/records/{friend["id"]}', token=friend_token)[0] >= 400
    assert pb.request('POST', '/api/collections/users/records',
        {'email': 'direct@test.local', 'password': PASSWORD, 'passwordConfirm': PASSWORD})[0] >= 400


def test_owner_capability_and_unverified_ordinary_superuser_refused(pb):
    friend = pb.user()
    for auth in [None, pb.admin, pb.login(friend['email'])]:
        assert pb.request('POST', '/api/mushaf/invites', {}, auth)[0] in (401, 403)
    assert pb.request('GET', '/api/mushaf/account-capabilities', token=pb.owner_token)[1] == {'canInvite': True}
    assert pb.request('GET', '/api/mushaf/account-capabilities', token=pb.login(friend['email']))[1] == {'canInvite': False}
    pb.request('PATCH', f'/api/collections/users/records/{OWNER_ID}', {'verified': False}, pb.admin)
    assert pb.invite()[0] in (401, 403)


@pytest.mark.parametrize('config', ['', 'wrong0000000000'])
def test_missing_or_wrong_owner_config(config):
    instance = LocalPB(owner=config)
    try:
        assert instance.invite()[0] == 403
    finally:
        instance.close()


def test_signup_normalizes_code_sends_arabic_mail_and_never_authenticates(pb):
    status, invitation = pb.invite()
    assert status == 201, invitation
    code = ' - '.join(invitation['code'].lower()[i:i+4] for i in range(0, 20, 4))
    status, result = pb.signup(' ' + code + ' ', email='new@test.local', verified=True, created_by='attacker')
    assert status == 201, result
    assert result == {'verificationSent': True}
    users = [user for user in records(pb, 'users') if user['email'] == 'new@test.local']
    assert len(users) == 1 and users[0]['verified'] is False
    assert users[0]['name'] == 'صديق'
    assert records(pb, 'invites')[0]['used_by'] == users[0]['id']
    assert pb.request('POST', '/api/collections/users/auth-with-password',
        {'identity': 'new@test.local', 'password': PASSWORD})[0] == 403
    token, html = token_from(pb, '/auth/verify')
    assert 'dir="rtl"' in html and 'الرسائل غير المرغوب' in html
    assert '/_/' not in html
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': token})[0] == 204
    assert pb.login('new@test.local')
    assert pb.signup(invitation['code'])[0] == 400


def test_invalid_expired_foreign_and_boundary_invites_are_refused(pb):
    assert pb.signup('A' * 20)[0] == 400
    status, invitation = pb.invite()
    assert status == 201, invitation
    invite = records(pb, 'invites')[0]
    for changes in [{'expires_at': '2000-01-01 00:00:00Z'}, {'expires_at': '2026-01-01 00:00:00Z'},
        {'created_by': pb.user()['id'], 'expires_at': '2099-01-01 00:00:00Z'}]:
        pb.request('PATCH', '/api/collections/invites/records/' + invite['id'], changes, pb.admin)
        assert pb.signup(invitation['code'])[0] == 400
    assert len(records(pb, 'users')) == 2


def test_duplicate_and_validation_errors_do_not_consume_invite(pb):
    _, invitation = pb.invite()
    for fields in [{'email': 'owner@test.local'}, {'email': 'bad'}, {'password': 'x'}, {'name': ''}]:
        status, result = pb.signup(invitation['code'], **fields)
        assert status == 400, result
        assert records(pb, 'invites')[0]['used_by'] == ''
    assert result['message']
    status, duplicate = pb.signup(invitation['code'], email='owner@test.local')
    assert duplicate['message'] == 'تعذّر إنشاء الحساب بهذا البريد. إن كان لك حساب فسجّل الدخول أو استخدم نسيت كلمة المرور.'
    assert pb.signup(invitation['code'])[0] == 201


def test_concurrent_redemption_creates_exactly_one_user(pb):
    _, invitation = pb.invite()
    before = len(records(pb, 'users'))
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
        results = list(pool.map(lambda _: pb.signup(invitation['code']), range(2)))
    assert sorted(status for status, _ in results) == [201, 400]
    assert len(records(pb, 'users')) == before + 1


def test_smtp_failure_is_recoverable_without_reusing_invite(pb):
    _, invitation = pb.invite()
    pb.smtp.fail = True
    assert pb.signup(invitation['code'], email='recover@test.local') == (201, {'verificationSent': False})
    assert pb.signup(invitation['code'], email='recover@test.local')[0] == 400
    assert len([u for u in records(pb, 'users') if u['email'] == 'recover@test.local']) == 1
    pb.smtp.fail = False
    assert pb.request('POST', '/api/collections/users/request-verification', {'email': 'recover@test.local'})[0] == 204
    token, _ = token_from(pb, '/auth/verify')
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': token})[0] == 204


def test_reset_verifies_invalidates_token_and_replay_is_refused(pb):
    _, invitation = pb.invite()
    pb.signup(invitation['code'], email='reset@test.local')
    assert pb.request('POST', '/api/collections/users/request-password-reset', {'email': 'reset@test.local'})[0] == 204
    token, html = token_from(pb, '/auth/reset-password')
    assert 'dir="rtl"' in html and 'الرسائل غير المرغوب' in html
    body = {'token': token, 'password': 'replacement-password-123', 'passwordConfirm': 'replacement-password-123'}
    assert pb.request('POST', '/api/collections/users/confirm-password-reset', body) == (204, None)
    assert pb.request('POST', '/api/collections/users/confirm-password-reset', body)[0] == 400
    pb.login('reset@test.local', body['password'])
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': 'invalid'})[0] == 400


def test_upgrade_preserves_smtp_appurl_and_locks_deletion(tmp_path):
    migrations = tmp_path / 'old_migrations'; migrations.mkdir()
    for source in (ROOT / 'server/pb_migrations').glob('*.js'):
        if 'invite_signup' not in source.name: shutil.copy(source, migrations)
    instance = LocalPB(migrations=migrations)
    try:
        instance.settings({'meta': {'appURL': 'https://preserved.test'}})
        before = instance.request('GET', '/api/settings', token=instance.admin)[1]
        instance.stop()
        instance.args[1] = '--migrationsDir=' + str(ROOT / 'server/pb_migrations')
        instance.start()
        after = instance.request('GET', '/api/settings', token=instance.admin)[1]
        assert after['smtp'] == before['smtp']
        assert after['meta']['appURL'] == 'https://preserved.test'
        assert after['meta']['appName'] == 'مصحف التثبيت'
        collection = instance.request('GET', '/api/collections/users', token=instance.admin)[1]
        assert collection['deleteRule'] is None and collection['createRule'] is None
    finally:
        instance.close()


def test_enabled_rate_limits_and_forwarded_ip_spoofing():
    instance = LocalPB(limits=True)
    try:
        settings = instance.request('GET', '/api/settings', token=instance.admin)[1]
        rules = {rule['label']: rule for rule in settings['rateLimits']['rules']}
        assert rules['POST /api/mushaf/signup']['duration'] == 600
        statuses = [instance.request('POST', '/api/mushaf/signup', {'code': 'bad'},
            headers={'X-Forwarded-For': f'198.51.100.{i}, 203.0.113.1'})[0] for i in range(11)]
        assert statuses == [400] * 10 + [429]
        assert instance.request('POST', '/api/mushaf/signup', {'code': 'bad'},
            headers={'X-Forwarded-For': '203.0.113.2'})[0] == 400
    finally:
        instance.close()


def test_pages_are_public_isolated_and_csp_compatible(pb):
    for path in ['/auth/verify', '/auth/reset-password']:
        with urlopen(pb.base + path) as response:
            body = response.read().decode()
            assert response.headers['Cache-Control'] == 'no-store'
            assert response.headers['Referrer-Policy'] == 'no-referrer'
            assert "connect-src 'self'" in response.headers['Content-Security-Policy']
            assert 'nonce-' in response.headers['Content-Security-Policy']
            assert 'history.replaceState' in body
            assert '/assets/' not in body and 'dir="rtl"' in body


def test_reset_expires_and_old_auth_session_is_invalidated(pb):
    user = pb.user(email='session@test.local')
    old_token = pb.login(user['email'])
    collection = pb.request('GET', '/api/collections/users', token=pb.admin)[1]
    options = dict(collection['passwordResetToken']); options['duration'] = 10
    assert pb.request('PATCH', '/api/collections/users', {'passwordResetToken': options}, pb.admin)[0] == 200
    pb.request('POST', '/api/collections/users/request-password-reset', {'email': user['email']})
    expired, _ = token_from(pb, '/auth/reset-password')
    time.sleep(10.3)
    body = {'token': expired, 'password': 'replacement-password-123', 'passwordConfirm': 'replacement-password-123'}
    assert pb.request('POST', '/api/collections/users/confirm-password-reset', body)[0] == 400
    options['duration'] = 1800
    assert pb.request('PATCH', '/api/collections/users', {'passwordResetToken': options}, pb.admin)[0] == 200
    # Fresh account avoids the reset resend cooldown while proving auth token invalidation.
    other = pb.user(email='session2@test.local')
    old_token = pb.login(other['email'])
    pb.smtp.messages.clear()
    pb.request('POST', '/api/collections/users/request-password-reset', {'email': other['email']})
    body['token'], _ = token_from(pb, '/auth/reset-password')
    assert pb.request('POST', '/api/collections/users/confirm-password-reset', body)[0] == 204
    assert pb.request('POST', '/api/collections/users/auth-refresh', {}, old_token)[0] in (401, 403)


def test_invite_expiry_now_is_refused_and_wrong_code_does_not_probe_email(pb):
    _, invitation = pb.invite()
    invite = records(pb, 'invites')[0]
    from datetime import datetime, timezone
    boundary = datetime.now(timezone.utc).isoformat()
    assert pb.request('PATCH', '/api/collections/invites/records/' + invite['id'], {'expires_at': boundary}, pb.admin)[0] == 200
    assert pb.signup(invitation['code'])[0] == 400
    assert records(pb, 'invites')[0]['used_by'] == ''
    assert pb.signup('A' * 20, email='owner@test.local')[1] == pb.signup('A' * 20, email='unknown@test.local')[1]


def test_builtin_mail_limits_apply_to_collection_id_aliases():
    instance = LocalPB(limits=True)
    try:
        collection = instance.request('GET', '/api/collections/users', token=instance.admin)[1]['id']
        statuses = []
        for i in range(11):
            name = 'users' if i % 2 else collection
            statuses.append(instance.request('POST', f'/api/collections/{name}/request-verification',
                {'email': 'unknown@test.local'}, headers={'X-Forwarded-For': '203.0.113.8'})[0])
        assert statuses == [204] * 10 + [429]
    finally:
        instance.close()


def test_owner_quota_across_distinct_ips_with_limits_enabled():
    instance = LocalPB(limits=True)
    try:
        statuses = [instance.request('POST', '/api/mushaf/invites', {}, instance.owner_token,
            {'X-Forwarded-For': f'203.0.113.{i}'})[0] for i in range(1, 12)]
        assert statuses == [201] * 10 + [429]
        assert len(records(instance, 'invites')) == 10
    finally:
        instance.close()


@pytest.mark.parametrize('action,limit,body,accepted', [
    ('request-password-reset', 10, {'email': 'unknown@test.local'}, 204),
    ('confirm-verification', 30, {'token': 'invalid'}, 400),
    ('confirm-password-reset', 30, {'token': 'invalid', 'password': PASSWORD, 'passwordConfirm': PASSWORD}, 400),
])
def test_builtin_auth_thresholds_apply_to_name_and_id_aliases(action, limit, body, accepted):
    instance = LocalPB(limits=True)
    try:
        collection = instance.request('GET', '/api/collections/users', token=instance.admin)[1]['id']
        statuses = [instance.request('POST', f'/api/collections/{"users" if i % 2 else collection}/{action}',
            body, headers={'X-Forwarded-For': '203.0.113.42'})[0] for i in range(limit + 1)]
        assert statuses == [accepted] * limit + [429]
        assert instance.request('POST', f'/api/collections/users/{action}', body,
            headers={'X-Forwarded-For': '203.0.113.43'})[0] == accepted
    finally:
        instance.close()


def test_verification_token_replay_and_changed_email(pb):
    _, invitation = pb.invite()
    assert pb.signup(invitation['code'], email='verify-old@test.local')[0] == 201
    old, _ = token_from(pb, '/auth/verify')
    user = next(user for user in records(pb, 'users') if user['email'] == 'verify-old@test.local')
    assert pb.request('PATCH', f'/api/collections/users/records/{user["id"]}',
        {'email': 'verify-new@test.local'}, pb.admin)[0] == 200
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': old})[0] == 400
    changed = next(record for record in records(pb, 'users') if record['id'] == user['id'])
    assert changed['verified'] is False
    pb.smtp.messages.clear()
    assert pb.request('POST', '/api/collections/users/request-verification', {'email': 'verify-new@test.local'})[0] == 204
    fresh, _ = token_from(pb, '/auth/verify')
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': fresh})[0] == 204
    verified = next(record for record in records(pb, 'users') if record['id'] == user['id'])
    assert verified['verified'] is True
    # PocketBase verification is idempotent for the same, already verified email;
    # replay grants no session and cannot verify an email changed afterwards.
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': fresh}) == (204, None)
    assert next(record for record in records(pb, 'users') if record['id'] == user['id']) == verified
    assert pb.request('PATCH', f'/api/collections/users/records/{user["id"]}',
        {'email': 'verify-later@test.local', 'verified': False}, pb.admin)[0] == 200
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': fresh})[0] == 400
    assert next(record for record in records(pb, 'users') if record['id'] == user['id'])['verified'] is False


def test_verification_token_expiry(pb):
    collection = pb.request('GET', '/api/collections/users', token=pb.admin)[1]
    options = dict(collection['verificationToken']); options['duration'] = 10
    assert pb.request('PATCH', '/api/collections/users', {'verificationToken': options}, pb.admin)[0] == 200
    _, invitation = pb.invite()
    assert pb.signup(invitation['code'], email='verify-expired@test.local')[0] == 201
    token, _ = token_from(pb, '/auth/verify')
    time.sleep(10.3)
    assert pb.request('POST', '/api/collections/users/confirm-verification', {'token': token})[0] == 400
    assert next(user for user in records(pb, 'users') if user['email'] == 'verify-expired@test.local')['verified'] is False


@pytest.mark.parametrize('fields,message', [
    ({'password': '1234567'}, 'كلمة المرور يجب أن تكون 8 أحرف على الأقل'),
    ({'password': '😀' * 7}, 'كلمة المرور يجب أن تكون 8 أحرف على الأقل'),
    ({'password': 'x' * 72}, 'كلمة المرور يجب ألا تتجاوز 71 حرفًا'),
    ({'email': 'owner@test.local', 'password': '1234567'}, 'كلمة المرور يجب أن تكون 8 أحرف على الأقل'),
    ({'email': 'bad'}, 'البريد الإلكتروني غير صالح'),
    ({'email': 'friend@@example.com'}, 'البريد الإلكتروني غير صالح'),
    ({'email': 'friend space@example.com'}, 'البريد الإلكتروني غير صالح'),
])
def test_signup_validation_messages_preserve_usable_invite(pb, fields, message):
    _, invitation = pb.invite()
    before = len(records(pb, 'users'))
    status, result = pb.signup(invitation['code'], **fields)
    assert status == 400 and result['message'] == message + '.'
    invite = records(pb, 'invites')[0]
    assert invite['used_by'] == '' and invite['used_at'] == ''
    assert len(records(pb, 'users')) == before
    assert pb.signup(invitation['code'], email='corrected@test.local')[0] == 201


def test_signup_password_messages_follow_collection_bounds(pb):
    collection = pb.request('GET', '/api/collections/users', token=pb.admin)[1]
    password = next(field for field in collection['fields'] if field['name'] == 'password')
    password.update(min=10, max=12)
    assert pb.request('PATCH', '/api/collections/users', {'fields': collection['fields']}, pb.admin)[0] == 200
    _, invitation = pb.invite()
    for value, message in [
        ('123456789', 'كلمة المرور يجب أن تكون 10 أحرف على الأقل'),
        ('1234567890123', 'كلمة المرور يجب ألا تتجاوز 12 حرفًا'),
    ]:
        status, result = pb.signup(invitation['code'], password=value)
        assert status == 400 and result['message'] == message + '.'
        invite = records(pb, 'invites')[0]
        assert invite['used_by'] == '' and invite['used_at'] == ''
    assert pb.signup(invitation['code'], password='1234567890')[0] == 201
