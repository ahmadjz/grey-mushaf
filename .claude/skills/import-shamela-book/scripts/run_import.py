#!/usr/bin/env python3
import argparse
import copy
import fcntl
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
from urllib.parse import urlsplit

SKILL = Path(__file__).resolve().parents[1]
PROJECT = SKILL.parents[2]
DEFAULT_MODELS = {'extract': 'gpt-6.3-astra', 'check': 'gpt-6.2-sol'}


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def encoded(value, *, sort_keys=True):
    return (json.dumps(value, ensure_ascii=False, sort_keys=sort_keys, indent=2) + '\n').encode()


def save(path, value, *, sort_keys=True):
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + '.tmp')
    with temporary.open('wb') as stream:
        stream.write(encoded(value, sort_keys=sort_keys))
        stream.flush()
        os.fsync(stream.fileno())
    temporary.replace(path)
    fd = os.open(path.parent, os.O_RDONLY | os.O_DIRECTORY)
    try:
        os.fsync(fd)
    finally:
        os.close(fd)


def load(path):
    return json.loads(path.read_text(encoding='utf-8'))


def book_id(value):
    value = str(value)
    if re.fullmatch(r'[1-9][0-9]*', value):
        return int(value)
    url = urlsplit(value)
    match = re.fullmatch(r'/book/([1-9][0-9]*)(?:/[1-9][0-9]*)?/?', url.path)
    if url.scheme == 'https' and url.netloc == 'shamela.ws' and match and not url.query and not url.fragment:
        return int(match[1])
    raise ValueError('Expected positive book id or https://shamela.ws/book/<id>[/<page>]')


def git(repo, *args):
    return subprocess.run(['git', '-C', str(repo), *args], check=True,
                          capture_output=True, text=True).stdout.strip()


def hashes(directory):
    result = {}
    for path in sorted(directory.rglob('*')):
        if path.is_symlink():
            raise ValueError(f'Symlink in run evidence: {path}')
        if path.is_file():
            result[str(path.relative_to(directory))] = digest(path.read_bytes())
    return result


def read_book(directory, expected):
    report = load(directory / 'report.json')
    pages = [json.loads(line) for line in (directory / 'pages.jsonl').read_text().splitlines() if line.strip()]
    last = report.get('last_page_id')
    terminal = report.get('terminal_evidence') or {}
    if (type(last) is not int or last < 1 or report.get('book_id') != expected
            or report.get('failures') != {} or report.get('gaps') != []
            or report.get('empty_pages') != [] or report.get('page_count') != last
            or terminal.get('page_id') != last
            or terminal.get('last_link') != last
            or terminal.get('next_link') is not None or terminal.get('next_disabled') is not True
            or [p.get('page_id') for p in pages] != list(range(1, last + 1))
            or any(not isinstance(p.get('text'), str) or not p['text'].strip()
                   or not p.get('page_num') or not p.get('chapter') for p in pages)
            or not (directory / 'book.txt').is_file()
            or any(not (directory / 'raw' / f'{p["page_id"]}.html').is_file() for p in pages)):
        raise ValueError('Book completeness report/pages/raw evidence is incomplete; stop before extraction')
    return pages


def validate_fragment(value, owned, source, ref, checked=False):
    if not isinstance(value, dict) or not isinstance(value.get('entries'), list) or not isinstance(value.get('coverage'), list):
        raise ValueError('Fragment requires full entries and page coverage, never locator-only corroborations')
    ids = []
    for entry in value['entries']:
        if (not isinstance(entry, dict) or not isinstance(entry.get('id'), str)
                or not entry['id'].startswith(source + '-') or not isinstance(entry.get('members'), list)
                or len(entry['members']) < 2 or not isinstance(entry.get('sources'), list)
                or not entry['sources']):
            raise ValueError('Fragment must contain complete book-derived entries with new prefixed ids')
        if entry.get('kind') not in ('pair', 'family'):
            raise ValueError('This workflow imports pair/family comparisons; record continuations as skips')
        if any(s.get('id') != source or s.get('type') != 'book' or s.get('ref') != ref
               or not isinstance(s.get('locator'), str) or not s['locator'].strip() for s in entry['sources']):
            raise ValueError('Book source identity/citation mismatch')
        for member in entry['members']:
            if (not member.get('ayah') or not member.get('ranges') or member.get('source_ids') != [source]
                    or ('diff' in member and (member.get('diff_source_ids') != [source]
                                             or not member.get('diff_evidence')))):
                raise ValueError('Every corroborating member needs full ranges and explicit book evidence')
        ids.append(entry['id'])
    coverage = value['coverage']
    if [p.get('page_id') for p in coverage] != list(owned):
        raise ValueError('Batch coverage must name every owned page exactly once in order')
    cited = []
    for page in coverage:
        for field in ('entry_ids', 'skips'):
            if not isinstance(page.get(field), list):
                raise ValueError(f"Coverage page {page['page_id']}: {field} must be a list")
        if (not (page['entry_ids'] or page['skips'])
                or any(not s.get('locator') or not s.get('reason') for s in page['skips'])):
            raise ValueError('Every page needs entries or located/explained skips')
        cited.extend(page['entry_ids'])
    if len(set(ids)) != len(ids) or sorted(cited) != sorted(ids):
        raise ValueError('Coverage must account for each unique entry exactly once')
    if checked and any(e.get('status') != 'verified' for e in value['entries']):
        raise ValueError('R215: every surviving checked entry must be verified; skip uncertain claims')
    if checked:
        reviews = value.get('review', [])
        if (value.get('verdict') != 'checked' or not isinstance(reviews, list)
                or sorted(r.get('entry_id', '') for r in reviews) != sorted(ids)
                or any(not r.get('result') for r in reviews)):
            raise ValueError('Independent check must review every surviving entry')


