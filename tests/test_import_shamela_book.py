import importlib.util
import json
from pathlib import Path
import subprocess
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]
SKILL = ROOT / '.claude/skills/import-shamela-book'


@pytest.fixture
def runner():
    spec = importlib.util.spec_from_file_location('shamela_import', SKILL / 'scripts/run_import.py')
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def entry(eid='book-pair', end=4):
    return {'id': eid, 'kind': 'pair', 'status': 'verified',
            'sources': [{'id': 'book', 'type': 'book', 'ref': 'Edition',
                         'locator': 'p. 1; Shamela 42 page 1'}],
            'members': [{'ayah': ayah, 'ranges': [[1, end]], 'source_ids': ['book'],
                         'diff': [[2, 2]], 'diff_source_ids': ['book'],
                         'diff_evidence': 'Author names word two, p. 1.'}
                        for ayah in ('2:170', '31:21')]}


def fragment(pages=(1,), eid='book-pair'):
    return {'entries': [entry(eid)],
            'coverage': [{'page_id': p, 'entry_ids': [eid] if i == 0 else [],
                          'skips': [] if i == 0 else [{'locator': f'p. {p}', 'reason': 'Continuation'}]}
                         for i, p in enumerate(pages)]}


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value), encoding='utf-8')
    return path


def git(repo, *args):
    return subprocess.run(['git', '-C', str(repo), *args], check=True,
                          capture_output=True, text=True).stdout.strip()


@pytest.fixture
def job(tmp_path):
    project = tmp_path / 'project'
    dataset = tmp_path / 'dataset'
    project.mkdir()
    dataset.mkdir()
    for repo in (project, dataset):
        git(repo, 'init', '-q')
        git(repo, 'config', 'user.name', 'Fixture')
        git(repo, 'config', 'user.email', 'fixture@example.invalid')
    (project / '.gitignore').write_text('assets-src/\n')
    write(dataset / 'data/002.json', [entry('owner-pair', 2)])
    (dataset / 'schema.json').write_text('{}')
    git(dataset, 'add', 'data/002.json', 'schema.json')
    git(dataset, 'commit', '-qm', 'Fixture')
    fake = tmp_path / 'transport.py'
    fake.write_text('''import json, os, pathlib, sys
args = sys.argv[1:]
mode = args.pop(0)
root = pathlib.Path(__file__).parent
with (root / "calls.jsonl").open("a") as f:
    f.write(json.dumps({"mode": mode, "args": args, "pid": os.getpid()}) + "\\n")
if mode == "scrape":
    book, out = int(args[0]), pathlib.Path(args[1])
    out.mkdir(parents=True, exist_ok=True)
    pages = [{"page_id": n, "page_num": str(n), "chapter": "Chapter", "text": "Text " + str(n)} for n in (1, 2)]
    (out / "pages.jsonl").write_text("".join(json.dumps(p) + "\\n" for p in pages))
    (out / "book.txt").write_text("Book text")
    (out / "raw").mkdir(exist_ok=True)
    for p in pages: (out / "raw" / (str(p["page_id"]) + ".html")).write_text("<title>Edition</title>")
    report = {"book_id": book, "last_page_id": 2, "page_count": 2, "empty_pages": [], "gaps": [], "failures": {}}
    if (root / "gap").exists(): report["gaps"] = [2]
    (out / "report.json").write_text(json.dumps(report))
elif mode == "codex":
    prompt = sys.stdin.read()
    context = json.loads(prompt.splitlines()[0].removeprefix("IMPORT_CONTEXT="))
    stage = context["stage"]
    if stage == "check" and (root / "interrupt").exists(): sys.exit(9)
    if stage == "extract":
        eid = "book-b" + str(context["from"])
        e = {"id": eid, "kind": "pair", "status": "verified", "sources": [{"id": "book", "type": "book", "ref": "Edition", "locator": "p. 1; Shamela 42 page 1"}], "members": [{"ayah": a, "ranges": [[1, 4]], "source_ids": ["book"]} for a in ("2:170", "31:21")]}
        result = {"entries": [e], "coverage": [{"page_id": n, "entry_ids": [eid], "skips": []} for n in range(context["from"], context["to"] + 1)]}
    else:
        result = json.loads(pathlib.Path(context["extracted"]).read_text())
        result["verdict"] = "checked"
        result["review"] = [{"entry_id": e["id"], "result": "Checked against book and cells"} for e in result["entries"]]
    pathlib.Path(context["output"]).write_text(json.dumps(result))
    pathlib.Path(args[args.index("-o") + 1]).write_text("Complete")
elif mode == "dataset":
    action = args[0]
    if action == "merge": pathlib.Path(args[args.index("--report") + 1]).write_text(json.dumps({"partial_overlaps_before": [], "partial_overlaps_after": []}))
    if action == "build":
        for flag, names in (("--output", ("version.json", "mutashabihat.json")), ("--export-output", ("mutashabihat.json", "mutashabihat.csv", "schema.json", "LICENSE-TANZIL.txt"))):
            out = pathlib.Path(args[args.index(flag) + 1]); out.mkdir(parents=True, exist_ok=True)
            for name in names: (out / name).write_text("artifact")
''')
    config = {'input': 'https://shamela.ws/book/42/7', 'slug': 'book', 'run': 'proof',
              'ref': 'Edition', 'version': 9, 'batch_size': 1, 'dataset_repo': str(dataset),
              'scrape_command': [sys.executable, str(fake), 'scrape'],
              'codex_command': [sys.executable, str(fake), 'codex'],
              'dataset_command': [sys.executable, str(fake), 'dataset']}
    config_path = write(tmp_path / 'config.json', config)
    return project, dataset, config_path, tmp_path


