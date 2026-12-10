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
