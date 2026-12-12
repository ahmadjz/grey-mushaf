import importlib.util
import json
from pathlib import Path
import struct
from types import SimpleNamespace

import pytest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / '.claude/skills/tutorial-video/scripts/run_tutorial.py'
ENTRY = {'file': 'new.mp4', 'title': 'شرح جديد', 'description': 'وصف'}
OLD = {**ENTRY, 'file': 'old.mp4'}
STREAM = {'codec_type': 'video', 'codec_name': 'h264', 'pix_fmt': 'yuv420p',
          'width': 860, 'height': 1864, 'r_frame_rate': '30/1', 'avg_frame_rate': '30/1',
          'duration': '3.2'}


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
    monkeypatch.setattr(runner, 'website', lambda *args: calls.append('website'))
    monkeypatch.setattr(runner, 'start_poster', lambda *args: calls.append('start') or 'ticket')
    monkeypatch.setattr(runner, 'collect_poster', lambda *args: calls.append('collect'))
    monkeypatch.setattr(runner, 'read_record', lambda *args: (ENTRY, 'a' * 64, 3.2))
    runner.publish(tmp_path, 'b' * 40)
    assert calls == ['website', 'start', 'collect']
    calls.clear()
    (tmp_path / 'poster-ticket').write_text('ticket')
    runner.publish(tmp_path, 'b' * 40)
    assert calls == ['website', 'collect']
    calls.clear()
    monkeypatch.setattr(runner, 'website', lambda *args: (_ for _ in ()).throw(ValueError('bad readback')))
    with pytest.raises(ValueError, match='bad readback'):
        runner.publish(tmp_path, 'b' * 40)
    assert not calls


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
