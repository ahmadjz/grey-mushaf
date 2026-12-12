import fcntl
import hashlib
import importlib.util
import json
import logging
from pathlib import Path
import sys
from types import SimpleNamespace

import pytest

ROOT = Path(__file__).resolve().parents[1]
NAME = 'new.mp4'
CHANNEL_ID = 172
BOT_ID = 28
TITLE = 'أ & <ب> 😀'
DESCRIPTION = 'شرح & <رابط>'
DATA = b'sample video'
CONTENT_HASH = hashlib.sha256(DATA).hexdigest()
HTML_CAPTION = ('<b>أ &amp; &lt;ب&gt; 😀</b>\n\nشرح &amp; &lt;رابط&gt;'
                '\n\nكل الشروحات: https://mushaf.ahmadjz.tech/tutorials')
RENDERED = f'{TITLE}\n\n{DESCRIPTION}\n\nكل الشروحات: https://mushaf.ahmadjz.tech/tutorials'
ARGS = ['--file', NAME, '--sha256', CONTENT_HASH, '--duration', '4.5']
NEW_ARGS = [*ARGS, '--new-entry']


class Attribute(SimpleNamespace):
    pass


class Video(Attribute):
    pass


class Filename(Attribute):
    pass


class Animated(Attribute):
    pass


class Bold(Attribute):
    pass


class MessageEmpty:
    pass


class FakeTelegram:
    def __init__(self, ledger):
        self.ledger = ledger
        self.types = SimpleNamespace(DocumentAttributeVideo=Video, DocumentAttributeFilename=Filename,
                                     DocumentAttributeAnimated=Animated, MessageEntityBold=Bold,
                                     MessageEmpty=MessageEmpty)
        self.peer = SimpleNamespace(channel_id=CHANNEL_ID)
        self.calls = []
        self.animation = False
        self.remove_fails = False
        self.auth_fails = False
        self.send_fails = False
        self.bad_caption = False
        self.removed = False
        self.message = None

    def TelegramClient(self, *args, **kwargs):
        self.calls.append('client')
        return self

    async def connect(self):
        pass

    async def is_user_authorized(self):
        return not self.auth_fails

    async def sign_in(self, bot_token):
        logging.error('auth error contains %s', bot_token)
        raise ValueError(f'authentication failed with {bot_token}')

    async def get_me(self):
        return SimpleNamespace(bot=True, username='thabit_mushaf_bot', id=BOT_ID)

    async def get_input_entity(self, channel):
        assert channel == '@thabit_mushaf'
        return self.peer

    async def send_file(self, peer, path, **kwargs):
        self.calls.append('send')
        assert json.loads(self.ledger.read_bytes())[NAME]['status'] == 'pending'
        with (self.ledger.parent / 'post.lock').open() as concurrent:
            with pytest.raises(BlockingIOError):
                fcntl.flock(concurrent, fcntl.LOCK_EX | fcntl.LOCK_NB)
        assert Path(path).read_bytes() == DATA
        assert kwargs['parse_mode'] == 'html' and kwargs['caption'] == HTML_CAPTION
        assert kwargs['supports_streaming'] and kwargs['nosound_video']
        assert kwargs['mime_type'] == 'video/mp4'
        if self.send_fails:
            raise TimeoutError('no acknowledgement')
        self.removed = False
        self.message = self.make_message(kwargs['attributes'])
        return self.message

    def make_message(self, attrs=None):
        attrs = attrs or [Filename(file_name=NAME), Video(w=860, h=1864, duration=4.5,
                                                         supports_streaming=True)]
        if self.animation:
            attrs += [Animated()]
        length = len(TITLE.encode('utf-16-le')) // 2
        document = SimpleNamespace(attributes=attrs, mime_type='video/mp4', size=len(DATA))
        return SimpleNamespace(id=19, document=document, message=RENDERED,
                               entities=[Bold(offset=0, length=length - self.bad_caption)])

    async def get_messages(self, peer, ids):
        self.calls.append('fetch')
        return MessageEmpty() if self.removed else self.message

    async def delete_messages(self, peer, ids):
        assert ids == [19]
        self.calls.append('delete')
        self.removed = not self.remove_fails

    async def download_media(self, message, file):
        assert file is bytes
        return DATA

    async def disconnect(self):
        pass