SHAMELA_CITATION = r'Shamela\s+(\d+)\s+pages?\s+(\d+)(?:\s*[-–—]\s*(\d+))?'
SHAMELA_LOCATOR = re.compile(
    rf'\(\s*{SHAMELA_CITATION}(?:\s*[;؛,]\s*{SHAMELA_CITATION})*\s*\)|{SHAMELA_CITATION}',
    re.IGNORECASE)


def deduplicate_locator(locator):
    seen = set()

    def remove_repeated(match):
        found = list(re.finditer(SHAMELA_CITATION, match[0], re.IGNORECASE))
        citations = []
        for citation in found:
            key = citation.groups()
            if key not in seen:
                seen.add(key)
                citations.append(citation[0])
        if not citations:
            return ''
        if len(citations) != len(found):
            return f"({'؛ '.join(citations)})"
        return match[0]

    cleaned = SHAMELA_LOCATOR.sub(remove_repeated, locator)
    if cleaned == locator:
        return locator
    cleaned = re.sub(r'\s+([;؛])', r'\1', cleaned)
    return re.sub(r'\s*[;؛]\s*(?=[;؛]|$)', '', cleaned).strip()


def combine(baseline, fragments, source, ref, id_map=None, *, run_directory=None):
    rows = [e for path in sorted(baseline.glob('*.json')) for e in load(path)]
    baseline_ids = {e['id'] for e in rows}
    imported = {}
    for path in sorted(fragments):
        value = load(path)
        owned = [p['page_id'] for p in value.get('coverage', [])]
        validate_fragment(value, owned, source, ref, checked=True)
        mapping = {}
        for entry in value['entries']:
            if entry['id'] in baseline_ids:
                raise ValueError(f'Baseline edit or id collision refused: {entry["id"]}')
            # Identity excludes model/batch naming. Every distinct contribution survives to
            # the real R212 merger, which resolves equal sets and source aliases.
            payload = copy.deepcopy({k: v for k, v in entry.items() if k != 'id'})
            for citation in payload['sources']:
                citation['locator'] = deduplicate_locator(citation['locator'])
            payload['members'].sort(key=lambda m: tuple(map(int, m['ayah'].split(':'))))
            payload['sources'].sort(key=lambda source: (source['id'], source['ref'], source['locator']))
            identity = source + '-' + digest(encoded(payload))[:32]
            if identity in baseline_ids:
                raise ValueError(f'Baseline edit or id collision refused: {identity}')
            contribution = dict(payload, id=identity)
            if identity in imported and imported[identity] != contribution:
                raise ValueError('Imported identity hash collision')
            imported[identity] = contribution
            mapping[entry['id']] = identity
        if id_map is not None:
            id_map[path.relative_to(run_directory).as_posix()] = mapping
    return rows + [imported[k] for k in sorted(imported)]


def annotate_merge_report(path, id_map):
    report = load(path)
    retired = report.get('removed_to_final', {})
    report['import_evidence'] = {
        fragment: {old: retired.get(new, [new]) for old, new in mapping.items()}
        for fragment, mapping in id_map.items()}
    save(path, report)


def stage_authoring(directory, snapshot, fragments, cfg):
    id_map = {}
    rows = combine(snapshot / 'data', fragments, cfg['slug'], cfg['ref'], id_map=id_map, run_directory=directory)
    save(directory / 'import-id-map.json', id_map)
    save(directory / 'combined.json', rows)
    staging = directory / 'data'
    if staging.exists():
        shutil.rmtree(staging)
    staging.mkdir()
    by_file = {p.name: [] for p in (snapshot / 'data').glob('*.json')}
    for row in rows:
        owner = min(int(m['ayah'].split(':')[0]) for m in row['members'])
        by_file.setdefault(f'{owner:03}.json', []).append(row)
    for name, entries in by_file.items():
        save(staging / name, entries, sort_keys=False)
    return staging, id_map


