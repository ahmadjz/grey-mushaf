import hashlib
import importlib.util
import io
import json
import os
from pathlib import Path
import shutil
import struct
import subprocess
import sys
from types import SimpleNamespace

import pytest

from test_tutorials import PB_BIN, tutorials

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / '.claude/skills/tutorial-video/scripts/run_tutorial.py'
ENTRY = {'file': 'new.mp4', 'title': 'شرح جديد', 'description': 'وصف'}
OLD = {**ENTRY, 'file': 'old.mp4'}
STREAM = {'codec_type': 'video', 'codec_name': 'h264', 'pix_fmt': 'yuv420p',
          'width': 860, 'height': 1864, 'r_frame_rate': '30/1', 'avg_frame_rate': '30/1',
          'duration': '3.2'}
RELEASE = {'app_name': 'greymushaf', 'version': '1.0.13', 'build_number': '15'}


@pytest.fixture
def runner():
    spec = importlib.util.spec_from_file_location('tutorial_runner', SCRIPT)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_record_only_has_no_publish_path(runner, tmp_path, monkeypatch):
    monkeypatch.setattr(runner, 'PROOFS', tmp_path)
    calls = []
    monkeypatch.setattr(runner, 'record', lambda config, output: calls.append((config, output)))
    monkeypatch.setattr(runner, 'publish', lambda *args: pytest.fail('must not publish'))
    monkeypatch.setattr(runner, 'ssh', lambda *args: pytest.fail('must not use SSH'))
    assert runner.main(['record', 'run.json', str(tmp_path / 'recording')]) == 0
    assert len(calls) == 1


def test_candidate_preserves_all_existing_entries_and_resume_is_idempotent(runner):
    raw = json.dumps([OLD], ensure_ascii=False).encode()
    assert runner.candidate(raw, ENTRY) == [OLD, ENTRY]
    assert runner.candidate(json.dumps([OLD, ENTRY]).encode(), ENTRY) is None
    with pytest.raises(ValueError, match='already listed'):
        runner.candidate(json.dumps([OLD, {**ENTRY, 'title': 'عنوان مختلف'}]).encode(), ENTRY)


def test_website_is_verified_before_staging_telegram_on_fresh_run_and_resume(runner, tmp_path, monkeypatch):
    calls = []
    entries = [OLD]
    monkeypatch.setattr(runner, 'ssh', lambda *args, **kwargs: SimpleNamespace(stdout=json.dumps(entries).encode()))
    monkeypatch.setattr(runner, 'preflight_poster', lambda *args: calls.append('preflight'))
    monkeypatch.setattr(runner, 'website', lambda *args: calls.append('website'))
    monkeypatch.setattr(runner, 'start_poster', lambda *args, **kwargs: calls.append('start') or 'ticket')
    monkeypatch.setattr(runner, 'collect_poster', lambda *args: calls.append('collect'))
    monkeypatch.setattr(runner, 'read_record', lambda *args: (ENTRY, 'a' * 64, 3.2, RELEASE))
    serve_release(runner, monkeypatch)
    runner.publish(tmp_path, 'b' * 40)
    assert calls == ['preflight', 'website', 'start', 'collect']
    calls.clear()
    entries.append(ENTRY)
    (tmp_path / 'poster-ticket').write_text('ticket')
    runner.publish(tmp_path, 'b' * 40)
    assert calls == ['website', 'collect']
    calls.clear()
    monkeypatch.setattr(runner, 'website', lambda *args: (_ for _ in ()).throw(ValueError('bad readback')))
    with pytest.raises(ValueError, match='bad readback'):
        runner.publish(tmp_path, 'b' * 40)
    assert not calls


def serve_release(runner, monkeypatch, **changes):
    def open_version(request, **kwargs):
        url = request.full_url
        assert url == runner.SITE + '/version.json'
        response = io.BytesIO(json.dumps({**RELEASE, **changes}).encode())
        response.status = 200
        response.geturl = lambda: url
        return response

    monkeypatch.setattr(runner, 'urlopen', open_version)


