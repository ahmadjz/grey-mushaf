"""Run the actual deployment script with local fake SSH and service commands."""
import json
import os
from pathlib import Path
import sqlite3
import subprocess
import sys

import pytest
from invite_support import ROOT

FAKE = r'''import json, os, pathlib, shutil, sqlite3, subprocess, sys
name = pathlib.Path(sys.argv[0]).name
root = pathlib.Path(os.environ['DEPLOY_HARNESS'])
state_path = root / 'state.json'
state = json.loads(state_path.read_text())
args = sys.argv[1:]
with (root / 'commands.log').open('a') as log:
    log.write(name + ' ' + ' '.join(args) + '\n')
def save(): state_path.write_text(json.dumps(state))
def mapped(text):
    return text.replace('/srv/mushaf.ahmadjz.tech', str(root / 'site')).replace('/opt/pocketbase-mushaf', str(root / 'pb'))
if name == 'ssh':
    if args[1].startswith('mktemp '):
        print('/srv/mushaf.ahmadjz.tech/open-signup.Proof1')
    else:
        source = mapped(sys.stdin.read())
        command = [sys.executable, '-'] if args[1] == 'python3' else ['bash', '-s', '--', mapped(args[-1])]
        raise SystemExit(subprocess.run(command, input=source, text=True).returncode)
elif name == 'scp':
    for file in args[:-1]: shutil.copy(file, root / 'site/open-signup.Proof1')
elif name == 'systemctl':
    if args[0] == 'is-active': raise SystemExit(0 if state['watcher'] else 1)
    state['watcher'] = args[0] == 'start'
    save()
elif name == 'docker':
    assert args[-1] == 'pocketbase-mushaf'
    if args[0] == 'inspect': print(str(state['running']).lower())
    elif args[0] == 'stop':
        state['running'] = False
        if state['failure'] == 'invite-race':
            with sqlite3.connect(root / 'pb/pb_data/data.db') as db:
                db.execute('INSERT INTO invites VALUES (1)')
        save()
    elif args[0] == 'start':
        if state['failure'] == 'startup': raise SystemExit(43)
        # Never activate a mixture of old and new files.
        for file in ['account.js', 'account.pb.js', 'web.pb.js']:
            assert (root / 'site/pb_hooks' / file).read_bytes() == (root / 'site/open-signup.Proof1' / file).read_bytes()
        assert (root / 'site/pb_migrations/1797000000_open_signup.js').exists()
        state['running'] = True
        state['activated_complete_files'] = True
        save()
        if state['failure'] != 'journal':
            with sqlite3.connect(root / 'pb/pb_data/data.db') as db:
                db.execute("INSERT INTO _migrations VALUES ('1797000000_open_signup.js')")
                db.execute("DELETE FROM _collections WHERE name='invites'")
                db.execute("UPDATE _collections SET authRule='' WHERE name='users'")
elif name == 'install':
    state['installs'] += 1
    save()
    if state['failure'] == 'install' and state['installs'] == 2: raise SystemExit(42)
    shutil.copyfile(args[-2], args[-1])
elif name == 'curl': print('{"code":200}')
else: raise AssertionError(name)
'''


@pytest.mark.parametrize('failure', ['none', 'invite-race', 'install', 'startup', 'journal'])
def test_coordinated_deploy_stays_stopped_on_failure(tmp_path, failure):
    site = tmp_path / 'site'
    for folder in ['pb_hooks', 'pb_migrations', 'open-signup.Proof1']:
        (site / folder).mkdir(parents=True)
    originals = {}
    for name in ['account.js', 'account.pb.js', 'web.pb.js']:
        originals[name] = ('old ' + name).encode()
        (site / 'pb_hooks' / name).write_bytes(originals[name])
    data = tmp_path / 'pb/pb_data'; data.mkdir(parents=True)
    with sqlite3.connect(data / 'data.db') as db:
        db.executescript("CREATE TABLE invites (id); CREATE TABLE _migrations (file); "
            "CREATE TABLE _collections (name, authRule, createRule, deleteRule); "
            "INSERT INTO _collections VALUES ('users', 'verified = true', NULL, NULL); "
            "INSERT INTO _collections VALUES ('invites', NULL, NULL, NULL);")
    (tmp_path / 'state.json').write_text(json.dumps({
        'failure': failure, 'running': True, 'watcher': True, 'installs': 0}))
    commands = tmp_path / 'bin'; commands.mkdir()
    for command in ['ssh', 'scp', 'systemctl', 'docker', 'install', 'curl']:
        wrapper = commands / command
        wrapper.write_text(f'#!{sys.executable}\n' + FAKE)
        wrapper.chmod(0o755)
    result = subprocess.run(['bash', str(ROOT / 'scripts/deploy_open_signup.sh'), '--after-gate'],
        env={**os.environ, 'PATH': str(commands) + os.pathsep + os.environ['PATH'],
             'DEPLOY_HARNESS': str(tmp_path)}, text=True, capture_output=True)
    state = json.loads((tmp_path / 'state.json').read_text())
    output = result.stdout + result.stderr
    if failure == 'none':
        assert result.returncode == 0, output
        assert state['running'] and state['watcher']
        assert state['activated_complete_files']
        assert 'Activation complete' in output
    else:
        assert result.returncode != 0, output
        assert not state['running'] and not state['watcher']
        assert 'STOPPED. Keep watcher off.' in output
        assert 'Check _migrations before recovery' in output
        assert 'After journal: forward fix only' in output
        assert 'NEVER restore old pb_data' in output
        assert 'Activation complete' not in output
    if failure == 'invite-race':
        assert 'REFUSED after stop: invites changed; live files unchanged' in output
        assert state['installs'] == 0
        for name, original in originals.items():
            assert (site / 'pb_hooks' / name).read_bytes() == original
    else:
        backup = site / 'open-signup.Proof1/backup'
        assert (backup / 'pb_data/data.db').exists()
        for name, original in originals.items():
            assert (backup / 'pb_hooks' / name).read_bytes() == original
    if failure in ['invite-race', 'install', 'startup']:
        assert not state.get('activated_complete_files', False)