def validate_profile(profile, pages):
    last = len(pages)
    if (not isinstance(profile, dict) or type(profile.get('author_start')) is not int
            or not 1 <= profile['author_start'] <= last
            or not isinstance(profile.get('discussion'), str) or not profile['discussion'].strip()
            or not isinstance(profile.get('editor_ranges'), list)
            or not isinstance(profile.get('volumes'), list) or not profile['volumes']):
        raise ValueError('Reviewed book profile requires author_start, editor_ranges, volumes and discussion structure')
    for span in profile['editor_ranges']:
        if (not isinstance(span, list) or len(span) != 2 or any(type(n) is not int for n in span)
                or not 1 <= span[0] <= span[1] <= last):
            raise ValueError('Invalid profile editor range')
    expected = 1
    for volume in profile['volumes']:
        if (type(volume.get('from')) is not int or type(volume.get('to')) is not int
                or volume['from'] != expected or not expected <= volume['to'] <= last
                or not isinstance(volume.get('label'), str) or not volume['label'].strip()
                or not isinstance(volume.get('printed_pages'), str) or not volume['printed_pages'].strip()
                or volume.get('evidence') != sorted({expected, volume['to']})):
            raise ValueError('Profile volumes must cover all pages with printed pagination and first/last evidence')
        for page in pages[expected - 1:volume['to']]:
            if page.get('volume') is not None and str(page['volume']) != str(volume['label']):
                raise ValueError('Profile disagrees with raw volume metadata')
        expected = volume['to'] + 1
    if expected != last + 1:
        raise ValueError('Profile volumes do not cover the complete book')


