"""Import CC0 releases and verify required assets before/after APK and web builds."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
FILES = ('index/index.json', 'index/cells.json', 'mutashabihat/version.json', 'mutashabihat/mutashabihat.json')


def release(directory):
    meta = json.loads((directory / 'version.json').read_text())
    raw = (directory / 'mutashabihat.json').read_bytes()
    data = json.loads(raw)
    version = meta['version']
    if (meta['schema'] != 1 or type(version) is not int or version < 1
            or meta['url'] != f'releases/{version}/mutashabihat.json'
            or meta['bytes'] != len(raw) or meta['sha256'] != hashlib.sha256(raw).hexdigest()
            or data['version'] != version or data['schema'] != 1
            or data['word_system'] != 'qul-v4-hafs'):
        raise ValueError('Invalid release manifest or bytes')
    return data


def check(assets, expected=None):
    for name in FILES:
        if not (assets / name).is_file():
            raise ValueError(f'Missing required asset {name}; run scripts/bundle_index.py and provision ignored assets')
        if expected is not None and (assets / name).read_bytes() != (expected / name).read_bytes():
            raise ValueError(f'Built asset differs: {name}')
    data = release(assets / 'mutashabihat')
    cells = json.loads((assets / 'index/cells.json').read_text())
    index = json.loads((assets / 'index/index.json').read_text())
    for s, surah in enumerate(index['surahs'], 1):
        for a in range(1, len(surah['ayahPages']) + 1):
            if not cells.get(f'{s}:{a}'):
                raise ValueError(f'Missing ayah cells {s}:{a}')
    for entry in data['entries']:
        for member in entry['members']:
            for lo, hi in member['ranges']:
                if any(str(i) not in cells.get(member['ayah'], {}) for i in range(lo, hi + 1)):
                    raise ValueError(f'Missing dataset cell in {member["ayah"]}')
    return len(cells)


def check_apk(apk, expected):
    with tempfile.TemporaryDirectory() as work, zipfile.ZipFile(apk) as archive:
        root = Path(work)
        for name in FILES:
            try:
                raw = archive.read('assets/flutter_assets/assets/' + name)
            except KeyError as error:
                raise ValueError(f'Missing APK asset {name}') from error
            dest = root / name
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(raw)
        return check(root, expected)


def check_inputs(inputs, hashes):
    """Read-only preflight of the builder overlay against validated local bytes."""
    for i, name in enumerate(FILES):
        file = inputs / 'app/assets' / name
        if i >= 2 and not file.exists():
            continue  # These CC0 files come from the checked-out commit.
        if not file.is_file() or hashlib.sha256(file.read_bytes()).hexdigest() != hashes[i]:
            raise ValueError(f'Missing or differing VPS input {name}; provision inputs before release')
    return 'VPS inputs'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['import-release', 'check', 'check-apk', 'check-web', 'provision', 'check-inputs'])
    parser.add_argument('target', type=Path)
    parser.add_argument('--assets', type=Path, default=ROOT / 'app/assets')
    parser.add_argument('--sha256', nargs=4)
    args = parser.parse_args()
    if args.action == 'check-inputs':
        if args.sha256 is None:
            parser.error('check-inputs requires four --sha256 digests')
        count = check_inputs(args.target, args.sha256)
    elif args.action == 'import-release':
        release(args.target)
        dest = args.assets / 'mutashabihat'
        dest.mkdir(parents=True, exist_ok=True)
        for name in ['version.json', 'mutashabihat.json']:
            shutil.copyfile(args.target / name, dest / name)
        count = check(args.assets)
    elif args.action == 'check-apk':
        count = check_apk(args.target, args.assets)
    elif args.action == 'check-web':
        count = check(args.target / 'assets/assets', args.assets)
    elif args.action == 'provision':
        check(args.assets)
        if not args.target.is_dir():
            raise ValueError('Provision target must already exist')
        # Only the generated private text is provisioned. CC0 releases come from git.
        dest = args.target / 'app/assets/index/cells.json'
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(args.assets / 'index/cells.json', dest)
        count = len(json.loads(dest.read_text()))
    else:
        count = check(args.target)
    print(f'{args.action}: {count} ayahs; release bytes and required cells verified')


if __name__ == '__main__':
    main()
