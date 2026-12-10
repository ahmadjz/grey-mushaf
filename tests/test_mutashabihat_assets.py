import importlib.util
import json
from pathlib import Path
import zipfile

import pytest

ROOT = Path(__file__).resolve().parents[1]


def checker():
    spec = importlib.util.spec_from_file_location('mutashabihat_assets', ROOT / 'scripts/mutashabihat_assets.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_release_assets_require_complete_cells_and_exact_cc0_release(tmp_path):
    module = checker()
    root = tmp_path / 'assets'
    (root / 'index').mkdir(parents=True)
    (root / 'mutashabihat').mkdir()
    (root / 'index/index.json').write_text(json.dumps({'surahs': [{'ayahPages': [1]}]}))
    for name in ['version.json', 'mutashabihat.json']:
        (root / 'mutashabihat' / name).write_bytes((ROOT / 'app/assets/mutashabihat' / name).read_bytes())
    with pytest.raises(ValueError, match='cells'):
        module.check(root)
    (root / 'index/cells.json').write_text('{"1:1":{"1":"بسم"}}')
    with pytest.raises(ValueError, match='cell'):
        module.check(root)


def test_built_apk_and_web_require_the_generated_text(tmp_path):
    module = checker()
    assets = ROOT / 'app/assets'
    module.check(assets)
    web = tmp_path / 'web'
    for name in ['index/index.json', 'index/cells.json', 'mutashabihat/version.json', 'mutashabihat/mutashabihat.json']:
        dest = web / 'assets/assets' / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes((assets / name).read_bytes())
    module.check(web / 'assets/assets', expected=assets)
    apk = tmp_path / 'app.apk'
    with zipfile.ZipFile(apk, 'w') as archive:
        for file in (web / 'assets/assets').rglob('*.json'):
            archive.write(file, 'assets/flutter_assets/assets/' + str(file.relative_to(web / 'assets/assets')))
    module.check_apk(apk, assets)
    (web / 'assets/assets/index/cells.json').unlink()
    with pytest.raises(ValueError, match='cells'):
        module.check(web / 'assets/assets', expected=assets)


def test_vps_inputs_require_exact_private_assets_and_safe_overlays(tmp_path):
    module = checker()
    assets = ROOT / 'app/assets'
    hashes = [__import__('hashlib').sha256((assets / name).read_bytes()).hexdigest()
              for name in module.FILES]
    with pytest.raises(ValueError, match='index/index.json'):
        module.check_inputs(tmp_path, hashes)
    for name in module.FILES[:2]:
        dest = tmp_path / 'app/assets' / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes((assets / name).read_bytes())
    module.check_inputs(tmp_path, hashes)
    (tmp_path / 'app/assets/index/cells.json').write_text('{}')
    with pytest.raises(ValueError, match='cells.json'):
        module.check_inputs(tmp_path, hashes)
    (tmp_path / 'app/assets/index/cells.json').write_bytes((assets / 'index/cells.json').read_bytes())
    overlay = tmp_path / 'app/assets/mutashabihat/version.json'
    overlay.parent.mkdir()
    overlay.write_text('{}')
    with pytest.raises(ValueError, match='version.json'):
        module.check_inputs(tmp_path, hashes)


def test_release_refuses_unprovisioned_remote_before_push_or_build(tmp_path):
    import os
    import subprocess
    bin_dir = tmp_path / 'bin'
    bin_dir.mkdir()
    trace = tmp_path / 'trace'
    for name, body in {
        'git': 'if [ "$1" = status ]; then exit 0; fi\necho git >> "$TRACE"\n',
        'gh': 'echo gh >> "$TRACE"\n',
        'ssh': 'while [ "$1" = -o ]; do shift 2; done\nshift\nif [ "$1" = build-release ]; then echo build >> "$TRACE"; exit 0; fi\n"$@"\n',
    }.items():
        command = bin_dir / name
        command.write_text('#!/bin/bash\n' + body)
        command.chmod(0o755)
    result = subprocess.run(['bash', 'scripts/release_vps.sh'], cwd=ROOT,
                            env={**os.environ, 'PATH': str(bin_dir) + ':' + os.environ['PATH'],
                                 'TRACE': str(trace), 'VPS_QURAN_INPUTS': str(tmp_path / 'inputs')},
                            capture_output=True, text=True)
    assert result.returncode != 0
    assert 'index/index.json' in result.stderr
    assert not trace.exists(), 'must stop before push/build'


@pytest.mark.parametrize('arguments,target', [([], 'quran'), (['--min', '1.2.3'], 'quran'), (['web'], 'quran-web')])
@pytest.mark.parametrize('override', [None, '/custom/inputs/grey-mushaf'])
def test_release_uses_builder_inputs_default_and_preserves_override(tmp_path, arguments, target, override):
    import os
    import subprocess
    bin_dir = tmp_path / 'bin'
    bin_dir.mkdir()
    trace = tmp_path / 'trace'
    stub = '''#!/usr/bin/env python3
import json
import os
from pathlib import Path
import sys
name = Path(sys.argv[0]).name
arguments = sys.argv[1:]
if name == 'git' and arguments[0] == 'status':
    sys.exit(0)
with open(os.environ['TRACE'], 'a') as output:
    output.write(json.dumps([name, *arguments]) + '\\n')
if name == 'git' and arguments[0] == 'branch':
    print('main')
elif name == 'git' and arguments[0] == 'rev-parse':
    print('reviewed-commit')
'''
    for name in ['git', 'gh', 'ssh']:
        command = bin_dir / name
        command.write_text(stub)
        command.chmod(0o755)
    env = {**os.environ, 'PATH': str(bin_dir) + ':' + os.environ['PATH'], 'TRACE': str(trace)}
    env.pop('VPS_QURAN_INPUTS', None)
    env.pop('SYNC_URL', None)
    if override is not None:
        env['VPS_QURAN_INPUTS'] = override
    result = subprocess.run(['bash', 'scripts/release_vps.sh', *arguments], cwd=ROOT,
                            env=env, capture_output=True, text=True)
    assert result.returncode == 0, result.stderr
    calls = [json.loads(line) for line in trace.read_text().splitlines()]
    assert calls[0][:6] == ['ssh', 'vps', 'python3', '-', 'check-inputs',
                            override or '/home/builder/inputs/grey-mushaf']
    assert calls[0][6] == '--sha256' and len(calls[0][7:]) == 4
    assert ['git', 'push', '-q', 'origin', 'main'] in calls[1:-1]
    forwarded = arguments[1:] if arguments[:1] == ['web'] else arguments
    assert calls[-1] == ['ssh', '-o', 'ServerAliveInterval=30', '-o', 'ServerAliveCountMax=6',
                         'vps', 'build-release', target, '--ref', 'reviewed-commit', *forwarded]
