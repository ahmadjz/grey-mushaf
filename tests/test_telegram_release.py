"""Local fault proofs; never authenticate with Telegram or contact the VPS."""
import asyncio
from concurrent.futures import ThreadPoolExecutor
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import subprocess
import sys
import textwrap
from threading import Barrier, Event
from types import SimpleNamespace

import pytest

ROOT = Path(__file__).resolve().parents[1]
VERSION = '1.2.3'


@pytest.fixture
def poster(tmp_path, monkeypatch):
    spec = importlib.util.spec_from_file_location('post_telegram', ROOT / 'scripts/post_telegram.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    monkeypatch.setattr(module, 'STATE', tmp_path / 'telegram')
    monkeypatch.setattr(module, 'CREDENTIALS', tmp_path / 'telegram.env')
    monkeypatch.setattr(module, 'OWNER', os.getuid())
    monkeypatch.setattr(module, 'TRUST_ROOT', tmp_path)
    module.CREDENTIALS.write_text('TELEGRAM_BOT_TOKEN=123:dummy-token\nTELEGRAM_API_ID=456\n'
                                  'TELEGRAM_API_HASH=0123456789abcdef0123456789abcdef\nTELEGRAM_CHANNEL=@thabit_mushaf\n')
    module.CREDENTIALS.chmod(0o600)
    return module


@pytest.fixture
def payload(tmp_path):
    apk = tmp_path / 'release.apk'
    apk.write_bytes(b'signed-apk-fixture')
    notes = tmp_path / 'changelog.json'
    notes.write_text(json.dumps([{'version': VERSION, 'date': '2026-12-12',
                                  'changes': ['إصلاح <الكلمات> *المعلّمة*']}]))
    return apk, notes


def prepare(poster, payload):
    return poster.prepare(VERSION, *payload)


def test_caption_preserves_arabic_and_fits_unicode_boundary(poster):
    entry = {'version': VERSION, 'date': '2026-12-12', 'changes': ['إصلاح <الكلمات> *المعلّمة*']}
    caption = poster.build_caption(entry)
    assert 'الإصدار 1.2.3' in caption and entry['changes'][0] in caption
    entry['changes'] = ['😀' * 480, 'سطر آخر' * 200]
    caption = poster.build_caption(entry)
    assert len(caption.encode('utf-16-le')) // 2 <= 1024
    assert caption.endswith('https://mushaf.ahmadjz.tech/app')
    assert 'بقية التغييرات' in caption


def test_preparation_is_durable_and_payload_is_immutable(poster, payload):
    record, folder = prepare(poster, payload)
    assert json.loads((folder / 'record.json').read_text()) == record
    assert (folder / 'release.apk').read_bytes() == payload[0].read_bytes()
    assert record['random_id'] and record['status'] == 'prepared'
    assert prepare(poster, payload)[0] == record
    payload[0].write_bytes(b'different')
    with pytest.raises(ValueError):
        prepare(poster, payload)


def test_changed_caption_is_refused(poster, payload):
    prepare(poster, payload)
    entries = json.loads(payload[1].read_text())
    entries[0]['changes'] = ['تغيير مختلف']
    payload[1].write_text(json.dumps(entries))
    with pytest.raises(ValueError):
        prepare(poster, payload)


def test_retry_rejects_edited_record_caption(poster, payload, monkeypatch):
    _, folder = prepare(poster, payload)
    record = json.loads((folder / 'record.json').read_text())
    record['caption'] += 'تغيير'
    poster.save_record(folder, record)
    async def forbidden(*args): raise AssertionError('edited caption reached transport')
    monkeypatch.setattr(poster, 'deliver', forbidden)
    with pytest.raises(ValueError):
        poster.attempt(VERSION)


def test_concurrent_retries_send_once(poster, payload, monkeypatch):
    prepare(poster, payload)
    calls = []
    contenders = Barrier(2)
    entered, contended, release = Event(), Event(), Event()
    original_flock = poster.fcntl.flock

    def synchronized_flock(fd, operation):
        contenders.wait(timeout=5)
        try:
            original_flock(fd, operation | poster.fcntl.LOCK_NB)
        except BlockingIOError:
            contended.set()
            original_flock(fd, operation)

    async def accepted(record, folder, credentials):
        calls.append(record['random_id'])
        entered.set()
        assert release.wait(timeout=5)
        return 42

    monkeypatch.setattr(poster.fcntl, 'flock', synchronized_flock)
    monkeypatch.setattr(poster, 'deliver', accepted)
    with ThreadPoolExecutor(max_workers=2) as pool:
        futures = [pool.submit(poster.attempt, VERSION) for _ in range(2)]
        try:
            assert entered.wait(timeout=5)
            assert contended.wait(timeout=5)
        finally:
            release.set()
        for future in futures:
            future.result(timeout=5)
    assert len(calls) == 1


@pytest.mark.parametrize('bad_identity', [dict(bot=False), dict(username='other'), dict(id=999)])
def test_existing_session_must_belong_to_expected_bot(poster, payload, monkeypatch, bad_identity):
    record, folder = prepare(poster, payload)
    me = dict(bot=True, username='thabit_mushaf_bot', id=123)
    me.update(bad_identity)

    class Client:
        def __init__(self, *args, **kwargs): pass
        async def connect(self): pass
        async def disconnect(self): pass
        async def is_user_authorized(self): return True
        async def get_me(self): return SimpleNamespace(**me)
        async def get_input_entity(self, _): raise AssertionError('must not resolve or send')

    monkeypatch.setitem(sys.modules, 'telethon', SimpleNamespace(TelegramClient=Client))
    with pytest.raises(ValueError):
        asyncio.run(poster.deliver(record, folder, poster.load_credentials()))


def test_reupload_uses_same_random_id_and_requires_mapping(poster, payload, monkeypatch):
    record, folder = prepare(poster, payload)
    requests, uploads = [], []

    class Mapping:
        def __init__(self, random_id, id): self.random_id, self.id = random_id, id

    types = SimpleNamespace(InputMediaUploadedDocument=lambda **kw: kw,
                            DocumentAttributeFilename=lambda name: name, UpdateMessageID=Mapping)
    functions = SimpleNamespace(messages=SimpleNamespace(SendMediaRequest=lambda **kw: kw))
    monkeypatch.setitem(sys.modules, 'telethon', SimpleNamespace(types=types, functions=functions))

    class Client:
        async def upload_file(self, path):
            uploads.append(path)
            return f'fresh-{len(uploads)}'
        async def __call__(self, request):
            requests.append(request)
            if len(requests) == 1: raise RuntimeError('expired upload handle')
            return SimpleNamespace(updates=[Mapping(record['random_id'], 42)])

    client = Client()
    with pytest.raises(RuntimeError):
        asyncio.run(poster.send_media(client, 'peer', record, folder / 'release.apk'))
    assert asyncio.run(poster.send_media(client, 'peer', record, folder / 'release.apk')) == 42
    assert [r['random_id'] for r in requests] == [record['random_id']] * 2
    assert requests[0]['media']['file'] != requests[1]['media']['file']
    assert requests[1]['entities'] == []

    class NoMapping(Client):
        async def __call__(self, request): return SimpleNamespace(updates=[])

    with pytest.raises(ValueError):
        asyncio.run(poster.send_media(NoMapping(), 'peer', record, folder / 'release.apk'))


@pytest.mark.parametrize('bad', ['TELEGRAM_API_ID=no', 'TELEGRAM_BOT_TOKEN=$(danger)',
                                'TELEGRAM_CHANNEL=@other', 'TELEGRAM_API_HASH='])
def test_malformed_credentials_are_refused(poster, bad):
    key = bad.split('=')[0]
    source = poster.CREDENTIALS.read_text().splitlines()
    poster.CREDENTIALS.write_text('\n'.join(bad if s.startswith(key + '=') else s for s in source))
    with pytest.raises(ValueError):
        poster.load_credentials()


def test_private_files_and_session_sidecars_reject_links_or_public_modes(poster, payload):
    prepare(poster, payload)
    poster.CREDENTIALS.chmod(0o644)
    with pytest.raises(ValueError):
        poster.load_credentials()
    for name in ['bot.session', 'bot.session-journal', 'bot.session-wal', 'bot.session-shm', 'post.lock']:
        target = poster.STATE / name
        target.unlink(missing_ok=True)
        target.symlink_to(payload[0])
        with pytest.raises(ValueError):
            poster.check_runtime_files()
        target.unlink()
    poster.STATE.chmod(0o777)
    with pytest.raises(ValueError):
        poster.check_runtime_files()


def test_ack_loss_then_retry_keeps_request_id_and_confirms_once(poster, payload, monkeypatch, tmp_path):
    record, folder = prepare(poster, payload)
    transport = load_fake_transport()
    monkeypatch.setitem(sys.modules, 'telethon', transport)
    state_path = tmp_path / 'accepted.json'
    monkeypatch.setenv('FAKE_TELEGRAM_STATE', str(state_path))
    monkeypatch.setenv('FAKE_FAILURE', 'ack')
    with pytest.raises(RuntimeError):
        poster.attempt(VERSION)
    state = json.loads(state_path.read_text())
    assert len(state['messages']) == 1  # Server accepted before the acknowledgement was lost.
    assert json.loads((folder / 'record.json').read_text())['status'] == 'sending'
    poster.attempt(VERSION)
    poster.attempt(VERSION)
    state = json.loads(state_path.read_text())
    assert state['attempts'] == [str(record['random_id'])] * 2
    assert len(state['messages']) == 1
    assert json.loads((folder / 'record.json').read_text())['message_id'] == 42


def test_crash_before_confirmation_preserves_sending_state(poster, payload, monkeypatch):
    _, folder = prepare(poster, payload)
    original = poster.save_record

    async def accepted(record, folder, credentials):
        record['status'] = 'sending'
        original(folder, record)
        return 42

    def crash(folder, record):
        if record['status'] == 'confirmed':
            raise OSError('disk failure')
        original(folder, record)

    monkeypatch.setattr(poster, 'deliver', accepted)
    monkeypatch.setattr(poster, 'save_record', crash)
    with pytest.raises(OSError):
        poster.attempt(VERSION)
    assert json.loads((folder / 'record.json').read_text())['status'] == 'sending'


def test_errors_never_print_dummy_secrets(poster, payload, monkeypatch, capsys):
    prepare(poster, payload)
    monkeypatch.setattr(poster, 'check_dependencies', lambda _: None)
    monkeypatch.setattr(poster, 'attempt', lambda _: (_ for _ in ()).throw(RuntimeError('123:dummy-token dummy-hash')))
    assert poster.main(['--worker', '--retry', VERSION]) == 1
    output = capsys.readouterr()
    assert 'dummy-token' not in output.out + output.err
    assert 'dummy-hash' not in output.out + output.err
    assert 'pending' in output.err


def test_dry_run_never_creates_state_or_reads_credentials(poster, payload):
    poster.CREDENTIALS.unlink()
    assert poster.main(['--version', VERSION, '--apk', str(payload[0]), '--changelog', str(payload[1]), '--dry-run']) == 0
    assert not poster.STATE.exists()


def test_missing_venv_keeps_prepared_release(poster, payload, monkeypatch):
    poster.private_dir(poster.STATE)
    (poster.STATE / 'post_telegram.py').write_text('# fixed deployed poster')
    (poster.STATE / 'requirements.txt').write_text('# dependency fixture')
    monkeypatch.setattr(poster, 'PYTHON', poster.STATE / 'missing-venv/bin/python')
    monkeypatch.setattr(poster, 'check_dependencies', lambda _: None)
    assert poster.main(['--version', VERSION, '--apk', str(payload[0]), '--changelog', str(payload[1])]) == 1
    assert json.loads((poster.STATE / 'releases' / VERSION / 'record.json').read_text())['status'] == 'prepared'
    assert payload[0].read_bytes() == b'signed-apk-fixture'


def test_worker_exec_is_isolated_and_drops_python_environment(poster, payload, monkeypatch):
    poster.private_dir(poster.STATE)
    (poster.STATE / 'post_telegram.py').write_text('# deployed poster')
    (poster.STATE / 'requirements.txt').write_text('# dependency fixture')
    monkeypatch.setattr(poster, 'check_dependencies', lambda _: None)
    monkeypatch.setenv('PYTHONPATH', '/hostile')
    monkeypatch.setenv('PYTHONINSPECT', '1')
    monkeypatch.setenv('PYTHON_FAKE_FUTURE_OPTION', 'hostile')
    monkeypatch.setenv('KEEP_WORKER_ENV', 'preserved')
    captured = {}

    def capture(path, argv, env=None):
        captured.update(argv=argv, env=dict(os.environ) if env is None else env)
        raise OSError('stop before exec')

    monkeypatch.setattr(poster.os, 'execv', capture)
    monkeypatch.setattr(poster.os, 'execve', capture)
    assert poster.main(['--version', VERSION, '--apk', str(payload[0]), '--changelog', str(payload[1])]) == 1
    assert captured['argv'][1] == '-I'
    assert not any(key.startswith('PYTHON') for key in captured['env'])
    assert captured['env']['KEEP_WORKER_ENV'] == 'preserved'


def test_preparation_failure_keeps_original_inputs(poster, payload, monkeypatch):
    def fail_copy(*args): raise OSError('disk failure')
    monkeypatch.setattr(poster.shutil, 'copyfileobj', fail_copy)
    assert poster.main(['--version', VERSION, '--apk', str(payload[0]), '--changelog', str(payload[1])]) == 1
    assert not (poster.STATE / 'releases' / VERSION / 'record.json').exists()
    assert payload[0].read_bytes() == b'signed-apk-fixture'
    assert json.loads(payload[1].read_text())[0]['version'] == VERSION


def load_fake_transport():
    spec = importlib.util.spec_from_file_location('telethon', ROOT / 'tests/fake_telegram_transport.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def publisher_harness(tmp_path, branch, failure, real=False):
    """Run actual publisher/SSH heredocs with local paths and offline external tools."""
    repo = tmp_path / 'repo'
    (repo / 'scripts').mkdir(parents=True)
    (repo / 'app').mkdir()
    (repo / 'app/pubspec.yaml').write_text('version: 1.2.3+4\n')
    (repo / 'CHANGELOG.md').write_text('## 1.2.3 — 2026-12-12\n- تحسينات\n')
    for name in ['changelog.py', 'post_telegram.py', 'telegram-requirements.txt']:
        path = ROOT / 'scripts' / name
        (repo / 'scripts' / name).write_bytes(path.read_bytes() if path.exists() else b'not implemented')
    private = tmp_path / 'private'
    private.mkdir(mode=0o700)
    if failure == 'staging-link':
        (private / 'publish-staging').symlink_to(tmp_path / 'attacker')
    (private / 'superuser.txt').write_text('email=test@example.local\npassword=fake-password\n')
    (private / 'telegram').mkdir(mode=0o700)
    for name in ['post_telegram.py', 'requirements.txt']:
        source = 'telegram-requirements.txt' if name == 'requirements.txt' else name
        (private / 'telegram' / name).write_bytes((repo / 'scripts' / source).read_bytes())
    if failure == 'mismatch':
        (private / 'telegram/post_telegram.py').write_text('unreviewed poster')
    if real:
        poster_path = repo / 'scripts/post_telegram.py'
        source = poster_path.read_text().replace('/opt/pocketbase-mushaf', str(private))
        source = source.replace("TRUST_ROOT = Path('/')", f'TRUST_ROOT = Path({str(tmp_path)!r})')
        source = source.replace('OWNER = 0', f'OWNER = {os.getuid()}')
        poster_path.write_text(source)
        (private / 'telegram/post_telegram.py').write_text(source)
        (private / 'telegram.env').write_text('TELEGRAM_BOT_TOKEN=123:dummy-token\nTELEGRAM_API_ID=456\n'
                                             'TELEGRAM_API_HASH=0123456789abcdef0123456789abcdef\n'
                                             'TELEGRAM_CHANNEL=@thabit_mushaf\n')
        (private / 'telegram.env').chmod(0o600)
        lock_hash = hashlib.sha256((private / 'telegram/requirements.txt').read_bytes()).hexdigest()
        (private / 'telegram/requirements.sha256').write_text(lock_hash)
        (private / 'telegram/requirements.sha256').chmod(0o600)
        transport = tmp_path / 'transport'
        transport.mkdir()
        (transport / 'telethon.py').write_bytes((ROOT / 'tests/fake_telegram_transport.py').read_bytes())
        venv = private / 'telegram-venv/bin'
        venv.mkdir(parents=True)
        launcher = venv / 'python'
        launcher.write_text(f'#!{sys.executable} -I\nimport runpy, sys\nsys.path.insert(0, {str(transport)!r})\n'
                            'sys.argv = sys.argv[2:] if sys.argv[1:2] == ["-I"] else sys.argv[1:]\n'
                            'runpy.run_path(sys.argv[0], run_name="__main__")\n')
        launcher.chmod(0o700)
    binary = tmp_path / 'bin'
    binary.mkdir()
    source = (ROOT / 'scripts/publish_apk.sh').read_text().replace('/opt/pocketbase-mushaf', str(private))
    # Production requires root; this harness verifies the identical modes/links as the current UID.
    source = source.replace('= 0 ]', '= "$(id -u)" ]')
    source = source.replace('for path in / /opt "$root"; do', 'for path in "$root"; do')
    (repo / 'scripts/publish_apk.sh').write_text(source)
    fake = textwrap.dedent('''\
        #!{python} -I
        import json, os, pathlib, subprocess, sys
        name = pathlib.Path(sys.argv[0]).name
        args = sys.argv[1:]
        log = pathlib.Path(os.environ['FAKE_LOG'])
        with log.open('a') as f: f.write(name + ' ' + ' '.join(args) + '\\n')
        failure = os.environ['FAKE_FAILURE']
        if name == 'aapt':
            print("package: name='tech.ahmadjz.greymushaf' versionCode='2004' versionName='1.2.3'")
        elif name == 'apksigner':
            print('SHA-256 digest: a30efd0a74e8b831206623c22a8bb4cf6725bca58c701d0f8fb53911cc897e4c')
        elif name == 'ssh':
            command = args[1:] if args[1] == 'bash' else ['bash', '-c', args[1]]
            raise SystemExit(subprocess.run(command, input=sys.stdin.read(), text=True).returncode)
        elif name == 'rsync':
            import shutil
            shutil.copyfile(args[-2], args[-1].removeprefix('vps:'))
        elif name == 'timeout':
            assert args[:3] == ['--signal=TERM', '--kill-after=5s', '15m']
            if failure == 'timeout':
                os.execv('/usr/bin/timeout', ['timeout', '--kill-after=1s', '0.1s', *args[3:]])
            raise SystemExit(subprocess.run(args[3:]).returncode)
        elif name == 'python3':
            script_args = args[1:] if args[:1] == ['-I'] else args
            if not os.environ.get('FAKE_REAL') and script_args and script_args[0].endswith('/telegram/post_telegram.py'):
                if failure == 'timeout':
                    import time
                    time.sleep(10)
                if failure in ('prepare', 'venv', 'send'): raise SystemExit(1)
                raise SystemExit(0)
            os.execv({python!r}, [{python!r}, *args])
        elif name == 'curl':
            if '-X' in args:
                pathlib.Path(args[args.index('-o') + 1]).write_text('{{}}')
                print('400' if failure == 'patch' else '200', end='')
            elif args[-1].endswith('auth-with-password'): print('{{"token":"fake-admin-token"}}')
            elif failure == 'get': raise SystemExit(22)
            else: print('{{"latest_apk_version":"1.2.3"}}')
        else: raise AssertionError(name)
        ''').format(python=sys.executable)
    for name in ['aapt', 'apksigner', 'ssh', 'rsync', 'timeout', 'python3', 'curl']:
        path = binary / name
        path.write_text(fake)
        path.chmod(0o755)
    sdk = tmp_path / 'sdk/build-tools'
    sdk.mkdir(parents=True)
    (sdk / '37.0.0').symlink_to(binary)
    apk = tmp_path / 'release.apk'
    apk.write_bytes(b'apk')
    log = tmp_path / 'calls.log'
    env = {**os.environ, 'PATH': str(binary) + ':' + os.environ['PATH'], 'ANDROID_HOME': str(sdk.parent),
           'FAKE_LOG': str(log), 'FAKE_FAILURE': failure, 'FAKE_REAL': '1' if real else '',
           'FAKE_TELEGRAM_STATE': str(tmp_path / 'accepted.json')}
    env.pop('PUBLISH_ON_SERVER', None)
    if branch == 'server': env['PUBLISH_ON_SERVER'] = '1'
    command = ['bash', str(repo / 'scripts/publish_apk.sh'), str(apk),
               *(['--dry-run'] if failure == 'dry' else [])]
    result = subprocess.run(command, env=env, text=True, capture_output=True)
    return SimpleNamespace(result=result, command=command, env=env, private=private, log=log,
                           apk=apk, repo=repo, state=tmp_path / 'accepted.json')


@pytest.mark.parametrize('branch', ['server', 'laptop'])
@pytest.mark.parametrize('failure', ['none', 'patch', 'prepare', 'venv', 'send', 'get', 'dry',
                                     'timeout', 'staging-link', 'mismatch'])
def test_real_publisher_keeps_website_success_and_recovery_input(tmp_path, branch, failure):
    harness = publisher_harness(tmp_path, branch, failure)
    result, private, log = harness.result, harness.private, harness.log
    assert result.returncode == (1 if failure in ('patch', 'staging-link') else 0), result.stdout + result.stderr
    calls = log.read_text()
    posted = '/telegram/post_telegram.py --version' in calls
    assert posted == (failure not in ('patch', 'dry', 'staging-link', 'mismatch'))
    if failure in ('prepare', 'venv', 'send', 'timeout', 'mismatch'):
        assert 'telegram mirror pending' in result.stdout
        recoveries = list((private / 'publish-staging').glob('release.*/mushaf-1.2.3.apk'))
        assert len(recoveries) == 1 and recoveries[0].read_bytes() == b'apk'
        assert 'recovery' in result.stdout
    if failure == 'get': assert 'website published' in result.stdout
    assert '/tmp/mushaf-publish' not in calls


@pytest.mark.parametrize('failure', ['none', 'send'])
@pytest.mark.parametrize('branch', ['server', 'laptop'])
def test_publisher_runs_real_preparation_worker_and_retained_retry(tmp_path, failure, branch):
    h = publisher_harness(tmp_path, branch, failure, real=True)
    assert h.result.returncode == 0, h.result.stdout + h.result.stderr
    folder = h.private / 'telegram/releases' / VERSION
    record = json.loads((folder / 'record.json').read_text())
    state = json.loads(h.state.read_text())
    assert not list(h.private.glob('publish-staging/release.*/auth-header'))
    assert (folder / 'release.apk').read_bytes() == b'apk'
    if failure == 'send':
        assert 'telegram mirror pending' in h.result.stdout
        assert record['status'] == 'sending' and not state['messages']
        recovery, = h.private.glob('publish-staging/release.*')
        assert (recovery / 'mushaf-1.2.3.apk').read_bytes() == b'apk'
        assert json.loads((recovery / 'changelog.json').read_text())[0]['changes'] == ['تحسينات']
        calls = h.log.read_text()
        h.apk.unlink()  # Retry can only use the durably prepared inputs.
        retry = subprocess.run([sys.executable, str(h.private / 'telegram/post_telegram.py'), '--retry', VERSION],
                               env={**h.env, 'FAKE_FAILURE': 'none'}, capture_output=True, text=True)
        assert retry.returncode == 0, retry.stdout + retry.stderr
        assert h.log.read_text() == calls  # No publisher/PATCH/build tools invoked.
        record = json.loads((folder / 'record.json').read_text())
        state = json.loads(h.state.read_text())
        assert state['attempts'] == [str(record['random_id'])] * 2
    else:
        assert not list(h.private.glob('publish-staging/release.*'))
    assert record['status'] == 'confirmed' and record['message_id'] == 42
    assert len(state['messages']) == 1
    message = state['messages'][str(record['random_id'])]
    assert message['sha256'] == record['sha256'] and message['caption'] == record['caption']


@pytest.mark.parametrize('changed', ['apk', 'caption', 'unchanged'])
@pytest.mark.parametrize('initial_failure', ['none', 'send'])
def test_publisher_checks_existing_payload_before_patch(tmp_path, changed, initial_failure):
    h = publisher_harness(tmp_path, 'server', initial_failure, real=True)
    assert h.result.returncode == 0, h.result.stdout + h.result.stderr
    record_path = h.private / 'telegram/releases' / VERSION / 'record.json'
    original_record = record_path.read_bytes()
    if changed == 'apk':
        h.apk.write_bytes(b'different signed APK')
    elif changed == 'caption':
        (h.repo / 'CHANGELOG.md').write_text('## 1.2.3 — 2026-12-12\n- ملاحظات مختلفة\n')
    h.log.write_text('')
    result = subprocess.run(h.command, env=h.env, text=True, capture_output=True)
    if changed == 'unchanged':
        assert result.returncode == 0, result.stdout + result.stderr
        assert ' -X PATCH ' in h.log.read_text()
    else:
        assert result.returncode != 0, result.stdout + result.stderr
        assert ' -X PATCH ' not in h.log.read_text()
        assert 'auth-with-password' not in h.log.read_text()
    assert record_path.read_bytes() == original_record
    assert len(json.loads(h.state.read_text())['messages']) == (0 if initial_failure == 'send' else 1)
    assert not list(h.private.glob('publish-staging/release.*/auth-header'))


@pytest.mark.parametrize('mode', ['dry-run', 'check'])
def test_hostile_pythonpath_does_not_execute_during_publication(tmp_path, mode):
    h = publisher_harness(tmp_path, 'server', 'send', real=True)
    assert h.result.returncode == 0, h.result.stdout + h.result.stderr
    hostile = tmp_path / 'hostile'
    hostile.mkdir()
    marker = tmp_path / 'sitecustomize-executed'
    (hostile / 'sitecustomize.py').write_text(f'from pathlib import Path\nPath({str(marker)!r}).touch()\n')
    h.log.write_text('')
    result = subprocess.run([*h.command, *(['--dry-run'] if mode == 'dry-run' else [])],
                            env={**h.env, 'PYTHONPATH': str(hostile)}, text=True, capture_output=True)
    assert result.returncode == 0, result.stdout + result.stderr
    assert not marker.exists()
    assert 'python3 -I ' in h.log.read_text()
    if mode == 'check':
        assert '--check-publication' in h.log.read_text()
        poster_calls = [line for line in h.log.read_text().splitlines()
                        if line.startswith('python3 ') and '/telegram/post_telegram.py' in line]
        assert len(poster_calls) == 2 and all(line.startswith('python3 -I ') for line in poster_calls)
        assert 'python3 -I ' in result.stdout.split('retry: ')[1]