def test_publish_refuses_stale_release_before_website(runner, tmp_path, monkeypatch):
    monkeypatch.setattr(runner, 'read_record', lambda *args: (ENTRY, 'a' * 64, 3.2, RELEASE))
    monkeypatch.setattr(runner, 'ssh', lambda *args, **kwargs: SimpleNamespace(stdout=b'[]'))
    monkeypatch.setattr(runner, 'preflight_poster', lambda *args: pytest.fail('must not preflight a stale release'))
    monkeypatch.setattr(runner, 'website', lambda *args: pytest.fail('must not change the website'))
    serve_release(runner, monkeypatch, build_number='16')
    with pytest.raises(ValueError, match='released app changed'):
        runner.publish(tmp_path, 'b' * 40)


def test_padded_title_rejected_when_reading_record(runner, tmp_path):
    runner.write_json(tmp_path / 'record.json', {
        'entry': {**ENTRY, 'title': ' ' + ENTRY['title']},
        'capture': {'source': runner.SITE + '/', 'signedOut': True, 'release': RELEASE},
    })
    with pytest.raises(ValueError, match='title has leading or trailing whitespace'):
        runner.read_record(tmp_path)


def test_orphaned_worker_fails_without_waiting_or_discarding_ticket(runner, tmp_path, monkeypatch):
    ticket = 'a' * 24
    stage = tmp_path / 'vps' / ticket
    stage.mkdir(parents=True)
    (stage / 'pid').write_text(f'{os.getpid()} PID reused since worker start\n')
    (tmp_path / 'poster-ticket').write_text(ticket)
    monkeypatch.setattr(runner, 'VPS_RUNS', str(stage.parent))

    def local_status(sudo, flag, shell, evaluate, command, name, path, *, check):
        assert (sudo, flag, shell, evaluate, name) == ('sudo', '-n', 'bash', '-c', 'poster-status')
        return subprocess.run(['bash', '-c', command, name, path], check=check, capture_output=True)

    monkeypatch.setattr(runner, 'ssh', local_status)
    monkeypatch.setattr(runner.time, 'sleep', lambda delay: pytest.fail('orphan should be detected immediately'))
    with pytest.raises(ValueError, match='orphaned.*ledger'):
        runner.collect_poster(tmp_path, ticket)
    assert (tmp_path / 'poster-ticket').read_text() == ticket
    assert stage.is_dir()


def atom(name):
    return struct.pack('>I4s', 8, name)


@pytest.mark.parametrize('bad', ['audio', 'size', 'pixel', 'fps', 'faststart'])
def test_media_probe_rejects_wrong_profile(runner, monkeypatch, tmp_path, bad):
    stream = STREAM.copy()
    streams = [stream]
    movie = tmp_path / 'sample.mp4'
    movie.write_bytes(atom(b'ftyp') + atom(b'moov') + atom(b'mdat'))
    if bad == 'audio':
        streams.append({'codec_type': 'audio'})
    elif bad == 'size':
        stream['width'] = 430
    elif bad == 'pixel':
        stream['pix_fmt'] = 'yuv444p'
    elif bad == 'fps':
        stream['avg_frame_rate'] = '25/1'
    else:
        movie.write_bytes(atom(b'ftyp') + atom(b'mdat') + atom(b'moov'))
    monkeypatch.setattr(runner.subprocess, 'run', lambda *args, **kwargs:
                        SimpleNamespace(stdout=json.dumps({'streams': streams})))
    with pytest.raises(ValueError, match='profile|faststart'):
        runner.probe(movie)
    streams[:] = [STREAM.copy()]
    movie.write_bytes(atom(b'ftyp') + atom(b'moov') + atom(b'mdat'))
    assert runner.probe(movie)['duration'] == '3.2'


