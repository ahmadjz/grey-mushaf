import json
import subprocess
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from changelog import parse_changelog  # noqa: E402


def test_releases_newest_first_with_their_changes():
    text = '# سجل التغييرات\n\n## 1.1.0 — 2026-12-10\n\n- أمر\n- آخر\n\n## 1.0.0 — 2026-12-04\n\n- أول\n'
    assert parse_changelog(text) == [
        {'version': '1.1.0', 'date': '2026-12-10', 'changes': ['أمر', 'آخر']},
        {'version': '1.0.0', 'date': '2026-12-04', 'changes': ['أول']},
    ]


@pytest.mark.parametrize('text', [
    '## 1.0 — 2026-12-04\n- x\n',
    '## 1.0.0 — 2026-13-04\n- x\n',
    '## 1.0.0 — 2026-12-04\n',
    '## 1.0.0 — 2026-12-04\n- x\n## 1.0.0 — 2026-12-05\n- y\n',
    '- orphan\n',
])
def test_a_malformed_changelog_is_refused(text):
    with pytest.raises(ValueError):
        parse_changelog(text)


def test_the_repo_changelog_parses_and_names_the_app_version():
    releases = parse_changelog((ROOT / 'CHANGELOG.md').read_text())
    pubspec = (ROOT / 'app' / 'pubspec.yaml').read_text()
    assert f"version: {releases[0]['version']}+" in pubspec
    out = subprocess.run([sys.executable, str(ROOT / 'scripts' / 'changelog.py'), str(ROOT / 'CHANGELOG.md')],
                         check=True, capture_output=True, text=True).stdout
    assert json.loads(out) == releases
