#!/usr/bin/env python3
"""Detach a durable local import supervisor; never publish from this launcher."""
import argparse
import fcntl
import json
import os
from pathlib import Path
import signal
import subprocess
import sys
import time

from run_import import PROJECT, load, save


def launch(directory, command):
    directory.mkdir(parents=True, exist_ok=True)
    with (directory / '.launch.lock').open('a') as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError as error:
            raise ValueError('Run already active (detached supervisor owns launch lock)') from error
        previous = directory / 'status.json'
        if previous.exists():
            # Preserve the last session's result when resuming.
            save(directory / f'status-{time.time_ns()}.json', load(previous))
        save(previous, {'state': 'starting', 'command': command, 'exit_code': None})
        ready_read, ready_write = os.pipe()
        try:
            with (directory / 'stdout.log').open('ab', buffering=0) as stream:
                process = subprocess.Popen([sys.executable, '-B', str(Path(__file__).resolve()),
                    '--supervise', str(directory), '--lock-fd', str(lock.fileno()),
                    '--ready-fd', str(ready_write), '--', *command],
                    cwd=directory, stdin=subprocess.DEVNULL, stdout=stream, stderr=subprocess.STDOUT,
                    start_new_session=True, pass_fds=(lock.fileno(), ready_write),
                    env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
        finally:
            os.close(ready_write)
        try:
            ready = os.read(ready_read, 1)
        finally:
            os.close(ready_read)
        if ready != b'1':
            code = process.wait()
            if load(previous)['state'] == 'starting':
                save(previous, {'state': 'failed', 'pid': process.pid, 'command': command,
                                'exit_code': code, 'ended_ns': time.time_ns()})
            raise ValueError(f'Supervisor exited before readiness (exit {code}); inspect {previous}')
        (directory / 'pid').write_text(str(process.pid) + '\n')
    return process.pid


def supervise(directory, command, lock_fd, ready_fd):
    interrupted = False
    child = None

    def stop(signum, frame):
        nonlocal interrupted
        interrupted = True
        if child is not None and child.poll() is None:
            os.killpg(child.pid, signal.SIGTERM)

    signal.signal(signal.SIGTERM, stop)
    signal.signal(signal.SIGINT, stop)
    status = {'state': 'running', 'pid': os.getpid(), 'command': command,
              'started_ns': time.time_ns(), 'exit_code': None}
    code = 1
    try:
        child = subprocess.Popen(command, cwd=directory, start_new_session=True,
                                 env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
        status['child_pid'] = child.pid
        save(directory / 'status.json', status)
        os.write(ready_fd, b'1')
        os.close(ready_fd)
        ready_fd = None
        if interrupted:
            os.killpg(child.pid, signal.SIGTERM)
        code = child.wait()
    except BaseException as error:
        status['error'] = str(error)
        if child is not None and child.poll() is None:
            os.killpg(child.pid, signal.SIGTERM)
            child.wait()
    finally:
        status.update(state='interrupted' if interrupted else 'completed' if code == 0 else 'failed',
                      exit_code=code, ended_ns=time.time_ns())
        save(directory / 'status.json', status)
        if ready_fd is not None:
            os.close(ready_fd)
        os.close(lock_fd)
    return 0 if code == 0 and not interrupted else 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('config', nargs='?', type=Path)
    parser.add_argument('--stop-after', choices=['scrape', 'pilot', 'batches', 'build'], default='build')
    parser.add_argument('--supervise', type=Path, help=argparse.SUPPRESS)
    parser.add_argument('--lock-fd', type=int, help=argparse.SUPPRESS)
    parser.add_argument('--ready-fd', type=int, help=argparse.SUPPRESS)
    argv = sys.argv[1:]
    split = argv.index('--') if '--' in argv else len(argv)
    command = argv[split + 1:]
    args = parser.parse_args(argv[:split])
    if args.supervise:
        return supervise(args.supervise, command[1:] if command[:1] == ['--'] else command, args.lock_fd, args.ready_fd)
    if args.config is None or command:
        parser.error('Supply one config path')
    config = args.config.resolve()
    cfg = load(config)
    # Use the same path validation/ignore boundary as the runner, before creating files.
    import re
    if any(not re.fullmatch(r'[a-z][a-z0-9-]{0,59}', cfg[k]) for k in ('slug', 'run')):
        parser.error('Invalid slug/run')
    directory = PROJECT / 'assets-src/books' / cfg['slug'] / 'import' / cfg['run']
    if directory.resolve() != directory or subprocess.run(
            ['git', '-C', str(PROJECT), 'check-ignore', '-q', str(directory / 'manifest.json')]).returncode:
        parser.error('Run directory must be gitignored and contain no symlinks')
    try:
        pid = launch(directory, [sys.executable, '-B', str(Path(__file__).with_name('run_import.py')),
                                 str(config), '--stop-after', args.stop_after])
    except ValueError as error:
        parser.exit(1, str(error) + '\n')
    print(f'Detached supervisor {pid}; status: {directory}/status.json; output: {directory}/stdout.log')
    return 0


if __name__ == '__main__':
    sys.exit(main())