def validate_output(path, owned, cfg, snapshot, log, *, book=None):
    value = load(path)
    validate_fragment(value, owned, cfg['slug'], cfg['ref'], checked=path.name == 'checked.json')
    # Use the pinned real validator/corpus. Relationship merging belongs to consolidation.
    code = ('import json,sys; sys.path.insert(0,sys.argv[1]); import dataset; '
            'v=json.load(open(sys.argv[2])); '
            'corpus=dataset.tanzil.load(); cells=dataset.validation_cells(corpus,sys.argv[3] or None); '
            'dataset._validate_entries(v["entries"],cells,relationships=False); '
            'probe=json.loads(sys.argv[4]); '
            'print(json.dumps([dict(c,text=list(corpus.cells[c["ayah"]][c["word"]])) '
            'for c in probe.get("cells",[])]))')
    result = subprocess.run([sys.executable, '-B', '-c', code, str(snapshot / 'tools'),
                             str(path), cfg.get('words', ''), json.dumps(cfg.get('evidence_probe') or {})], capture_output=True, text=True,
                            env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    with log.open('a') as stream:
        stream.write(result.stdout + result.stderr)
    if result.returncode:
        raise ValueError(f'Fragment schema/cell validation failed; evidence: {log}')
    probe = cfg.get('evidence_probe')
    if probe:
        evidence = value.get('evidence_probe', {})
        pages = [json.loads(line) for line in (book / 'pages.jsonl').read_text().splitlines() if line.strip()]
        expected = {'pages': [dict({k: pages[n - 1].get(k) for k in ('page_id', 'page_num', 'volume', 'chapter')},
                         raw_sha256=digest((book / 'raw' / f'{n}.html').read_bytes())) for n in probe['pages']],
                    'cells': json.loads(result.stdout)}
        if evidence != expected:
            raise ValueError('Pilot evidence_probe must report exact raw-page metadata, raw hashes and cell words')


def validate_recheck(value, previous):
    def highlights(fragment):
        return {(e['id'], m['ayah']): {cell for lo, hi in m['diff'] for cell in range(lo, hi + 1)}
                for e in fragment['entries'] for m in e['members'] if 'diff' in m}

    def audit_rows(audit, field, key_fields):
        rows = audit.get(field)
        if not isinstance(rows, list) or any(
                not isinstance(row, dict) or not isinstance(row.get('reason'), str)
                or not row['reason'].strip() for row in rows):
            raise ValueError(f'Recheck requires a reason on every {field} audit row')
        keyed = {tuple(row[field] for field in key_fields): row for row in rows}
        if len(keyed) != len(rows):
            raise ValueError(f'Recheck contains duplicate {field} audit rows')
        return keyed

    audit = value.get('recheck')
    if not isinstance(audit, dict):
        raise ValueError('Recheck requires highlight and skip audit receipts')
    old_highlights, new_highlights = highlights(previous), highlights(value)
    audited = audit_rows(audit, 'highlights', ('entry_id', 'ayah'))
    if audited.keys() != old_highlights.keys():
        raise ValueError('Recheck must account for every previous highlighted member')
    for key, cells in old_highlights.items():
        kept = cells & new_highlights.get(key, set())
        if audited[key].get('kept') != sorted(kept) or audited[key].get('removed') != sorted(cells - kept):
            raise ValueError(f'Recheck must account for every previous highlight cell on {key}')

    previous_skips = {(p['page_id'], index): skip for p in previous['coverage']
                      for index, skip in enumerate(p['skips'], 1)}
    skipped = audit_rows(audit, 'skips', ('page_id', 'index'))
    if skipped.keys() != previous_skips.keys():
        raise ValueError('Recheck must account for every previous skip')
    original_ids = {e['id'] for e in previous['entries']}
    restored_by_page = {p['page_id']: set(p['entry_ids']) - original_ids for p in value['coverage']}
    final_skip_locators = {p['page_id']: {s['locator'].strip() for s in p['skips']}
                           for p in value['coverage']}
    for (page, index), row in skipped.items():
        label = f'Recheck page {page} skip {index}'
        ids = row.get('entry_ids')
        if (not isinstance(ids, list) or any(not isinstance(eid, str) for eid in ids)
                or len(ids) != len(set(ids)) or not set(ids) <= restored_by_page[page]):
            raise ValueError(f'{label} must link to newly restored entries on that page')
        restored = row.get('restored')
        if type(restored) is not bool:
            raise ValueError(f'{label} must declare whether it was restored')
        if restored and not ids:
            raise ValueError(f'{label}: restored skip requires at least one entry')
        if not restored and ids:
            raise ValueError(f'{label}: entry links require a restored skip')
        if restored and previous_skips[page, index]['locator'].strip() in final_skip_locators[page]:
            raise ValueError(f'{label}: restored skip is still in final coverage')


def verify_recheck_inputs(directory, expected):
    actual = hashes(directory)
    if actual != expected:
        changed = sorted(name for name in actual.keys() | expected.keys()
                         if actual.get(name) != expected.get(name))
        raise ValueError(f'Recheck evidence hash mismatch: {changed[0]}')


def prepare_recheck(cfg, directory, manifest, size):
    name = cfg['recheck_from']
    if (not isinstance(name, str) or not re.fullmatch(r'[a-z][a-z0-9-]{0,59}', name)
            or name == directory.name):
        raise ValueError('recheck_from must name a different sibling run')
    source = directory.parent / name
    inputs = directory / 'recheck-inputs'
    if source.resolve() != source or inputs.resolve() != inputs:
        raise ValueError('Symlink in recheck run paths')
    with (source / '.lock').open('rb') as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_SH | fcntl.LOCK_NB)
        except BlockingIOError as error:
            raise ValueError('Recheck source run is active') from error
        raw = (source / 'manifest.json').read_bytes()
        original = json.loads(raw)
        original_cfg = original['config']
        if ('batches' not in original['completed_stages'] or original_cfg.get('recheck_from')
                or original['config_sha256'] != digest(encoded(original_cfg))):
            raise ValueError('Recheck requires a completed, pinned extraction and check run')
        if (original['book_id'] != manifest['book_id']
                or original['dataset_base_sha'] != manifest['dataset_base_sha']
                or original['snapshot_hashes'] != manifest['snapshot_hashes']
                or any(original_cfg.get(k) != cfg.get(k) for k in ('slug', 'ref', 'version', 'profile', 'evidence_probe'))
                or original_cfg.get('batch_size', 40) != size
                or bool(original_cfg.get('words')) != bool(cfg.get('words'))
                or original.get('words_sha256') != manifest['words_sha256']
                or (cfg.get('words') and not original.get('words_sha256'))):
            raise ValueError('Recheck must retain the original edition, profile, batch boundaries, corpus, and dataset base')

        expected = {'book/' + path: sha for path, sha in original['book_hashes'].items()}
        copies = {}
        for number, batch in original['batches'].items():
            if not re.fullmatch(r'[1-9][0-9]*', number):
                raise ValueError('Recheck source contains an invalid batch number')
            for stage, filename, local in (('extract', 'fragment.json', 'fragment.json'),
                                           ('check', 'checked.json', 'previous-checked.json')):
                target = f'batches/{number}/{local}'
                copies[target] = source / f'batches/{number}/{filename}'
                expected[target] = batch[stage]['output_sha256']
        pin = {'source_run': name, 'source_manifest_sha256': digest(raw),
               'source_runner_sha256': original['runner_sha256'], 'inputs': expected}
        if manifest.get('recheck', pin) != pin:
            raise ValueError('Recheck source manifest changed; use a different run')
        if not inputs.exists():
            if (source / 'book').is_symlink():
                raise ValueError('Symlink in recheck source book')
            with tempfile.TemporaryDirectory(dir=directory) as tmp:
                staging = Path(tmp) / 'inputs'
                shutil.copytree(source / 'book', staging / 'book', symlinks=True)
                for target, path in copies.items():
                    if path.resolve() != path:
                        raise ValueError('Symlink in recheck source batch')
                    dest = staging / target
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    shutil.copyfile(path, dest)
                verify_recheck_inputs(staging, expected)
                staging.rename(inputs)
        verify_recheck_inputs(inputs, expected)
        pages = read_book(inputs / 'book', manifest['book_id'])
        bounds = [[start, min(start + size - 1, len(pages))] for start in range(1, len(pages) + 1, size)]
        if len(original['batches']) != len(bounds) or any(
                original['batches'].get(str(i), {}).get(stage, {}).get('coverage') != owned
                for i, owned in enumerate(bounds, 1) for stage in DEFAULT_MODELS):
            raise ValueError('Recheck source coverage differs from pinned batch boundaries')
    return pin, pages


