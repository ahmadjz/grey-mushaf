import importlib.util
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import time

import pytest

ROOT = Path(__file__).resolve().parents[1]
LAUNCHER = ROOT / '.claude/skills/import-shamela-book/scripts/launch_import.py'


def wait_status(directory, state):
    until = time.monotonic() + 8
    while time.monotonic() < until:
        path = directory / 'status.json'
        if path.exists():
            value = json.loads(path.read_text())
            if value['state'] == state: return value
        time.sleep(.03)
    pytest.fail(f'Did not reach {state}: {path.read_text() if path.exists() else "no status"}')


def test_detached_survives_parent_session_and_refuses_duplicate(tmp_path, monkeypatch):
    monkeypatch.syspath_prepend(str(LAUNCHER.parent))
    assert LAUNCHER.is_file()
    spec = importlib.util.spec_from_file_location('launcher', LAUNCHER)
    launcher = importlib.util.module_from_spec(spec); spec.loader.exec_module(launcher)
    directory = tmp_path / 'run'; directory.mkdir()
    child = tmp_path / 'child.py'
    child.write_text('import time\nfrom pathlib import Path\nprint("started", flush=True)\nwhile not Path("finish").exists(): time.sleep(.05)\nprint("done", flush=True)\n')
    parent = subprocess.Popen([sys.executable, '-c',
        'import sys,time; sys.path.insert(0,sys.argv[1]); import launch_import; '
        'from pathlib import Path; launch_import.launch(Path(sys.argv[2]), [sys.executable,sys.argv[3]]); time.sleep(30)',
        str(LAUNCHER.parent), str(directory), str(child)], start_new_session=True)
    status = None
    try:
        status = wait_status(directory, 'running')
        with pytest.raises(ValueError, match='active'):
            launcher.launch(directory, [sys.executable, str(child)])
        os.killpg(parent.pid, signal.SIGTERM); parent.wait(timeout=3)
        os.kill(status['pid'], 0)
        (directory / 'finish').touch()
        final = wait_status(directory, 'completed')
        assert final['exit_code'] == 0
        assert (directory / 'pid').read_text().strip() == str(status['pid'])
        assert 'done' in (directory / 'stdout.log').read_text()
    finally:
        if parent.poll() is None: os.killpg(parent.pid, signal.SIGTERM); parent.wait(timeout=3)
        if status:
            try: os.kill(status['pid'], signal.SIGTERM)
            except ProcessLookupError: pass


@pytest.mark.parametrize('interrupt', [False, True])
def test_child_nonzero_and_interrupted_status(tmp_path, interrupt, monkeypatch):
    monkeypatch.syspath_prepend(str(LAUNCHER.parent))
    assert LAUNCHER.is_file()
    spec = importlib.util.spec_from_file_location('launcher', LAUNCHER)
    launcher = importlib.util.module_from_spec(spec); spec.loader.exec_module(launcher)
    code = 'import time; time.sleep(30)' if interrupt else 'raise SystemExit(7)'
    pid = launcher.launch(tmp_path, [sys.executable, '-c', code])
    if interrupt:
        wait_status(tmp_path, 'running')
        os.kill(pid, signal.SIGTERM)
    status = wait_status(tmp_path, 'interrupted' if interrupt else 'failed')
    assert status['exit_code'] != 0
    if not interrupt: assert status['exit_code'] == 7


def test_startup_signal_before_handlers_is_recorded(tmp_path, monkeypatch):
    monkeypatch.syspath_prepend(str(LAUNCHER.parent))
    spec = importlib.util.spec_from_file_location('launcher', LAUNCHER)
    launcher = importlib.util.module_from_spec(spec); spec.loader.exec_module(launcher)
    popen = subprocess.Popen

    def die_before_supervise(command, **kwargs):
        # Deterministic fault injection: die before importing the supervisor at all.
        return popen([sys.executable, '-c',
                      'import os,signal; os.kill(os.getpid(),signal.SIGTERM)'], **kwargs)

    monkeypatch.setattr(launcher.subprocess, 'Popen', die_before_supervise)
    with pytest.raises(ValueError, match='before readiness'):
        launcher.launch(tmp_path, [sys.executable, '-c', 'pass'])
    status = json.loads((tmp_path / 'status.json').read_text())
    assert status['state'] == 'failed'
    assert status['exit_code'] == -signal.SIGTERM


def test_returned_pid_has_handlers_and_immediate_term_is_durable(tmp_path, monkeypatch):
    monkeypatch.syspath_prepend(str(LAUNCHER.parent))
    spec = importlib.util.spec_from_file_location('launcher', LAUNCHER)
    launcher = importlib.util.module_from_spec(spec); spec.loader.exec_module(launcher)
    pid = launcher.launch(tmp_path, [sys.executable, '-c', 'import time; time.sleep(30)'])
    try:
        assert json.loads((tmp_path / 'status.json').read_text())['state'] == 'running'
        os.kill(pid, signal.SIGTERM)
        assert wait_status(tmp_path, 'interrupted')['exit_code'] is not None
    finally:
        try: os.kill(pid, signal.SIGTERM)
        except ProcessLookupError: pass