@pytest.mark.skipif(not PB_BIN, reason='set PB_BIN to PocketBase 0.40.4')
@pytest.mark.parametrize('fault', ['readback', 'staging', 'duplicate', 'missing-history'])
def test_real_publish_checks_ledger_and_recovers_its_append(runner, tutorials, tmp_path, monkeypatch, capfd, fault):
    base, media = tutorials
    version = media.parent / 'public/version.json'
    runner.write_json(version, RELEASE)
    state = tmp_path / 'telegram'
    state.mkdir(mode=0o700)
    repo = tmp_path / 'repo'
    scripts = repo / 'scripts'
    scripts.mkdir(parents=True)
    tools = tmp_path / 'tools'
    tools.mkdir()
    ssh_bin = tmp_path / 'bin'
    ssh_bin.mkdir()
    env_file = tmp_path / 'telegram.env'
    env_file.write_text('TELEGRAM_BOT_TOKEN=123:fixture\nTELEGRAM_API_ID=456\n'
                        'TELEGRAM_API_HASH=0123456789abcdef0123456789abcdef\n'
                        'TELEGRAM_CHANNEL=@thabit_mushaf\n')
    env_file.chmod(0o600)
    lock = state / 'requirements.txt'
    shutil.copyfile(ROOT / 'scripts/telegram-requirements.txt', lock)
    lock_hash = state / 'requirements.sha256'
    lock_hash.write_text(runner.digest(lock))
    lock_hash.chmod(0o600)
    shutil.copyfile(lock, scripts / 'telegram-requirements.txt')
    live = media / 'manifest.json'
    historical = json.loads(live.read_bytes())
    old_row = {'sha256': 'e' * 64, 'status': 'sent', 'channel_id': 456,
               'bot_id': 123, 'nosound_video': True, 'message_id': 12}
    old_ledger = {historical[0]['file']: old_row}
    ledger = state / 'tutorials.json'
    runner.write_json(ledger, old_ledger)
    ledger.chmod(0o600)

    # Redirect only the deployment paths and owner, using real local shell and server processes.
    for name in ('publish_tutorials.sh', 'post_telegram.py', 'post_tutorial_telegram.py'):
        source = (ROOT / 'scripts' / name).read_text()
        (scripts / name).write_text(source.replace('/srv/mushaf.ahmadjz.tech/web/tutorials', str(media))
                                    .replace('/opt/pocketbase-mushaf', str(tmp_path))
                                    .replace("TRUST_ROOT = Path('/')", f'TRUST_ROOT = Path({str(tmp_path)!r})')
                                    .replace('OWNER = 0', f'OWNER = {os.getuid()}'))
    stage = (SCRIPT.parent / 'stage_poster.sh').read_text()
    (tools / 'stage_poster.sh').write_text(stage.replace('/opt/pocketbase-mushaf', str(tmp_path))
                                           .replace("'0 700'", f"'{os.getuid()} 700'")
                                           .replace('== 0 ]]', f'== {os.getuid()} ]]'))
    (ssh_bin / 'ssh').write_text('''#!/bin/bash
set -eu
if [[ $1 == -o && $5 == vps ]]; then exec bash -c "$6"; fi
[[ $1 == vps && ( $2 == bash || $2 == rsync ) ]] || exit 99
shift
exec "$@"
''')
    (ssh_bin / 'sudo').write_text('''#!/bin/bash
set -eu
[[ $1 == -n && ( $2 == bash || $2 == rm ) ]] || exit 99
shift
exec "$@"
''')
    for path in ssh_bin.iterdir():
        path.chmod(0o700)
    monkeypatch.setenv('PATH', str(ssh_bin) + ':' + os.environ['PATH'])
    monkeypatch.setattr(runner, 'SITE', base)
    monkeypatch.setattr(runner, 'MANIFEST', str(live))
    monkeypatch.setattr(runner, 'VPS_RUNS', str(state / 'tutorial-video-runs'))
    monkeypatch.setattr(runner, 'REPO', repo)
    monkeypatch.setattr(runner, 'TOOLS', tools)
    monkeypatch.setattr(runner, 'git', lambda _, path: (repo / path.split(':', 1)[1]).read_bytes())

    launcher = tmp_path / 'telegram-venv/bin/python'
    launcher.parent.mkdir(parents=True)
    sends = tmp_path / 'sends'
    launcher.write_text(f'''#!{sys.executable} -I
import json, runpy, sys
from pathlib import Path
from types import SimpleNamespace

class Client:
    def __init__(self, *args, **kwargs): pass
    async def connect(self): pass
    async def disconnect(self): pass
    async def is_user_authorized(self): return True
    async def get_me(self): return SimpleNamespace(bot=True, username='thabit_mushaf_bot', id=123)
    async def get_input_entity(self, channel): return SimpleNamespace(channel_id=456)
    async def send_file(self, peer, path, **kwargs):
        assert json.loads(Path({str(ledger)!r}).read_text())[Path(path).name]['status'] == 'pending'
        with Path({str(sends)!r}).open('a') as log:
            log.write(Path(path).name + '\\n')
        raise TimeoutError('simulated lost acknowledgement')

transport = SimpleNamespace(TelegramClient=Client,
                            types=SimpleNamespace(DocumentAttributeVideo=SimpleNamespace,
                                                  DocumentAttributeFilename=SimpleNamespace))
sys.modules['telethon'] = transport
assert sys.argv[1:4] == ['-I', '-B', '-u']
sys.argv = sys.argv[4:]
runpy.run_path(sys.argv[0], run_name='__main__')
''')
    launcher.chmod(0o700)
    output = tmp_path / 'run'
    output.mkdir()
    recording = output / ENTRY['file']
    subprocess.run(['ffmpeg', '-v', 'error', '-f', 'lavfi', '-i', 'color=size=860x1864:rate=30',
                    '-frames:v', '3', '-an', '-c:v', 'libx264', '-pix_fmt', 'yuv420p',
                    '-movflags', '+faststart', str(recording)], check=True)
    runner.write_json(output / 'record.json', {
        'entry': ENTRY, 'sha256': runner.digest(recording),
        'capture': {'source': base + '/', 'signedOut': True, 'release': RELEASE},
    })
    try:
        if fault in ('duplicate', 'missing-history'):
            if fault == 'duplicate':
                caption = (f"<b>{ENTRY['title']}</b>\n\n{ENTRY['description']}\n\n"
                           "كل الشروحات: https://mushaf.ahmadjz.tech/tutorials")
                fingerprint = hashlib.sha256(recording.read_bytes() + caption.encode()).hexdigest()
                runner.write_json(ledger, {**old_ledger, 'other-name.mp4': {**old_row, 'sha256': fingerprint}})
                expected = 'fingerprint already belongs to other-name.mp4'
            else:
                runner.write_json(live, [*historical, {**OLD, 'file': 'missing.mp4'}])
                expected = 'live tutorial missing.mp4 lacks a confirmed ledger entry'
            before = live.read_bytes(), ledger.read_bytes()
            with pytest.raises(ValueError, match='preflight'):
                runner.publish(output, 'b' * 40)
            assert expected in capfd.readouterr().err
            assert (live.read_bytes(), ledger.read_bytes()) == before
            assert not (media / ENTRY['file']).exists()
            assert not sends.exists()
            assert not list(Path(runner.VPS_RUNS).iterdir())
            return

        with monkeypatch.context() as interrupted:
            def stop(*args, **kwargs):
                raise ValueError(f'{fault} interrupted')

            target = 'download' if fault == 'readback' else 'start_poster'
            interrupted.setattr(runner, target, stop)
            with pytest.raises(ValueError, match=f'{fault} interrupted'):
                runner.publish(output, 'b' * 40)
        assert json.loads(live.read_bytes()) == [*historical, ENTRY]
        assert not (output / 'poster-ticket').exists()
        assert not sends.exists()

        # A release change after the website append does not strand its Telegram delivery.
        runner.write_json(version, {**RELEASE, 'build_number': '16'})
        with pytest.raises(ValueError, match='Telegram worker exited 1'):
            runner.publish(output, 'b' * 40)
        assert json.loads(live.read_bytes()) == [*historical, ENTRY]
        assert json.loads(ledger.read_bytes())[ENTRY['file']]['status'] == 'pending'
        assert sends.read_text().splitlines() == [ENTRY['file']]
        # A partial restore of the old ledger must not authorize another send.
        runner.write_json(ledger, old_ledger)
        with pytest.raises(ValueError, match='Telegram worker exited 1'):
            runner.publish(output, 'b' * 40)
        assert sends.read_text().splitlines() == [ENTRY['file']]
        assert 'lacks a confirmed ledger entry' in (output / 'poster-result.log').read_text()
        assert json.loads(ledger.read_bytes()) == old_ledger
        assert not list(Path(runner.VPS_RUNS).iterdir())
    finally:
        runner.write_json(live, historical)
        (media / ENTRY['file']).unlink(missing_ok=True)
        version.unlink()