def test_book_input_is_strict(runner):
    assert runner.book_id('42') == 42
    assert runner.book_id('https://shamela.ws/book/42/7') == 42
    for value in ('0', '-1', 'https://evil.invalid/book/42', 'https://shamela.ws.evil/book/42'):
        with pytest.raises(ValueError): runner.book_id(value)


def test_full_corroboration_preserves_every_member_and_highlight(runner, tmp_path):
    baseline = tmp_path / 'data'
    before = write(baseline / '002.json', [entry('owner-pair', 2)]).read_bytes()
    checked = fragment()
    checked['verdict'] = 'checked'
    checked['review'] = [{'entry_id': 'book-pair', 'result': 'Confirmed'}]
    path = write(tmp_path / 'checked.json', checked)
    rows = runner.combine(baseline, [path], 'book', 'Edition')
    assert [r['id'] for r in rows] == ['owner-pair', 'book-pair']
    assert rows[1] == checked['entries'][0]
    assert (baseline / '002.json').read_bytes() == before
    write(path, {'entries': [{'id': 'owner-pair', 'locator': 'p. 1'}]})
    with pytest.raises(ValueError): runner.combine(baseline, [path], 'book', 'Edition')


@pytest.mark.parametrize('with_import', [False, True])
def test_staging_preserves_dataset_bytes_and_appends_imports(runner, job, with_import):
    project, dataset, config, tmp = job
    baseline = [entry('owner-z'), entry('owner-a')]
    baseline[0]['note'] = 'نص عربي'
    for surah in range(1, 99):
        value = baseline if surah == 2 else []
        (dataset / f'data/{surah:03}.json').write_text(
            json.dumps(value, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    git(dataset, 'add', *[f'data/{surah:03}.json' for surah in range(1, 99)])
    git(dataset, 'commit', '-qm', 'Canonical baseline')
    if not with_import:
        transport = tmp / 'transport.py'
        transport.write_text(transport.read_text()
                            .replace('"entries": [e]', '"entries": []')
                            .replace('"entry_ids": [eid], "skips": []',
                                     '"entry_ids": [], "skips": [{"locator": "p. 1", "reason": "No comparison"}]'))
    run = runner.run(config, project)
    for path in sorted((dataset / 'data').glob('*.json')):
        staged = run / 'data' / path.name
        if with_import and path.name == '002.json':
            entries = json.loads(staged.read_text())
            assert [e['id'] for e in entries] == ['owner-z', 'owner-a', 'book-b1', 'book-b2']
            assert entries[:2] == baseline
            assert staged.read_bytes() == (json.dumps(entries, ensure_ascii=False, indent=2) + '\n').encode()
        else:
            assert staged.read_bytes() == path.read_bytes(), path.name


def test_combine_refuses_baseline_edits_and_id_collisions(runner, tmp_path):
    write(tmp_path / 'data/002.json', [entry('owner-pair')])
    write(tmp_path / 'data/002.json', [entry('book-pair', 2)])
    value = fragment()
    value.update(verdict='checked', review=[{'entry_id': 'book-pair', 'result': 'Confirmed'}])
    path = write(tmp_path / 'checked.json', value)
    with pytest.raises(ValueError, match='Baseline edit'):
        runner.combine(tmp_path / 'data', [path], 'book', 'Edition')
    write(tmp_path / 'data/002.json', [entry('owner-pair')])
    with pytest.raises(ValueError, match='duplicate imported id'):
        runner.combine(tmp_path / 'data', [path, path], 'book', 'Edition')


def test_coverage_requires_all_pages_and_complete_citations(runner):
    runner.validate_fragment(fragment((1, 2)), [1, 2], 'book', 'Edition')
    with pytest.raises(ValueError): runner.validate_fragment(fragment(), [1, 2], 'book', 'Edition')
    broken = fragment()
    broken['entries'][0]['members'][0]['source_ids'] = []
    with pytest.raises(ValueError): runner.validate_fragment(broken, [1], 'book', 'Edition')


def test_gaps_stop_before_any_model_call(runner, job):
    project, _, config, tmp = job
    (tmp / 'gap').touch()
    with pytest.raises(ValueError, match='complete'): runner.run(config, project)
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()]
    assert [c['mode'] for c in calls] == ['scrape']


def test_interrupted_check_resumes_then_invalidates_stale_evidence(runner, job):
    project, dataset, config, tmp = job
    (tmp / 'interrupt').touch()
    with pytest.raises(RuntimeError): runner.run(config, project)
    run = project / 'assets-src/books/book/import/proof'
    manifest = json.loads((run / 'manifest.json').read_text())
    assert manifest['batches']['1']['extract']['output_sha256']
    assert 'check' not in manifest['batches']['1']
    assert 'build' not in manifest['completed_stages']
    (tmp / 'interrupt').unlink()
    runner.run(config, project)
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()]
    models = [c for c in calls if c['mode'] == 'codex']
    assert len(models) == 5
    assert models[0]['pid'] != models[2]['pid']
    assert 'gpt-6-astra' in models[0]['args'] and 'gpt-5.6-sol' in models[2]['args']
    assert ['merge', 'validate', 'build'] == [c['args'][0] for c in calls if c['mode'] == 'dataset']
    assert git(dataset, 'status', '--porcelain') == ''
    assert (run / 'snapshot/data/002.json').is_file()
    manifest = json.loads((run / 'manifest.json').read_text())
    assert manifest['dataset_base_sha'] == git(dataset, 'rev-parse', 'HEAD')
    assert manifest['book_hashes']['pages.jsonl']
    assert manifest['batches']['1']['check']['prompt_sha256']
    assert manifest['completed_stages'][-1] == 'build'
    checked = run / 'batches/1/checked.json'
    checked.write_text('{}')
    runner.run(config, project)
    later = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()]
    assert len([c for c in later if c['mode'] == 'codex']) == len(models) + 1
    cfg = json.loads(config.read_text()); cfg['extract_effort'] = 'high'; write(config, cfg)
    runner.run(config, project)
    last = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()]
    assert len([c for c in last if c['mode'] == 'codex']) == len(models) + 5