@pytest.fixture
def poster(tmp_path, monkeypatch):
    spec = importlib.util.spec_from_file_location('tutorial_poster', ROOT / 'scripts/post_tutorial_telegram.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    state, publication = tmp_path / 'state', tmp_path / 'web'
    state.mkdir(mode=0o700)
    publication.mkdir()
    ledger = state / 'tutorials.json'
    ledger.write_text(json.dumps({'old.mp4': {'sha256': 'e' * 64, 'status': 'sent',
                                            'channel_id': CHANNEL_ID, 'bot_id': BOT_ID,
                                            'nosound_video': True, 'message_id': 12}}))
    ledger.chmod(0o600)
    (publication / NAME).write_bytes(DATA)
    (publication / 'manifest.json').write_text(json.dumps([
        {'file': 'old.mp4', 'title': 'شرح سابق', 'description': 'وصف'},
        {'file': NAME, 'title': TITLE, 'description': DESCRIPTION},
    ]))
    monkeypatch.setattr(module, 'MEDIA', publication)
    monkeypatch.setattr(module.setup, 'STATE', state)
    monkeypatch.setattr(module.setup, 'TRUST_ROOT', tmp_path)
    monkeypatch.setattr(module.setup, 'OWNER', state.stat().st_uid)
    monkeypatch.setattr(module.setup, 'load_credentials', lambda: {
        'TELEGRAM_BOT_TOKEN': f'{BOT_ID}:sentinel-secret-token',
        'TELEGRAM_API_ID': '991', 'TELEGRAM_API_HASH': 'sentinel-secret-hash',
        'TELEGRAM_CHANNEL': '@thabit_mushaf',
    })
    monkeypatch.setattr(module.setup, 'check_dependencies', lambda expected: None)
    transport = FakeTelegram(ledger)
    monkeypatch.setitem(sys.modules, 'telethon', transport)
    previous = logging.root.manager.disable
    yield module, ledger, transport
    logging.disable(previous)


def test_confirmed_ledger_records_are_verified_and_skipped(poster, capsys):
    module, ledger, transport = poster
    assert module.main(NEW_ARGS) == 0
    assert module.main(ARGS) == 0
    records = json.loads(ledger.read_bytes())
    assert records['old.mp4']['message_id'] == 12
    assert records[NAME]['message_id'] == 19
    assert records[NAME]['status'] == 'sent'
    assert records[NAME]['sha256'] == hashlib.sha256(DATA + HTML_CAPTION.encode()).hexdigest()
    assert transport.calls.count('send') == 1
    assert capsys.readouterr().out.count('https://t.me/thabit_mushaf/19') == 2


@pytest.mark.parametrize('bad_state', ['missing', 'malformed', 'duplicate', 'empty', 'channel', 'bot'])
def test_bad_ledger_refuses_to_send(poster, bad_state):
    module, ledger, transport = poster
    if bad_state == 'missing':
        ledger.unlink()
    elif bad_state == 'malformed':
        ledger.write_text('{"old.mp4":')
    elif bad_state == 'duplicate':
        row = next(iter(json.loads(ledger.read_bytes()).values()))
        ledger.write_text('{"old.mp4": ' + json.dumps(row) + ', "old.mp4": ' + json.dumps(row) + '}')
    elif bad_state == 'empty':
        ledger.write_text('{}')
    else:
        records = json.loads(ledger.read_bytes())
        records['old.mp4'][bad_state + '_id'] += 1
        ledger.write_text(json.dumps(records))
    assert module.main(NEW_ARGS) != 0
    assert 'send' not in transport.calls
    if bad_state in {'missing', 'malformed', 'duplicate', 'empty', 'bot'}:
        assert 'client' not in transport.calls


def test_dry_run_does_not_authenticate_send_or_write_state(poster):
    module, ledger, transport = poster
    assert module.main(NEW_ARGS) == 0
    transport.calls.clear()
    before = {p.name: p.read_bytes() for p in ledger.parent.iterdir()}
    assert module.main([*ARGS, '--dry-run']) == 0
    assert not transport.calls
    assert {p.name: p.read_bytes() for p in ledger.parent.iterdir()} == before


@pytest.mark.parametrize('missing', ['old.mp4', NAME])
def test_dry_run_refuses_incomplete_live_history(poster, capsys, missing):
    module, ledger, transport = poster
    if missing != NAME:
        assert module.main(NEW_ARGS) == 0
        rows = json.loads(ledger.read_bytes())
        del rows[missing]
        ledger.write_text(json.dumps(rows))
        transport.calls.clear()
    before = ledger.read_bytes()
    assert module.main([*ARGS, '--dry-run']) != 0
    assert f'live tutorial {missing} lacks a confirmed ledger entry' in capsys.readouterr().err
    assert ledger.read_bytes() == before
    assert not transport.calls


def test_authentication_errors_and_logs_hide_credentials(poster, caplog, capsys):
    module, ledger, transport = poster
    transport.auth_fails = True
    assert module.main(NEW_ARGS) != 0
    captured = capsys.readouterr()
    assert 'sentinel-secret' not in captured.out + captured.err + caplog.text
    assert 'send' not in transport.calls
    assert NAME not in json.loads(ledger.read_bytes())


def test_lost_acknowledgement_is_never_resent(poster):
    module, ledger, transport = poster
    transport.send_fails = True
    assert module.main(NEW_ARGS) != 0
    assert json.loads(ledger.read_bytes())[NAME]['status'] == 'pending'
    assert module.main(ARGS) != 0
    assert transport.calls.count('send') == 1


def test_renamed_recording_cannot_bypass_pending_fingerprint(poster, capsys):
    module, _, transport = poster
    transport.send_fails = True
    assert module.main(NEW_ARGS) != 0
    manifest = module.MEDIA / 'manifest.json'
    entries = json.loads(manifest.read_bytes())
    # Exercise the fingerprint guard independently of the live history guard.
    rename = 'renamed.mp4'
    entries[-1]['file'] = rename
    manifest.write_text(json.dumps(entries))
    (module.MEDIA / NAME).rename(module.MEDIA / rename)
    renamed = [rename if arg == NAME else arg for arg in NEW_ARGS]
    assert module.main(renamed) != 0
    assert 'fingerprint already belongs to new.mp4' in capsys.readouterr().err
    assert transport.calls.count('send') == 1


def test_preexisting_tutorial_missing_ledger_entry_cannot_send(poster, capsys):
    module, ledger, transport = poster
    assert module.main(NEW_ARGS) == 0
    rows = json.loads(ledger.read_bytes())
    del rows[NAME]
    ledger.write_text(json.dumps(rows))
    assert module.main(ARGS) != 0
    assert 'live tutorial new.mp4 lacks a confirmed ledger entry' in capsys.readouterr().err
    assert transport.calls.count('send') == 1


def test_new_tutorial_refuses_incomplete_live_history(poster, capsys):
    module, _, transport = poster
    manifest = module.MEDIA / 'manifest.json'
    entries = json.loads(manifest.read_bytes())
    entries.insert(1, {**entries[0], 'file': 'missing.mp4'})
    manifest.write_text(json.dumps(entries))
    assert module.main(NEW_ARGS) != 0
    assert 'live tutorial missing.mp4 lacks a confirmed ledger entry' in capsys.readouterr().err
    assert not transport.calls


def test_new_tutorial_can_send_when_a_later_append_has_no_ledger_row(poster):
    module, _, transport = poster
    manifest = module.MEDIA / 'manifest.json'
    entries = json.loads(manifest.read_bytes())
    manifest.write_text(json.dumps([*entries, {**entries[0], 'file': 'later.mp4'}]))
    assert module.main(NEW_ARGS) == 0
    assert transport.calls.count('send') == 1


def test_title_whitespace_fails_before_telegram(poster, capsys):
    module, _, transport = poster
    manifest = module.MEDIA / 'manifest.json'
    entries = json.loads(manifest.read_bytes())
    entries[-1]['title'] += '\n'
    manifest.write_text(json.dumps(entries))
    assert module.main(ARGS) != 0
    assert 'title has leading or trailing whitespace' in capsys.readouterr().err
    assert not transport.calls


@pytest.mark.parametrize('remove_fails', [False, True])
def test_animation_is_removed_and_absence_verified_or_left_pending(poster, remove_fails):
    module, ledger, transport = poster
    transport.animation = True
    transport.remove_fails = remove_fails
    assert module.main(NEW_ARGS) != 0
    record = json.loads(ledger.read_bytes())[NAME]
    assert record['status'] == ('pending' if remove_fails else 'deleted-animation')
    assert record['message_id'] == 19
    assert transport.calls[-2:] == ['delete', 'fetch']
    assert transport.removed is not remove_fails
    assert module.main(ARGS) != 0
    assert transport.calls.count('send') == 1


def test_only_own_entry_can_resend_a_verified_deleted_animation(poster, capsys):
    module, ledger, transport = poster
    transport.animation = True
    assert module.main(NEW_ARGS) != 0
    manifest = module.MEDIA / 'manifest.json'
    entries = json.loads(manifest.read_bytes())
    later = 'later.mp4'
    manifest.write_text(json.dumps([*entries, {**entries[-1], 'file': later, 'title': 'شرح آخر'}]))
    (module.MEDIA / later).write_bytes(DATA)
    later_args = [later if arg == NAME else arg for arg in NEW_ARGS]
    assert module.main(later_args) != 0
    assert 'live tutorial new.mp4 lacks a confirmed ledger entry' in capsys.readouterr().err
    assert transport.calls.count('send') == 1
    transport.animation = False
    assert module.main([*ARGS, '--retry-entry']) == 0
    assert json.loads(ledger.read_bytes())[NAME]['status'] == 'sent'
    assert transport.calls.count('send') == 2


def test_wrong_bold_entity_keeps_acknowledged_send_pending(poster):
    module, ledger, transport = poster
    transport.bad_caption = True
    assert module.main(NEW_ARGS) != 0
    record = json.loads(ledger.read_bytes())[NAME]
    assert record['status'] == 'pending'
    assert record['message_id'] == 19