def model_plan(cfg):
    stages = ('check',) if 'recheck_from' in cfg else DEFAULT_MODELS
    return {stage: cfg.get(stage + '_model', DEFAULT_MODELS[stage]) for stage in stages}


def preflight(cfg, repo, directory, codex, log=None):
    expected = cfg.get('github_account')
    if not isinstance(expected, str) or not expected.strip():
        raise ValueError('Set the expected github_account before preflight')
    prefix = log.stem if log else 'preflight'
    models = list(model_plan(cfg).values())
    override = cfg.get('preflight_command')
    if override:
        result = subprocess.run(override, cwd=repo, check=True, capture_output=True, text=True)
        evidence = json.loads(result.stdout)
    else:
        login = subprocess.run(['gh', 'api', 'user', '--jq', '.login'], check=True,
                               capture_output=True, text=True).stdout.strip()
        if login != expected:
            raise ValueError(f'GitHub account mismatch: expected {expected}, active {login}')
        for i, model in enumerate(models):
            out = directory / f'{prefix}-model-{i}.out'
            out.unlink(missing_ok=True)
            execute([*codex, 'exec', '-C', str(directory), '--skip-git-repo-check', '--sandbox', 'read-only',
                     '-m', model, '-o', str(out), '-'], directory,
                    directory / f'{prefix}-model-{i}.log', 'Reply with exactly PREFLIGHT_OK. Do not use tools.')
            if out.read_text().strip() != 'PREFLIGHT_OK':
                raise ValueError(f'CLI model did not answer preflight: {model}')
        evidence = {'github_account': login, 'models': models}
    if evidence.get('github_account') != expected or evidence.get('models') != models:
        raise ValueError('Preflight GitHub account or CLI model availability mismatch')
    return evidence


def command_identity(command):
    return {'argv': command, 'scripts': {arg: digest(Path(arg).read_bytes()) for arg in command
                                       if Path(arg).suffix in ('.py', '.sh') and Path(arg).is_file()}}