def test_changed_base_and_unignored_storage_are_refused(runner, job):
    project, dataset, config, _ = job
    runner.run(config, project)
    (dataset / 'schema.json').write_text('{"changed":true}')
    git(dataset, 'add', 'schema.json'); git(dataset, 'commit', '-qm', 'Changed base')
    with pytest.raises(ValueError, match='base'): runner.run(config, project)
    (project / '.gitignore').unlink()
    with pytest.raises(ValueError, match='ignored'): runner.run(config, project)


def test_edited_saved_prompt_invalidates_its_extract_and_check(runner, job):
    project, _, config, tmp = job
    run = runner.run(config, project)
    prompt = run / 'batches/1/extract.prompt.txt'
    prompt.write_text('Different instructions')
    before = len((tmp / 'calls.jsonl').read_text().splitlines())
    runner.run(config, project)
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()[before:]]
    assert len([c for c in calls if c['mode'] == 'codex']) == 2
    assert prompt.read_text().startswith('IMPORT_CONTEXT=')


def test_python_cell_lookup_does_not_mutate_snapshot(runner, tmp_path):
    (tmp_path / 'helper.py').write_text('cells = {}')
    runner.execute([sys.executable, '-c', 'import helper'], tmp_path, tmp_path / 'lookup.log')
    assert not (tmp_path / '__pycache__').exists()


