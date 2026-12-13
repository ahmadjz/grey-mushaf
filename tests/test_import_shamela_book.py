import importlib.util
import json
import shutil
import io
import tarfile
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
    real = Path.home() / 'Documents/quran-mutashabihat'
    # Exercise the real frozen v8 implementation/resources in an isolated git repo.
    raw = subprocess.check_output(['git', '-C', str(real), 'archive', '1e8fa9e',
        'tools', 'third_party', 'schema.json', 'export/schema.json', 'export/LICENSE-TANZIL.txt'])
    with tarfile.open(fileobj=io.BytesIO(raw)) as archive:
        archive.extractall(dataset, filter='data')
    tracked = [str(p.relative_to(dataset)) for name in ('tools', 'third_party', 'export')
               for p in (dataset / name).rglob('*') if p.is_file()]
    git(dataset, 'add', 'data/002.json', 'schema.json', *tracked)
    git(dataset, 'commit', '-qm', 'Fixture')
    fake = tmp_path / 'transport.py'
    fake.write_text('''import json, os, pathlib, sys
args = sys.argv[1:]
mode = args.pop(0)
root = pathlib.Path(__file__).parent
with (root / "calls.jsonl").open("a") as f:
    f.write(json.dumps({"mode": mode, "args": args, "pid": os.getpid()}) + "\\n")
if mode == "preflight":
    print(json.dumps({"github_account": "fixture", "models": args or ["gpt-6.3-astra", "gpt-6.2-sol"]}))
elif mode == "scrape":
    book, out = int(args[0]), pathlib.Path(args[1])
    out.mkdir(parents=True, exist_ok=True)
    pages = [{"page_id": n, "page_num": str(n), "chapter": "Chapter", "text": "Text " + str(n)} for n in (1, 2)]
    (out / "pages.jsonl").write_text("".join(json.dumps(p) + "\\n" for p in pages))
    (out / "book.txt").write_text("Book text")
    (out / "raw").mkdir(exist_ok=True)
    for p in pages: (out / "raw" / (str(p["page_id"]) + ".html")).write_text("<title>Edition</title>")
    report = {"book_id": book, "last_page_id": 2, "page_count": 2, "empty_pages": [], "gaps": [], "failures": {}, "terminal_evidence": {"page_id": 2, "last_link": 2, "next_link": None, "next_disabled": True}}
    if (root / "gap").exists(): report["gaps"] = [2]
    (out / "report.json").write_text(json.dumps(report))
elif mode == "codex":
    prompt = sys.stdin.read()
    context = json.loads(prompt.splitlines()[0].removeprefix("IMPORT_CONTEXT="))
    stage = context["stage"]
    if stage == "check" and (root / "interrupt").exists(): sys.exit(9)
    if stage == "extract":
        eid = "book-b" + str(context["from"])
        e = {"id": eid, "kind": "pair", "status": "verified", "sources": [{"id": "book", "type": "book", "ref": "Edition", "locator": "p. " + str(context["from"]) + "; Shamela 42 page " + str(context["from"])}], "members": [{"ayah": a, "ranges": [[1, 4]], "source_ids": ["book"]} for a in ("2:170", "31:21")]}
        result = {"entries": [e], "coverage": [{"page_id": n, "entry_ids": [eid], "skips": []} for n in range(context["from"], context["to"] + 1)]}
    else:
        result = json.loads(pathlib.Path(context["extracted"]).read_text())
        result["verdict"] = "checked"
        result["review"] = [{"entry_id": e["id"], "result": "Checked against book and cells"} for e in result["entries"]]
        if "previous_checked" in context:
            previous = json.loads(pathlib.Path(context["previous_checked"]).read_text())
            result["recheck"] = {
                "highlights": [
                    {"entry_id": e["id"], "ayah": m["ayah"],
                     "kept": [i for lo, hi in m["diff"] for i in range(lo, hi + 1)],
                     "removed": [], "reason": "Kept the named words"}
                    for e in previous["entries"] for m in e["members"] if "diff" in m],
                "skips": [
                    {"page_id": p["page_id"], "index": i, "restored": False, "entry_ids": [],
                     "reason": "Confirmed skip against the raw page"}
                    for p in previous["coverage"] for i, _ in enumerate(p["skips"], 1)],
            }
    result["explanation_evidence"] = [
        {"entry_id": e["id"], "source_id": src["id"], "explanations": [],
         "exclusion": {"page": int(src["locator"].split("page ")[-1]), "reason": "Fixture mentions the comparison only."}}
        for e in result["entries"] for src in e["sources"]
    ]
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
              'dataset_command': [sys.executable, str(fake), 'dataset'],
              'preflight_command': [sys.executable, str(fake), 'preflight'],
              'expected_base': git(dataset, 'rev-parse', 'HEAD'), 'github_account': 'fixture',
              'profile': {'author_start': 1, 'editor_ranges': [], 'discussion': 'Heading starts a discussion',
                          'volumes': [{'from': 1, 'to': 2, 'label': '1', 'printed_pages': '1–2',
                                       'evidence': [1, 2]}]}}
    config_path = write(tmp_path / 'config.json', config)
    return project, dataset, config_path, tmp_path


def test_book_input_is_strict(runner):
    assert runner.book_id('42') == 42
    assert runner.book_id('https://shamela.ws/book/42/7') == 42
    for value in ('0', '-1', 'https://evil.invalid/book/42', 'https://shamela.ws.evil/book/42'):
        with pytest.raises(ValueError): runner.book_id(value)


@pytest.mark.parametrize('words', ['~/words.db', None])
def test_words_path_is_normalized_for_validation_hashes_and_prompts(runner, job, monkeypatch, words):
    project, _, config, tmp = job
    monkeypatch.setenv('HOME', str(tmp))
    word_file = tmp / 'words.db'
    word_file.write_bytes(b'External word-table fixture')
    cfg = json.loads(config.read_text()); cfg['words'] = words; write(config, cfg)
    normalized = str(word_file.resolve()) if words else ''
    original = runner.subprocess.run
    seen = []

    def validate_argv(command, **kwargs):
        if '-c' in command and 'dataset.validation_cells' in command[command.index('-c') + 1]:
            assert command[-2] == normalized
            seen.append(command[-2])
            # This test checks transport/path normalization; use the pinned corpus
            # rather than constructing a second full private QUL database.
            command = [*command[:-2], '', command[-1]]
        return original(command, **kwargs)

    monkeypatch.setattr(runner.subprocess, 'run', validate_argv)
    run = runner.run(config, project, stop_after='batches')
    assert len(seen) == 4
    context = json.loads((run / 'batches/1/extract.prompt.txt').read_text().splitlines()[0].removeprefix('IMPORT_CONTEXT='))
    assert context['words'] == normalized


def test_full_corroboration_preserves_every_member_and_highlight(runner, tmp_path):
    baseline = tmp_path / 'data'
    before = write(baseline / '002.json', [entry('owner-pair', 2)]).read_bytes()
    checked = fragment()
    checked['verdict'] = 'checked'
    checked['review'] = [{'entry_id': 'book-pair', 'result': 'Confirmed'}]
    path = write(tmp_path / 'checked.json', checked)
    rows = runner.combine(baseline, [path], 'book', 'Edition')
    assert rows[0]['id'] == 'owner-pair'
    assert rows[1]['id'].startswith('book-')
    assert dict(rows[1], id='book-pair') == checked['entries'][0]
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
    cfg = json.loads(config.read_text()); cfg['expected_base'] = git(dataset, 'rev-parse', 'HEAD'); write(config, cfg)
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
            assert [e['id'] for e in entries[:2]] == ['owner-z', 'owner-a']
            assert len(entries) == 4 and len({e['id'] for e in entries}) == 4
            assert all(e['id'].startswith('book-') for e in entries[2:])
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
    rows = runner.combine(tmp_path / 'data', [path, path], 'book', 'Edition')
    assert len(rows) == 2  # Repeated identical evidence is idempotent.
    assert dict(rows[-1], id='book-pair') == value['entries'][0]


def test_combine_deduplicates_shamela_pages_before_assigning_ids(runner, tmp_path):
    baseline = tmp_path / 'data'
    baseline.mkdir()
    value = checked(fragment())
    source = value['entries'][0]['sources'][0]
    source['locator'] = ('p. 1; Shamela 42 page 1؛ continuation p. 2 (Shamela 42 page 2)؛ '
                         'comparison on p. 2 (Shamela 42 page 2؛ Shamela 42 page 3); '
                         'Shamela 99 page 2; Shamela 42 page 1')
    repeated = write(tmp_path / 'repeated.json', value)
    source['locator'] = ('p. 1; Shamela 42 page 1؛ continuation p. 2 (Shamela 42 page 2)؛ '
                         'comparison on p. 2 (Shamela 42 page 3); Shamela 99 page 2')
    clean = write(tmp_path / 'clean.json', value)

    rows = runner.combine(baseline, [repeated, clean], 'book', 'Edition')

    assert len(rows) == 1
    assert rows[0]['sources'][0]['locator'] == source['locator']


def test_coverage_requires_all_pages_and_complete_citations(runner):
    runner.validate_fragment(fragment((1, 2)), [1, 2], 'book', 'Edition')
    with pytest.raises(ValueError): runner.validate_fragment(fragment(), [1, 2], 'book', 'Edition')
    broken = fragment()
    broken['entries'][0]['members'][0]['source_ids'] = []
    with pytest.raises(ValueError): runner.validate_fragment(broken, [1], 'book', 'Edition')


@pytest.mark.parametrize(('page_id', 'field'), [(1, 'skips'), (2, 'entry_ids')])
def test_missing_coverage_list_names_page_and_field(runner, page_id, field):
    value = fragment((1, 2))
    del value['coverage'][page_id - 1][field]

    with pytest.raises(ValueError, match=rf'Coverage page {page_id}: {field} must be a list'):
        runner.validate_fragment(value, [1, 2], 'book', 'Edition')


def test_report_keys_are_run_relative(runner, job):
    project, _, config, tmp = job
    run = runner.run(config, project)
    keys = {'batches/1/checked.json', 'batches/2/checked.json'}
    assert set(runner.load(run / 'import-id-map.json')) == keys
    assert set(runner.load(run / 'merge-report.json')['import_evidence']) == keys
    assert str(tmp) not in (run / 'merge-report.json').read_text()


def test_recheck_uses_pinned_outputs_and_runs_only_fresh_checks(runner, job, monkeypatch):
    project, _, config, tmp = job
    original = runner.run(config, project)
    source_manifest = (original / 'manifest.json').read_bytes()
    changed_runner = tmp / 'changed_runner.py'
    changed_runner.write_text('# Recheck runs with an updated runner')
    monkeypatch.setattr(runner, '__file__', str(changed_runner))
    cfg = runner.load(config)
    cfg.update(run='review', recheck_from='proof', recheck_notes={'1': 'Check the first discussion'},
               preflight_command=[*cfg['preflight_command'], 'gpt-6.2-sol'])
    write(config, cfg)
    calls = tmp / 'calls.jsonl'
    calls.write_text('')

    run = runner.run(config, project)
    assert run != original
    assert (original / 'manifest.json').read_bytes() == source_manifest
    state = runner.load(run / 'manifest.json')
    assert state['recheck']['source_manifest_sha256'] == runner.digest(source_manifest)
    assert state['runner_sha256'] == runner.digest(changed_runner.read_bytes())
    assert all(set(batch) == {'check'} for batch in state['batches'].values())
    assert state['completed_stages'] == ['reuse-book', 'batches', 'combine', 'merge', 'validate', 'build']
    modes = [json.loads(line)['mode'] for line in calls.read_text().splitlines()]
    assert modes == ['preflight', 'codex', 'codex', 'dataset', 'dataset', 'dataset']
    for batch in ('1', '2'):
        prompt = (run / f'batches/{batch}/check.prompt.txt').read_text()
        context = json.loads(prompt.splitlines()[0].removeprefix('IMPORT_CONTEXT='))
        assert context['stage'] == 'check'
        assert Path(context['extracted']).read_bytes() == (original / f'batches/{batch}/fragment.json').read_bytes()
        assert Path(context['previous_checked']).read_bytes() == (original / f'batches/{batch}/checked.json').read_bytes()
        assert context['recheck_notes'] == (['Check the first discussion'] if batch == '1' else [])

    (tmp / 'calls.jsonl').write_text('')
    runner.run(config, project)
    assert [json.loads(line)['mode'] for line in calls.read_text().splitlines()] == ['dataset'] * 3


@pytest.mark.parametrize('modified', ['book/raw/1.html', 'batches/1/fragment.json', 'batches/2/checked.json'])
def test_recheck_refuses_changed_source_evidence_before_model_calls(runner, job, modified):
    project, _, config, tmp = job
    original = runner.run(config, project, stop_after='batches')
    path = original / modified
    path.write_bytes(path.read_bytes() + b' ')
    cfg = runner.load(config)
    write(config, dict(cfg, run='review', recheck_from='proof'))
    calls = tmp / 'calls.jsonl'
    calls.write_text('')

    with pytest.raises(ValueError, match='Recheck evidence hash mismatch'):
        runner.run(config, project)
    assert not calls.read_text()


def test_review_replay_rebuilds_pinned_checks_with_recorded_corrections(runner, job):
    project, _, config, tmp = job
    runner.run(config, project)
    cfg = runner.load(config)
    cfg.update(run='review', recheck_from='proof',
               preflight_command=[*cfg['preflight_command'], 'gpt-6.2-sol'])
    source = runner.run(write(config, cfg), project)
    write(source / 'status.json', {'state': 'completed', 'exit_code': 0})
    checked_path = source / 'batches/1/checked.json'
    original = checked_path.read_bytes()
    before = runner.load(checked_path)['review'][0]['result']
    corrections = write(tmp / 'corrections.json', {
        'source_manifest_sha256': runner.digest((source / 'manifest.json').read_bytes()),
        'replacements': [{'batch': '1', 'path': ['review', 0, 'result'], 'before': before,
                          'after': 'Corrected from p. 1'}],
    })
    calls = tmp / 'calls.jsonl'
    calls.write_text('')
    script = SKILL / 'scripts/replay_review.py'
    command = [sys.executable, '-B', str(script), str(source), str(corrections), 'corrected']

    subprocess.run(command, check=True, capture_output=True, text=True)

    output = source.parent / 'corrected'
    manifest = runner.load(output / 'manifest.json')
    assert manifest['dataset_base_sha'] == cfg['expected_base']
    assert manifest['completed_stages'] == ['reviewed-checks', 'combine', 'merge', 'validate', 'build']
    assert runner.load(output / 'batches/1/checked.json')['review'][0]['result'] == 'Corrected from p. 1'
    assert checked_path.read_bytes() == original
    assert not calls.read_text()
    assert set(runner.load(output / 'merge-report.json')['import_evidence']) == {
        'batches/1/checked.json', 'batches/2/checked.json'}


@pytest.mark.parametrize('omission', ['cell', 'member', 'skip'])
def test_recheck_rejects_missing_highlight_cells_members_or_skips(runner, omission):
    previous = checked(fragment((1, 2)))
    previous['entries'][0]['members'][0]['diff'] = [[2, 3]]
    revised = checked(fragment((1, 2)))
    revised['recheck'] = {
        'highlights': [
            {'entry_id': 'book-pair', 'ayah': '2:170', 'kept': [2],
             'removed': [3], 'reason': 'Only word two is named on p. 1'},
            {'entry_id': 'book-pair', 'ayah': '31:21', 'kept': [2],
             'removed': [], 'reason': 'Word two is named on p. 1'},
        ],
        'skips': [{'page_id': 2, 'index': 1, 'restored': False, 'entry_ids': [],
                   'reason': 'Page 2 continues the answer'}],
    }
    runner.validate_recheck(revised, previous)
    if omission == 'cell':
        revised['recheck']['highlights'][0]['removed'] = []
    elif omission == 'member':
        revised['recheck']['highlights'].pop()
    else:
        revised['recheck']['skips'].clear()
    with pytest.raises(ValueError, match='Recheck must account for every previous'):
        runner.validate_recheck(revised, previous)


@pytest.mark.parametrize(('ids', 'keep_skip', 'message'), [
    ([], False, 'restored skip requires at least one entry'),
    (['book-restored'], True, 'restored skip is still in final coverage'),
])
def test_recheck_rejects_inconsistent_skip_restoration(runner, ids, keep_skip, message):
    previous = checked(fragment((1, 2)))
    revised = checked(fragment((1, 2)))
    restored = entry('book-restored')
    revised['entries'].append(restored)
    revised['review'].append({'entry_id': restored['id'], 'result': 'Confirmed'})
    page = revised['coverage'][1]
    page['entry_ids'].append(restored['id'])
    if not keep_skip:
        page['skips'].clear()
    else:
        page['skips'][0]['reason'] = 'Reworded account of the same skip'
    revised['recheck'] = {
        'highlights': [
            {'entry_id': 'book-pair', 'ayah': ayah, 'kept': [2], 'removed': [],
             'reason': 'Word two is named on p. 1'}
            for ayah in ('2:170', '31:21')
        ],
        'skips': [{'page_id': 2, 'index': 1, 'restored': True, 'entry_ids': ids,
                   'reason': 'The book identifies the comparison on p. 2'}],
    }

    with pytest.raises(ValueError, match=message):
        runner.validate_recheck(revised, previous)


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
    assert 'gpt-6.3-astra' in models[0]['args'] and 'gpt-6.2-sol' in models[2]['args']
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


def checked(value):
    value.update(verdict='checked', review=[{'entry_id': e['id'], 'result': 'Confirmed cells/page'}
                                           for e in value['entries']])
    return value


@pytest.mark.parametrize('bad', ['json', 'cells', 'candidate', 'schema'])
def test_invalid_zero_exit_is_bounded_and_keeps_attempt_evidence(runner, job, bad):
    project, _, config, tmp = job
    script = tmp / 'transport.py'
    mutation = {'json': '"not json"', 'cells': 'json.dumps(dict(result, entries=[dict(result["entries"][0], members=[dict(m, ranges=[[1, 999]]) for m in result["entries"][0]["members"]])]))',
                'candidate': 'json.dumps(dict(result, entries=[dict(result["entries"][0], status="candidate")]))',
                'schema': 'json.dumps(dict(result, entries=[dict(result["entries"][0], extra=True)]))'}[bad]
    script.write_text(script.read_text().replace('write_text(json.dumps(result))', f'write_text({mutation})'))
    for _ in range(2):
        with pytest.raises((ValueError, RuntimeError)):
            runner.run(config, project)
    with pytest.raises(RuntimeError, match='Two attempts'):
        runner.run(config, project)
    folder = project / 'assets-src/books/book/import/proof/batches/1'
    stage = 'check' if bad == 'candidate' else 'extract'
    for number in (1, 2):
        assert len(list(folder.glob(f'{stage}.attempt-{number}.*.log'))) == 1
        assert len(list(folder.glob(f'{stage}.attempt-{number}.*.json'))) == 1
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()]
    assert len([c for c in calls if c['mode'] == 'codex']) == (3 if bad == 'candidate' else 2)
    manifest = json.loads((folder.parents[1] / 'manifest.json').read_text())
    assert not manifest['batches']['1'].get(stage)


def test_checked_candidates_are_refused(runner):
    value = checked(fragment())
    value['entries'][0]['status'] = 'candidate'
    with pytest.raises(ValueError, match='verified'):
        runner.validate_fragment(value, [1], 'book', 'Edition', checked=True)


@pytest.mark.parametrize('mutation', ['author', 'volume', 'editor', 'discussion', 'base', 'account'])
def test_profile_and_preflight_refuse_incomplete_inputs(runner, job, mutation):
    project, _, config, tmp = job
    cfg = json.loads(config.read_text())
    if mutation == 'author': cfg['profile']['author_start'] = 3
    if mutation == 'volume': cfg['profile']['volumes'][0]['to'] = 1
    if mutation == 'editor': cfg['profile']['editor_ranges'] = [[2, 1]]
    if mutation == 'discussion': cfg['profile']['discussion'] = ''
    if mutation == 'base': cfg['expected_base'] = 'v999'
    if mutation == 'account': cfg['github_account'] = 'wrong'
    write(config, cfg)
    with pytest.raises((ValueError, subprocess.CalledProcessError)):
        runner.run(config, project)
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()] if (tmp / 'calls.jsonl').exists() else []
    assert not any(c['mode'] == 'codex' for c in calls)


def test_profile_changes_invalidate_extract_and_check(runner, job):
    project, _, config, tmp = job
    runner.run(config, project)
    before = len((tmp / 'calls.jsonl').read_text().splitlines())
    cfg = json.loads(config.read_text()); cfg['profile']['discussion'] = 'New reviewed heading structure'
    write(config, cfg)
    run = runner.run(config, project)
    calls = [json.loads(x) for x in (tmp / 'calls.jsonl').read_text().splitlines()[before:]]
    assert len([c for c in calls if c['mode'] == 'codex']) == 4
    prompt = (run / 'batches/1/check.prompt.txt').read_text()
    assert 'New reviewed heading structure' in prompt
    assert 'evidence_probe' in prompt


def test_real_merger_is_deterministic_lossless_and_maps_evidence(runner, job):
    project, dataset, _, tmp = job
    baseline = tmp / 'baseline'
    write(baseline / '002.json', [entry('owner-pair', 2)])
    before = (baseline / '002.json').read_bytes()
    a, b = checked(fragment(eid='book-same')), checked(fragment((2,), eid='book-same'))
    a['entries'][0]['note'] = 'First discussion'
    b['entries'][0]['note'] = 'Second discussion'
    b['entries'][0]['sources'][0]['locator'] = 'p. 2; Shamela 42 page 2'
    for m in b['entries'][0]['members']:
        m['diff'] = [[3, 3]]; m['diff_evidence'] = 'Word three, p. 2.'
    separate = [write(tmp / 'a.json', a), write(tmp / 'b.json', b)]
    # The same discussions in one batch, with different model ids, must consolidate identically.
    b2 = json.loads(json.dumps(b)); b2['entries'][0]['id'] = 'book-changed-boundary'
    b2['entries'][0]['members'].reverse()
    together = {'entries': a['entries'] + b2['entries'], 'coverage': [a['coverage'][0],
                dict(b['coverage'][0], entry_ids=['book-changed-boundary'])]}
    together = checked(together)
    results = []
    for i, paths in enumerate((separate, list(reversed(separate)), [write(tmp / 'together.json', together)])):
        id_map = {}
        rows = runner.combine(baseline, paths, 'book', 'Edition', id_map=id_map, run_directory=tmp)
        data = tmp / f'merge-{i}/data'; write(data / '002.json', rows)
        report = tmp / f'merge-{i}/report.json'
        proc = subprocess.run([sys.executable, str(dataset / 'tools/dataset.py'), 'merge', '--data', str(data),
                               '--report', str(report)], capture_output=True, text=True)
        assert proc.returncode == 0, proc.stderr
        runner.annotate_merge_report(report, id_map)
        result = json.loads((data / '002.json').read_text())
        mapping = json.loads(report.read_text())
        assert len(result) == 1
        row = result[0]
        assert row['id'] == min(e['id'] for e in rows)  # R212 lexical-minimum equal sets.
        assert row['note'] == 'First discussion\n\nSecond discussion'
        assert len(row['sources']) == 2
        assert mapping['source_aliases']
        for member in row['members']:
            assert member['ranges'] == [[1, 4]]
            assert member['diff'] == [[2, 3]]
            assert 'p. 2' in member['diff_evidence']
        for path in paths:
            evidence = runner.load(path)
            for page in evidence['coverage']:
                for old_id in page['entry_ids']:
                    assert mapping['import_evidence'][path.name][old_id] == [row['id']]
            for review in evidence['review']:
                assert mapping['import_evidence'][path.name][review['entry_id']] == [row['id']]
        results.append(result)
    assert results[0] == results[1] == results[2]
    assert (baseline / '002.json').read_bytes() == before


def test_real_merger_containment_preserves_different_book_per_member(runner, job):
    _, dataset, _, tmp = job
    baseline = tmp / 'baseline'
    targets = []
    for eid, extra in [('owner-a', '5:104'), ('owner-b', '43:22')]:
        row = entry(eid, 3)
        row['kind'] = 'family'
        row['sources'] = [{'id': 'earlier-book', 'type': 'book', 'ref': 'Different edition',
                           'locator': 'Different book p. 90'}]
        row['members'].append(dict(row['members'][0], ayah=extra))
        for member in row['members']:
            member.update(source_ids=['earlier-book'], diff=[[3, 3]],
                          diff_source_ids=['earlier-book'], diff_evidence='Earlier author: word three, p. 90.')
        targets.append(row)
    write(baseline / '002.json', targets)
    before = (baseline / '002.json').read_bytes()
    path = write(tmp / 'contained.json', checked(fragment()))
    id_map = {}
    rows = runner.combine(baseline, [path], 'book', 'Edition', id_map=id_map, run_directory=tmp)
    data = tmp / 'contained/data'; write(data / '002.json', rows)
    report = tmp / 'contained/report.json'
    proc = subprocess.run([sys.executable, str(dataset / 'tools/dataset.py'), 'merge',
                           '--data', str(data), '--report', str(report)], capture_output=True, text=True)
    assert proc.returncode == 0, proc.stderr
    runner.annotate_merge_report(report, id_map)
    result = json.loads((data / '002.json').read_text())
    mapping = json.loads(report.read_text())
    final_ids = ['owner-a', 'owner-b']
    assert sorted(row['id'] for row in result) == final_ids
    contribution = id_map[path.name]['book-pair']
    assert mapping['removed_to_final'][contribution] == final_ids
    # The same original id occurs in coverage and review; both resolve to every target.
    for old in [p['entry_ids'][0] for p in runner.load(path)['coverage']] + [
            review['entry_id'] for review in runner.load(path)['review']]:
        assert mapping['import_evidence'][path.name][old] == final_ids
    for row in result:
        assert {s['ref'] for s in row['sources']} == {'Edition', 'Different edition'}
        sources = {s['ref']: s['id'] for s in row['sources']}
        for member in row['members']:
            if member['ayah'] in ('2:170', '31:21'):
                assert member['ranges'] == [[1, 4]]
                assert member['diff'] == [[2, 3]]
                assert set(member['source_ids']) == set(sources.values())
                assert set(member['diff_source_ids']) == set(sources.values())
                assert 'Author names word two, p. 1.' in member['diff_evidence']
                assert 'Earlier author: word three, p. 90.' in member['diff_evidence']
            else:
                assert member['ranges'] == [[1, 3]]
                assert member['diff'] == [[3, 3]]
                assert member['source_ids'] == [sources['Different edition']]
                assert member['diff_source_ids'] == [sources['Different edition']]
                assert 'Author names word two' not in member['diff_evidence']
    assert (baseline / '002.json').read_bytes() == before


def test_pilot_probe_requires_real_page_and_cell_evidence(runner, job):
    project, _, config, tmp = job
    run = runner.run(config, project, stop_after='scrape')
    cfg = json.loads(config.read_text())
    cfg['evidence_probe'] = {'pages': [1], 'cells': [{'ayah': '2:170', 'word': 1}]}
    output = write(tmp / 'checked.json', checked(fragment()))
    log = tmp / 'probe.log'
    with pytest.raises(ValueError, match='evidence_probe'):
        runner.validate_output(output, [1], cfg, run / 'snapshot', log, book=run / 'book')
    code = ('import sys,json; sys.path.insert(0,sys.argv[1]); import tanzil; '
            'print(json.dumps(list(tanzil.load().cells["2:170"][1])))')
    words = json.loads(subprocess.check_output([sys.executable, '-B', '-c', code,
                                               str(run / 'snapshot/tools')], text=True))
    value = json.loads(output.read_text())
    value['evidence_probe'] = {'pages': [{'page_id': 1, 'page_num': '1', 'volume': None,
        'chapter': 'Chapter', 'raw_sha256': runner.digest((run / 'book/raw/1.html').read_bytes())}],
        'cells': [{'ayah': '2:170', 'word': 1, 'text': words}]}
    write(output, value)
    runner.validate_output(output, [1], cfg, run / 'snapshot', log, book=run / 'book')


def test_real_dataset_pipeline_builds_exports_without_touching_base(runner, job):
    project, dataset, config, _ = job
    cfg = json.loads(config.read_text()); cfg.pop('dataset_command'); write(config, cfg)
    before = runner.hashes(dataset / 'data')
    run = runner.run(config, project)
    assert runner.hashes(dataset / 'data') == before
    assert git(dataset, 'status', '--porcelain') == ''
    report = json.loads((run / 'merge-report.json').read_text())
    assert report['removed_to_final'] and report['import_evidence']
    assert len(json.loads((run / 'data/002.json').read_text())) == 1
    assert json.loads((run / 'dist/version.json').read_text())['version'] == 9
    assert sorted(p.name for p in (run / 'export').iterdir() if p.is_file()) == [
        'LICENSE-TANZIL.txt', 'mutashabihat.csv', 'mutashabihat.json', 'schema.json']
    assert list((run / 'export/csv').glob('*.csv'))
    manifest = json.loads((run / 'manifest.json').read_text())
    assert manifest['artifacts']['export'] == runner.hashes(run / 'export')


@pytest.mark.parametrize('failure', ['account', 'model', None])
def test_real_preflight_checks_account_and_both_cli_answers(runner, tmp_path, monkeypatch, failure):
    from types import SimpleNamespace
    calls = []
    def fake_run(command, **kwargs):
        assert command == ['gh', 'api', 'user', '--jq', '.login']
        return SimpleNamespace(stdout='wrong' if failure == 'account' else 'fixture')
    def fake_execute(command, cwd, log, prompt=None):
        calls.append(command[command.index('-m') + 1])
        assert '--sandbox' in command and 'read-only' in command
        assert prompt == 'Reply with exactly PREFLIGHT_OK. Do not use tools.'
        Path(command[command.index('-o') + 1]).write_text('NO' if failure == 'model' else 'PREFLIGHT_OK')
        return 123
    monkeypatch.setattr(runner.subprocess, 'run', fake_run)
    monkeypatch.setattr(runner, 'execute', fake_execute)
    cfg = {'github_account': 'fixture'}
    if failure:
        with pytest.raises(ValueError): runner.preflight(cfg, tmp_path, tmp_path, ['codex'])
    else:
        proof = runner.preflight(cfg, tmp_path, tmp_path, ['codex'])
        assert proof['models'] == calls == ['gpt-6.3-astra', 'gpt-6.2-sol']
    if failure == 'account': assert calls == []


def test_model_cannot_modify_book_evidence_and_pass_attempt(runner, job):
    project, _, config, tmp = job
    script = tmp / 'transport.py'
    script.write_text(script.read_text().replace('stage = context["stage"]',
        'stage = context["stage"]\n    pathlib.Path(context["book"], "raw/1.html").write_text("changed evidence")'))
    with pytest.raises(ValueError, match='[Bb]ook.*changed'):
        runner.run(config, project)
    manifest = json.loads((project / 'assets-src/books/book/import/proof/manifest.json').read_text())
    assert 'extract' not in manifest['batches']['1']
    assert any(k.startswith('1-extract:') and v == 1 for k, v in manifest['attempts'].items())


def explanation_case(runner):
    first = entry('book-first')
    second = entry('book-second')
    first['sources'][0].update(id='milak-2a6656a64a0c', locator='p. 10; Shamela 42 pages 39–42')
    second['sources'][0].update(id='milak', locator='p. 11; Shamela 42 page 39 (answer through page 42)')
    for row in (first, second):
        for member in row['members']:
            member['source_ids'] = [row['sources'][0]['id']]
            if 'diff_source_ids' in member:
                member['diff_source_ids'] = member['source_ids']
    second['members'][1]['ayah'] = '2:14'
    catalog = runner.backfill_catalog([first, second], 42, 42)
    pages = {n: {'page_id': n, 'text': 'none'} for n in range(1, 43)}
    pages[41]['text'] = 'ويحتمل وجهًا\n\n__________\n\nشرح المحقق'
    profile = {'author_start': 20, 'editor_ranges': []}
    states = {field: True for field in ('author_text', 'reasoning', 'qualifiers', 'summary')}
    value = {'verdict': 'checked', 'results': []}
    for citation in catalog:
        value['results'].append({k: citation[k] for k in ('entry_id', 'source_id')} | {
            'explanations': [{'ayahs': list(citation['ayahs']), 'quote': 'ويحتمل وجهًا', 'summary': 'يذكر احتمالًا.',
                              'pages': [41, 41], 'review': dict(states, evidence='p. 41: ويحتمل وجهًا')}],
        })
    return [first, second], catalog, pages, profile, value


def test_backfill_projects_exact_citations_once_across_a_boundary(runner):
    base, catalog, pages, profile, value = explanation_case(runner)
    assert [c['source_id'] for c in catalog] == ['milak-2a6656a64a0c', 'milak']
    assert [c['owner'] for c in catalog] == [39, 39]
    overlay = runner.validate_backfill(value, catalog, pages, profile, checked=True)
    again = runner.apply_backfill(base, overlay + overlay)
    assert again[0]['explanations'][0]['source_id'] == 'milak-2a6656a64a0c'
    assert again[1]['explanations'][0]['source_id'] == 'milak'
    assert again[0]['explanations'][0]['ayahs'] != again[1]['explanations'][0]['ayahs']
    assert all(len(e['explanations']) == 1 for e in again)
    assert runner.apply_backfill(again, overlay) == again
    assert [{k: v for k, v in e.items() if k != 'explanations'} for e in again] == base


@pytest.mark.parametrize('defect', ['missing', 'duplicate', 'scope', 'editor', 'invented_quote',
                                    'reasoning', 'qualifiers', 'summary', 'unlocated_exclusion'])
def test_backfill_rejects_missing_or_unsupported_checks(runner, defect):
    _, catalog, pages, profile, value = explanation_case(runner)
    record = value['results'][0]
    explanation = record['explanations'][0]
    if defect == 'missing':
        value['results'].pop()
    elif defect == 'duplicate':
        value['results'].append(record)
    elif defect == 'scope':
        explanation['ayahs'].append('2:99')
    elif defect == 'editor':
        explanation['quote'] = 'شرح المحقق'
    elif defect == 'invented_quote':
        explanation['quote'] = 'نص مختلق'
    elif defect == 'unlocated_exclusion':
        record.update(explanations=[], exclusion={'reason': 'nothing'})
    else:
        explanation['review'][defect] = False
    with pytest.raises(ValueError):
        runner.validate_backfill(value, catalog, pages, profile, checked=True)


def quotable_edition():
    return {'allow_author_quotes': True, 'rights_basis': 'Original classical author text',
            'edition_evidence': 'Title page 1', 'author_boundaries': 'Author starts on p. 20'}


@pytest.mark.parametrize('field', ['rights_basis', 'edition_evidence', 'author_boundaries'])
def test_edition_refuses_unreplaced_quotation_evidence(runner, field):
    evidence = quotable_edition()
    evidence[field] = '  replace: supply edition evidence'
    with pytest.raises(ValueError, match='quotation rights basis'):
        runner.require_edition({'explanation_edition': evidence})


def test_scrape_can_populate_edition_evidence_before_extraction(runner, job):
    project, _, config_path, _ = job
    config = runner.load(config_path)
    config['explanation_edition'] = runner.load(SKILL / 'templates/run.json')['explanation_edition']
    write(config_path, config)
    runner.run(config_path, project, stop_after='scrape')
    with pytest.raises(ValueError, match='quotation rights basis'):
        runner.run(config_path, project, stop_after='batches')


@pytest.mark.parametrize('checked', [False, True])
@pytest.mark.parametrize('defect', ['missing result', 'missing exclusion', 'unlocated exclusion', 'outside batch'])
def test_regular_import_reconciles_every_owned_citation(runner, checked, defect):
    _, _, pages, profile, _ = explanation_case(runner)
    value = fragment((41,) if defect == 'outside batch' else (39, 40, 41))
    row = value['entries'][0]
    row['sources'][0]['locator'] = 'p. 10; Shamela 42 pages 39–42'
    cfg = {'input': '42', 'profile': profile, 'explanation_edition': quotable_edition()}
    if checked:
        value['verdict'] = 'checked'
    record = {'entry_id': row['id'], 'source_id': 'book', 'explanations': [],
              'exclusion': {'page': 41, 'reason': 'Author only identifies the wording.'}}
    if defect == 'outside batch':
        value['explanation_evidence'] = [record]
        with pytest.raises(ValueError, match='starts outside'):
            runner.validate_import_explanations(value, cfg, pages, checked=checked)
        return
    if defect == 'missing result':
        with pytest.raises(ValueError, match='Missing .*citation results'):
            runner.validate_import_explanations(value, cfg, pages, checked=checked)
    value['explanation_evidence'] = [record]
    runner.validate_import_explanations(value, cfg, pages, checked=checked)
    if defect == 'missing exclusion':
        del record['exclusion']
        with pytest.raises(ValueError, match='Missing located exclusion'):
            runner.validate_import_explanations(value, cfg, pages, checked=checked)
    if defect == 'unlocated exclusion':
        record['exclusion']['page'] = 38
        with pytest.raises(ValueError, match='Missing located exclusion'):
            runner.validate_import_explanations(value, cfg, pages, checked=checked)


def test_checked_summary_accepts_faithful_wording_and_requires_qualifier_attestation(runner):
    _, catalog, pages, profile, value = explanation_case(runner)
    explanation = value['results'][0]['explanations'][0]
    explanation['summary'] = 'هذا وجه ممكن.'
    runner.validate_backfill(value, catalog, pages, profile, checked=True)
    del explanation['review']['qualifiers']
    with pytest.raises(ValueError, match='qualifier'):
        runner.validate_backfill(value, catalog, pages, profile, checked=True)


@pytest.mark.parametrize(('original', 'corrected'), [
    ('عطف الذبح لأنه أشد عليهم', 'حذف الذبح لأنه أهون عليهم'),
    ('عطف الذبح لأنه أشد عليهم', 'عطف لفظ الذبح لأنه أشد عليهم'),
    ('عطف لفظ الذبح لأنه أشد عليهم', 'عطف الذبح لأنه أشد عليهم'),
    ('عطف الذبح لأنه أشد عليهم', 'ما عطف الذبح لأنه أشد عليهم'),
    ('عطف الذبح لأنه أشد عليهم', 'لم يعطف الذبح لأنه أشد عليهم'),
])
def test_review_evidence_cannot_authorize_an_ocr_rewrite(runner, original, corrected):
    _, catalog, pages, profile, value = explanation_case(runner)
    explanation = value['results'][0]['explanations'][0]
    pages[41]['text'] = original + '\nويحتمل وجهًا'
    explanation.update(quote=corrected, ocr_corrections=[
        {'original': original, 'corrected': corrected, 'page': 41, 'evidence': 'p41 OCR correction'}
    ])
    with pytest.raises(ValueError, match='OCR correction'):
        runner.validate_backfill(value, catalog, pages, profile, checked=True)


VR_TEXT = {
    '2:49': 'يسومونكم سوء العذاب يذبحون أبناءكم ويستحيون نساءكم',
    '5:2': 'يسومونك في سياق آخر',
    '14:6': 'يسومونكم سوء العذاب ويذبحون أبناءكم ويستحيون نساءكم وفي ذلكم بلاء',
}


def test_quran_quote_scan_anchors_runs_and_preserves_canonical_spelling(runner):
    quote = 'أبدل: (يذتحون) من (يسومون) وقرئ «ويذبحون أَبْنَائِكُمْ ويستحيون نسائكم».'
    found = runner.quran_quote_differences(quote, VR_TEXT, ['2:49', '14:6'])
    assert found == [
        ('2:49', 'يذتحون', 'يذبحون'),
        ('14:6', 'أبنائكم', 'أبناءكم'),
        ('14:6', 'نسائكم', 'نساءكم'),
    ]
    clean = '«وَيَذْبَحُونَ أَبْنَاءَكُمْ وَيَسْتَحْيُونَ نِسَاءَكُمْ»'
    assert runner.quran_quote_differences(clean, VR_TEXT, ['14:6']) == []
    unmarked = 'العذاب ويذبحون أبنائكم ويستحيون نسائكم وفي'
    assert runner.quran_quote_differences(unmarked, VR_TEXT, ['14:6']) == found[1:]


def test_quote_scan_reports_located_differences_from_authoring_data(runner, tmp_path, monkeypatch, capsys):
    data = tmp_path / 'data'
    tanzil = tmp_path / 'third_party/tanzil'
    data.mkdir()
    tanzil.mkdir(parents=True)
    (tanzil / 'quran-simple-clean.txt').write_text('2|49|' + VR_TEXT['2:49'])
    row = {'id': 'example', 'members': [{'ayah': '2:49', 'source_ids': ['book']}],
           'explanations': [{'source_id': 'book', 'ayahs': ['2:49'], 'quote': 'أبدل: (يذتحون).'}]}
    (data / '002.json').write_text(json.dumps([row]))
    monkeypatch.setattr(sys, 'argv', ['run_import.py', str(tmp_path), '--scan-quotes'])
    runner.main()
    result = json.loads(capsys.readouterr().out)
    assert result == {'quotes': 1, 'differences': [
        {'entry_id': 'example', 'source_id': 'book', 'explanation': 0, 'ayah': '2:49',
         'actual': 'يذتحون', 'expected': 'يذبحون'},
    ]}


@pytest.mark.parametrize('corrected', ['يسمجونكم', 'يسومونك', 'يسومونكم'])
def test_ocr_correction_inside_ayah_requires_tanzil_spelling(runner, corrected):
    _, catalog, pages, profile, value = explanation_case(runner)
    explanation = value['results'][0]['explanations'][0]
    catalog[0]['ayahs'] = explanation['ayahs'] = ['2:49', '5:2']
    pages[41]['text'] = 'قال تعالى «بسومونكم سوء العذاب»\nويحتمل وجهًا'
    explanation.update(quote=f'قال تعالى «{corrected} سوء العذاب»', ocr_corrections=[
        {'original': 'بسومونكم', 'corrected': corrected, 'page': 41, 'evidence': 'Shamela p41, Tanzil 2:49'}
    ])
    if corrected == 'يسومونكم':
        runner.validate_backfill(value, catalog, pages, profile, checked=True, ayah_text=VR_TEXT)
    else:
        with pytest.raises(ValueError, match='OCR correction'):
            runner.validate_backfill(value, catalog, pages, profile, checked=True, ayah_text=VR_TEXT)


@pytest.mark.parametrize('defect', [None, 'unrecorded', 'wrong original', 'wrong page', 'wrong correction', 'no evidence'])
def test_ocr_correction_is_anchored_to_the_source_page(runner, defect):
    _, catalog, pages, profile, value = explanation_case(runner)
    explanation = value['results'][0]['explanations'][0]
    catalog[0]['ayahs'] = explanation['ayahs'] = ['2:49']
    pages[40]['text'] = 'قال تعالى «بسومونكم سوء العذاب»'
    pages[41]['text'] = 'بسومونكم سوء العذاب، أي كذا.\n' + pages[41]['text']
    explanation.update(quote='قال تعالى «يسومونكم سوء العذاب» بسومونكم سوء العذاب، أي كذا.',
                       summary='أي كذا.', pages=[40, 41])
    correction = {'original': 'بسومونكم', 'corrected': 'يسومونكم', 'page': 40,
                  'evidence': 'Shamela p. 40, checked against the quoted verse.'}
    if defect == 'wrong original':
        correction['original'] = 'أمر آخر'
    if defect == 'wrong page':
        correction['page'] = 41
    if defect == 'wrong correction':
        correction['corrected'] = 'نص مختلق'
    if defect == 'no evidence':
        correction['evidence'] = ''
    if defect != 'unrecorded':
        explanation['ocr_corrections'] = [correction]
    if defect:
        with pytest.raises(ValueError):
            runner.validate_backfill(value, catalog, pages, profile, checked=True, ayah_text=VR_TEXT)
        return
    accepted = runner.validate_backfill(value, catalog, pages, profile, checked=True, ayah_text=VR_TEXT)
    assert accepted[0][1]['quote'] == explanation['quote']
    assert 'ocr_corrections' not in accepted[0][1]


def test_explanation_can_continue_past_the_pinned_citation_end(runner):
    _, catalog, pages, profile, value = explanation_case(runner)
    catalog[0]['spans'] = [(39, 40)]
    explanation = value['results'][0]['explanations'][0]
    with pytest.raises(ValueError, match='pinned citation'):
        runner.validate_backfill(value, catalog, pages, profile, checked=True)
    explanation['continuation'] = {'citation_end': 40, 'evidence': 'The answer starts on the next page.'}
    assert runner.validate_backfill(value, catalog, pages, profile, checked=True)[0][1]['quote'] == 'ويحتمل وجهًا'
    explanation['continuation']['citation_end'] = 39
    with pytest.raises(ValueError, match='pinned citation'):
        runner.validate_backfill(value, catalog, pages, profile, checked=True)


@pytest.mark.parametrize('later_heading', ['١١٩ - قَوْله', 'مسألة ١١٩:', 'المسألة 119'])
def test_continuation_is_limited_to_the_same_item(runner, later_heading):
    _, catalog, pages, profile, value = explanation_case(runner)
    catalog[0].update(spans=[(39, 39)], locator='item 118; Shamela 42 page 39')
    explanation = value['results'][0]['explanations'][0]
    pages[39]['text'] = '١١٨ - قَوْله {إِن رَبك لسريع الْعقَاب وَإنَّهُ لغَفُور'
    pages[40]['text'] = f'رَحِيم}} لِأَن مَا فِي هَذِه السُّورَة وَقع بعد قَوْله\n\n{later_heading} تعليل المسألة التالية'
    explanation.update(quote='لِأَن مَا فِي هَذِه السُّورَة وَقع بعد قَوْله', pages=[40, 40],
                       continuation={'citation_end': 39, 'evidence': 'Item 118 ends at the top of p40'})
    runner.validate_backfill(value, catalog, pages, profile, checked=True)
    for quote in ('تعليل المسألة التالية', f'بعد قَوْله {later_heading}'):
        explanation['quote'] = quote
        with pytest.raises(ValueError, match='cited author text'):
            runner.validate_backfill(value, catalog, pages, profile, checked=True)


def test_continuation_cannot_hide_a_later_page_in_the_declared_span(runner):
    _, catalog, pages, profile, value = explanation_case(runner)
    catalog[0]['spans'] = [(39, 39)]
    explanation = value['results'][0]['explanations'][0]
    explanation.update(pages=[40, 41], continuation={'citation_end': 39, 'evidence': 'p40–41'})
    with pytest.raises(ValueError, match='Continuation'):
        runner.validate_backfill(value, catalog, pages, profile, checked=True)


def test_next_item_on_the_end_page_precludes_continuation(runner):
    _, catalog, pages, profile, value = explanation_case(runner)
    catalog[0].update(spans=[(39, 39)], locator='item 118; Shamela 42 page 39')
    pages[39]['text'] = '١١٨ - الجواب الأول\n١١٩ - الجواب الثاني'
    pages[40]['text'] = 'تعليل المسألة التالية'
    value['results'][0]['explanations'][0].update(
        quote='تعليل المسألة التالية', pages=[40, 40],
        continuation={'citation_end': 39, 'evidence': 'p40'},
    )
    with pytest.raises(ValueError, match='Continuation'):
        runner.validate_backfill(value, catalog, pages, profile, checked=True)


def test_backfill_assembly_refuses_partial_or_changed_book_runs(runner, tmp_path):
    run = tmp_path / 'book'
    run.mkdir()
    manifest = {'dataset_base_sha': 'pinned', 'book_id': 42, 'config': {
        'mode': 'explanations-backfill', 'version': 10}}
    write(run / 'manifest.json', manifest)
    with pytest.raises(ValueError, match='not a complete'):
        runner.read_backfill_overlays({42: run}, 'pinned', 10)
    path = run / 'backfill.json'
    write(path, [['book-first', {'source_id': 'milak'}]])
    manifest.update(completed_stages=['build'], backfill_sha256=runner.digest(path.read_bytes()))
    write(run / 'manifest.json', manifest)
    assert runner.read_backfill_overlays({42: run}, 'pinned', 10) == [
        ['book-first', {'source_id': 'milak'}]]
    write(path, [])
    with pytest.raises(ValueError, match='bytes changed'):
        runner.read_backfill_overlays({42: run}, 'pinned', 10)