def execute(command, cwd, log, prompt=None):
    with log.open('wb') as stream:
        process = subprocess.Popen(command, cwd=cwd, stdin=subprocess.PIPE if prompt is not None else subprocess.DEVNULL,
                                   stdout=stream, stderr=subprocess.STDOUT,
                                   env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
        try:
            process.communicate(prompt.encode() if prompt is not None else None)
        except BaseException:
            process.terminate()
            process.wait()
            raise
    if process.returncode:
        raise RuntimeError(f'Command exit {process.returncode}; evidence: {log}')
    return process.pid


def run(config_path, project=PROJECT, stop_after='build'):
    cfg = load(Path(config_path))
    project = Path(project).resolve()
    for key in ('slug', 'run'):
        if not re.fullmatch(r'[a-z][a-z0-9-]{0,59}', cfg[key]):
            raise ValueError(f'Invalid {key}')
    directory = project / 'assets-src/books' / cfg['slug'] / 'import' / cfg['run']
    if directory.resolve() != directory or subprocess.run(
            ['git', '-C', str(project), 'check-ignore', '-q', str(directory / 'manifest.json')]).returncode != 0:
        raise ValueError('Run directory must be gitignored assets-src/books/<slug>/import/<run>')
    directory.mkdir(parents=True, exist_ok=True)
    with (directory / '.lock').open('w') as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError as error:
            raise ValueError('Run already active') from error
        return pipeline(cfg, project, directory, stop_after)


def pipeline(cfg, project, directory, stop_after):
    cfg = dict(cfg, words=str(Path(cfg['words']).expanduser().resolve()) if cfg.get('words') else '')
    repo = Path(cfg['dataset_repo']).expanduser().resolve()
    base = git(repo, 'rev-parse', 'HEAD')
    if git(repo, 'status', '--porcelain'):
        raise ValueError('Dataset repository must be clean; use an isolated clean checkout')
    expected_base = cfg.get('expected_base', '')
    if not re.fullmatch(r'(?:[0-9a-f]{40}|v[1-9][0-9]*)', expected_base):
        raise ValueError('Pin expected_base to the previous vN tag or full commit SHA')
    if git(repo, 'rev-parse', expected_base + '^{commit}') != base:
        raise ValueError('Dataset base is not the expected tag/SHA')
    if not cfg.get('ref', '').strip() or type(cfg.get('version')) is not int or not 1 <= cfg['version'] <= 2147483647:
        raise ValueError('Explicit edition reference and positive release version required')
    size = cfg.get('batch_size', 40)
    if type(size) is not int or size < 1:
        raise ValueError('batch_size must be positive')
    book = book_id(cfg['input'])
    manifest_path = directory / 'manifest.json'
    manifest = load(manifest_path) if manifest_path.exists() else {
        'schema': 1, 'dataset_base_sha': base, 'book_id': book,
        'batches': {}, 'attempts': {}, 'completed_stages': []}
    if manifest['dataset_base_sha'] != base:
        raise ValueError('Dataset base changed; create a new run instead of reusing checks')
    pinned_book = manifest.get('book_id')
    if pinned_book is None:
        pinned_book = book_id(manifest['config']['input'])
    if pinned_book != book:
        raise ValueError('Book id changed; create a new run instead of reusing scraped pages')
    if 'config' in manifest and manifest['config'].get('recheck_from') != cfg.get('recheck_from'):
        raise ValueError('Recheck source changed; use a different run')
    recheck = 'recheck_from' in cfg
    manifest['book_id'] = pinned_book
    manifest['completed_stages'] = []
    manifest['config'] = cfg
    manifest['config_sha256'] = digest(encoded(cfg))
    manifest['runner_sha256'] = digest(Path(__file__).read_bytes())
    manifest['words_sha256'] = digest(Path(cfg['words']).read_bytes()) if cfg['words'] else None
    manifest.pop('artifacts', None)
    save(manifest_path, manifest)
    snapshot = directory / 'snapshot'
    if 'snapshot_hashes' not in manifest:
        archive = directory / 'snapshot.tar'
        subprocess.run(['git', '-C', str(repo), 'archive', '--format=tar', f'--output={archive}', base], check=True)
        if snapshot.exists():
            shutil.rmtree(snapshot)
        snapshot.mkdir()
        with tarfile.open(archive) as source:
            if any(not (m.isfile() or m.isdir()) for m in source.getmembers()):
                raise ValueError('Dataset snapshot contains links or special files')
            source.extractall(snapshot, filter='data')
        manifest['snapshot_hashes'] = hashes(snapshot)
        save(manifest_path, manifest)
    def intact():
        if git(repo, 'rev-parse', 'HEAD') != base or git(repo, 'status', '--porcelain'):
            raise ValueError('Dataset base/worktree changed during the run; stop before combining evidence')
        if hashes(snapshot) != manifest['snapshot_hashes']:
            raise ValueError('Immutable dataset snapshot changed; restore it or start a new run')
    intact()
    scraper = cfg.get('scrape_command', [sys.executable, str(project / 'scripts/scrape_shamela_book.py')])
    codex = cfg.get('codex_command', ['codex'])
    dataset = cfg.get('dataset_command', [sys.executable, str(snapshot / 'tools/dataset.py')])
    for command in (scraper, codex, dataset, *([cfg['preflight_command']] if 'preflight_command' in cfg else [])):
        if not isinstance(command, list) or not command or any(not isinstance(a, str) or not a for a in command):
            raise ValueError('Commands must be nonempty argv arrays')
    def attempt(key, fingerprint, command, cwd, log, prompt=None, validate=None, output=None):
        token = key + ':' + fingerprint
        count = manifest['attempts'].get(token, 0)
        if count >= 2:
            raise RuntimeError(f'Two attempts exhausted for {key}; inspect {log}, resolve cause in a new run')
        manifest['attempts'][token] = count + 1
        save(manifest_path, manifest)
        serials = manifest.setdefault('attempt_serials', {})
        serials[token] = serials.get(token, 0) + 1
        save(manifest_path, manifest)
        attempt_log = log.with_name(f'{log.stem}.attempt-{serials[token]}.{fingerprint[:16]}.log')
        try:
            pid = execute(command, cwd, attempt_log, prompt)
            if validate:
                validate(attempt_log)
        except BaseException as error:
            with attempt_log.open('a') as stream:
                stream.write(f'\nAttempt failed: {error}\n')
            raise
        else:
            manifest['attempts'].pop(token, None)
            return pid
        finally:
            if output is not None and output.is_file():
                shutil.copyfile(output, attempt_log.with_suffix('.json'))
            if attempt_log.is_file():
                shutil.copyfile(attempt_log, log)
            save(manifest_path, manifest)
    input_directory = directory / 'recheck-inputs' if recheck else directory
    book_directory = input_directory / 'book'
    if recheck:
        manifest['recheck'], pages = prepare_recheck(cfg, directory, manifest, size)
    else:
        scrape_cmd = [*scraper, str(book), str(book_directory)]
        manifest['scrape_command'] = command_identity(scraper)
        attempt('scrape', digest(encoded(manifest['scrape_command'])), scrape_cmd, project, directory / 'scrape.log',
                validate=lambda log: read_book(book_directory, book))
        pages = read_book(book_directory, book)
    manifest['book_hashes'] = hashes(book_directory)
    manifest['completed_stages'] = ['reuse-book' if recheck else 'scrape']
    save(manifest_path, manifest)
    if stop_after == 'scrape':
        return directory
    validate_profile(cfg.get('profile'), pages)
    if stop_after == 'pilot' and not cfg.get('evidence_probe'):
        raise ValueError('Pilot requires evidence_probe page ids and exact cell locations')
    probe = cfg.get('evidence_probe')
    if probe and (not isinstance(probe, dict) or not isinstance(probe.get('pages'), list)
                  or not probe['pages'] or any(type(n) is not int or not 1 <= n <= len(pages) for n in probe['pages'])
                  or not isinstance(probe.get('cells'), list) or not probe['cells']):
        raise ValueError('Invalid evidence_probe page/cell requests')
    notes = cfg.get('recheck_notes', {})
    if recheck and (not isinstance(notes, dict) or set(notes) - {str(p['page_id']) for p in pages}
                    or any(not isinstance(note, str) or not note.strip() for note in notes.values())):
        raise ValueError('recheck_notes must map Shamela page IDs to nonempty notes')
    models = model_plan(cfg)
    preflight_fp = digest(encoded({'base': base, 'models': list(models.values()), 'account': cfg.get('github_account'),
        'command': command_identity(codex), 'override': command_identity(cfg.get('preflight_command', []))}))
    if manifest.get('preflight', {}).get('fingerprint') != preflight_fp:
        evidence = {}
        attempt('preflight', preflight_fp, [sys.executable, '-c', 'pass'], project, directory / 'preflight.log',
                validate=lambda log: evidence.update(preflight(cfg, repo, directory, codex, log)))
        manifest['preflight'] = dict(evidence, fingerprint=preflight_fp)
        save(manifest_path, manifest)
    common = {'profile': cfg['profile'], 'evidence_probe': cfg.get('evidence_probe'), 'book': str(book_directory), 'book_id': book, 'snapshot': str(snapshot),
              'slug': cfg['slug'], 'ref': cfg['ref'], 'words': cfg.get('words')}
    dependencies = {'book': manifest['book_hashes'], 'snapshot': manifest['snapshot_hashes'],
                    'profile': cfg['profile'], 'runner': manifest['runner_sha256'], 'codex': command_identity(codex)}
    if cfg['words']:
        dependencies['words'] = manifest['words_sha256']
    if recheck:
        dependencies['recheck'] = manifest['recheck']
    def validate_batch(output, owned, log, previous_checked):
        validate_output(output, owned, cfg, snapshot, log, book=book_directory)
        intact()
        if recheck:
            verify_recheck_inputs(input_directory, manifest['recheck']['inputs'])
            validate_recheck(load(output), load(previous_checked))
        elif hashes(book_directory) != manifest['book_hashes']:
            raise ValueError('Book evidence changed during model attempt')
        if common['words'] and digest(Path(common['words']).read_bytes()) != dependencies['words']:
            raise ValueError('Word evidence changed during model attempt')
    fragments = []
    active = {}
    for start in range(1, len(pages) + 1, size):
        end = min(start + size - 1, len(pages))
        number = str((start - 1) // size + 1)
        folder = directory / 'batches' / number
        folder.mkdir(parents=True, exist_ok=True)
        state = manifest['batches'].setdefault(number, {})
        active[number] = state
        original_batch = input_directory / 'batches' / number
        extracted = original_batch / 'fragment.json'
        previous_checked = original_batch / 'previous-checked.json'
        for stage, model in models.items():
            output = folder / ('fragment.json' if stage == 'extract' else 'checked.json')
            prompt_path = folder / f'{stage}.prompt.txt'
            effort = cfg.get(stage + '_effort', 'medium')
            context = dict(common, stage=stage, **{'from': start, 'to': end}, output=str(output),
                           extracted=str(extracted))
            if recheck:
                context.update(previous_checked=str(previous_checked),
                               recheck_notes=[notes[str(p)] for p in range(start, end + 1) if str(p) in notes])
            template = (SKILL / 'templates' / f'{stage}.tmpl').read_text()
            if stage == 'check':
                template += (SKILL / 'templates/extract.tmpl').read_text()
            prompt = 'IMPORT_CONTEXT=' + json.dumps(context, ensure_ascii=False) + '\n' + template
            fingerprint = digest(encoded({'inputs': dependencies, 'prompt': prompt, 'model': model, 'effort': effort,
                                          'extracted': digest(extracted.read_bytes()) if stage == 'check' else None}))
            previous = state.get(stage, {})
            if (previous.get('fingerprint') == fingerprint and output.is_file()
                    and previous.get('output_sha256') == digest(output.read_bytes())
                    and prompt_path.is_file()
                    and previous.get('prompt_sha256') == digest(prompt_path.read_bytes())):
                validate_batch(output, range(start, end + 1), folder / f'{stage}.log', previous_checked)
                continue
            state.pop(stage, None)
            if stage == 'extract':
                state.pop('check', None)
            save(manifest_path, manifest)
            output.unlink(missing_ok=True)
            prompt_path.write_text(prompt)
            command = [*codex, 'exec', '-C', str(snapshot), '--skip-git-repo-check', '--sandbox', 'workspace-write',
                       '--add-dir', str(folder), '--add-dir', str(input_directory if recheck else book_directory),
                       *(['--add-dir', str(Path(common['words']).parent)] if common['words'] else []), '-m', model, '-c', f'model_reasoning_effort={json.dumps(effort)}',
                       '-o', str(folder / f'{stage}.out'), '-']
            pid = attempt(number + '-' + stage, fingerprint, command, snapshot, folder / f'{stage}.log', prompt,
                          validate=lambda log: validate_batch(output, range(start, end + 1), log, previous_checked),
                          output=output)
            intact()
            state[stage] = {'fingerprint': fingerprint, 'model': model, 'effort': effort, 'pid': pid,
                            'coverage': [start, end], 'prompt_sha256': digest(prompt.encode()),
                            'output_sha256': digest(output.read_bytes())}
            save(manifest_path, manifest)
        fragments.append(folder / 'checked.json')
        if stop_after == 'pilot':
            manifest['completed_stages'].append('pilot')
            save(manifest_path, manifest)
            return directory
    manifest['batches'] = active
    manifest['completed_stages'].append('batches')
    save(manifest_path, manifest)
    if stop_after == 'batches':
        return directory
    intact()
    staging, id_map = stage_authoring(directory, snapshot, fragments, cfg)
    manifest['completed_stages'].append('combine')
    save(manifest_path, manifest)
    words = ['--words', common['words']] if common['words'] else []
    for stage, extra in (
            ('merge', ['--report', str(directory / 'merge-report.json')]),
            ('validate', []),
            ('build', ['--version', str(cfg['version']), '--output', str(directory / 'dist'),
                       '--export-output', str(directory / 'export')])):
        intact()
        command = [*dataset, stage, '--data', str(staging), *words, *extra]
        fingerprint = digest(encoded({'command': command_identity(command), 'data': hashes(staging)}))
        attempt(stage, fingerprint, command, repo, directory / f'{stage}.log')
        if stage == 'merge':
            annotate_merge_report(directory / 'merge-report.json', id_map)
        manifest['completed_stages'].append(stage)
        save(manifest_path, manifest)
    intact()
    manifest['artifacts'] = {name: hashes(directory / name) for name in ('data', 'dist', 'export')}
    manifest['merge_report_sha256'] = digest((directory / 'merge-report.json').read_bytes())
    save(manifest_path, manifest)
    return directory


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('config', type=Path)
    parser.add_argument('--stop-after', choices=['scrape', 'pilot', 'batches', 'build'], default='build')
    args = parser.parse_args()
    try:
        directory = run(args.config, stop_after=args.stop_after)
        print(f'Staged run: {directory}; review manifest.json and merge-report.json. Publication pending review gate.')
    except (ValueError, KeyError, TypeError, OSError, RuntimeError, subprocess.CalledProcessError) as error:
        parser.exit(1, f'Import stopped: {error}\n')


if __name__ == '__main__':
    main()