def test_continuations_are_skipped_by_this_workflow(runner):
    value = fragment()
    value['entries'][0]['kind'] = 'continuation'
    with pytest.raises(ValueError, match='pair/family'):
        runner.validate_fragment(value, [1], 'book', 'Edition')


def test_repeated_failing_checker_stops_after_two_attempts(runner, job):
    project, _, config, tmp = job
    (tmp / 'interrupt').touch()
    for _ in range(2):
        with pytest.raises(RuntimeError, match='exit 9'): runner.run(config, project)
    with pytest.raises(RuntimeError, match='Two attempts'): runner.run(config, project)
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()]
    assert len([c for c in calls if c['mode'] == 'codex']) == 3


def test_changed_book_and_batch_boundaries_invalidate_checks(runner, job):
    project, _, config, tmp = job
    run = runner.run(config, project)
    old_hashes = json.loads((run / 'manifest.json').read_text())['book_hashes']
    script = tmp / 'transport.py'
    script.write_text(script.read_text().replace('"Text " + str(n)', '"New text " + str(n)'))
    runner.run(config, project)
    manifest = json.loads((run / 'manifest.json').read_text())
    assert old_hashes != manifest['book_hashes']
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()]
    assert len([c for c in calls if c['mode'] == 'codex']) == 8
    cfg = json.loads(config.read_text()); cfg['batch_size'] = 2; write(config, cfg)
    script.write_text(script.read_text().replace('"entry_ids": [eid], "skips": []',
        '"entry_ids": [eid] if n == context["from"] else [], "skips": [] if n == context["from"] else [{"locator": "p. 2", "reason": "Continuation"}]'))
    runner.run(config, project)
    manifest = json.loads((run / 'manifest.json').read_text())
    assert set(manifest['batches']) == {'1'}
    assert manifest['batches']['1']['check']['coverage'] == [1, 2]


def test_dataset_base_change_during_batch_cannot_reach_combine(runner, job, monkeypatch):
    project, dataset, config, _ = job
    execute = runner.execute
    changed = False
    def edit_after_extract(command, cwd, log, prompt=None):
        nonlocal changed
        pid = execute(command, cwd, log, prompt)
        if prompt and not changed:
            changed = True
            (dataset / 'schema.json').write_text('{"changed":true}')
            git(dataset, 'add', 'schema.json')
            git(dataset, 'commit', '-qm', 'Concurrent change')
        return pid
    monkeypatch.setattr(runner, 'execute', edit_after_extract)
    with pytest.raises(ValueError, match='base'):
        runner.run(config, project)
    run = project / 'assets-src/books/book/import/proof'
    manifest = json.loads((run / 'manifest.json').read_text())
    assert 'combine' not in manifest['completed_stages']
    assert not (run / 'combined.json').exists()


def test_resume_refuses_a_different_resolved_book_before_scraping(runner, job):
    project, _, config, tmp = job
    run = runner.run(config, project, stop_after='scrape')
    manifest_before = (run / 'manifest.json').read_bytes()
    calls_before = (tmp / 'calls.jsonl').read_bytes()
    cfg = json.loads(config.read_text())
    cfg['input'] = 'https://shamela.ws/book/43'
    write(config, cfg)
    with pytest.raises(ValueError, match='[Bb]ook.*new run'):
        runner.run(config, project, stop_after='scrape')
    assert (run / 'manifest.json').read_bytes() == manifest_before
    assert (tmp / 'calls.jsonl').read_bytes() == calls_before
    assert json.loads(manifest_before)['book_id'] == 42
    cfg['input'] = '42'; write(config, cfg)
    runner.run(config, project, stop_after='scrape')
