#!/usr/bin/env python3
"""Durable, resumable import staging. Publication is a separate reviewed operation."""
import argparse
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
from urllib.parse import urlsplit

SKILL = Path(__file__).resolve().parents[1]
PROJECT = SKILL.parents[2]


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def encoded(value):
    return (json.dumps(value, ensure_ascii=False, sort_keys=True, indent=2) + '\n').encode()


def save(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + '.tmp')
    with temporary.open('wb') as stream:
        stream.write(encoded(value))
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
    if (type(last) is not int or last < 1 or report.get('book_id') != expected
            or report.get('failures') != {} or report.get('gaps') != []
            or report.get('empty_pages') != [] or report.get('page_count') != last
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
        if (not isinstance(page.get('entry_ids'), list) or not isinstance(page.get('skips'), list)
                or not (page['entry_ids'] or page['skips'])
                or any(not s.get('locator') or not s.get('reason') for s in page['skips'])):
            raise ValueError('Every page needs entries or located/explained skips')
        cited.extend(page['entry_ids'])
    if len(set(ids)) != len(ids) or sorted(cited) != sorted(ids):
        raise ValueError('Coverage must account for each unique entry exactly once')
    if checked:
        reviews = value.get('review', [])
        if (value.get('verdict') != 'checked' or not isinstance(reviews, list)
                or sorted(r.get('entry_id', '') for r in reviews) != sorted(ids)
                or any(not r.get('result') for r in reviews)):
            raise ValueError('Independent check must review every surviving entry')


def combine(baseline, fragments, source, ref):
    rows = [e for path in sorted(baseline.glob('*.json')) for e in load(path)]
    seen = {e['id'] for e in rows}
    for path in fragments:
        value = load(path)
        owned = [p['page_id'] for p in value.get('coverage', [])]
        validate_fragment(value, owned, source, ref, checked=True)
        for entry in value['entries']:
            if entry['id'] in seen:
                raise ValueError(f'Baseline edit or duplicate imported id refused: {entry["id"]}')
            seen.add(entry['id'])
            rows.append(entry)
    return rows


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
        if not re.fullmatch(r'[a-z][a-z0-9-]*', cfg[key]):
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
    repo = Path(cfg['dataset_repo']).expanduser().resolve()
    base = git(repo, 'rev-parse', 'HEAD')
    if git(repo, 'status', '--porcelain'):
        raise ValueError('Dataset repository must be clean; use an isolated clean checkout')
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
    manifest['book_id'] = pinned_book
    manifest['completed_stages'] = []
    manifest['config'] = cfg
    manifest['config_sha256'] = digest(encoded(cfg))
    manifest['runner_sha256'] = digest(Path(__file__).read_bytes())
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
    dataset = cfg.get('dataset_command', [sys.executable, str(repo / 'tools/dataset.py')])
    for command in (scraper, codex, dataset):
        if not isinstance(command, list) or not command or any(not isinstance(a, str) or not a for a in command):
            raise ValueError('Commands must be nonempty argv arrays')
    def attempt(key, fingerprint, command, cwd, log, prompt=None):
        token = key + ':' + fingerprint
        count = manifest['attempts'].get(token, 0)
        if count >= 2:
            raise RuntimeError(f'Two attempts exhausted for {key}; inspect {log}, resolve cause in a new run')
        manifest['attempts'][token] = count + 1
        save(manifest_path, manifest)
        pid = execute(command, cwd, log, prompt)
        manifest['attempts'].pop(token, None)
        return pid
    scrape_cmd = [*scraper, str(book), str(directory / 'book')]
    manifest['scrape_command'] = command_identity(scraper)
    attempt('scrape', digest(encoded(manifest['scrape_command'])), scrape_cmd, project, directory / 'scrape.log')
    pages = read_book(directory / 'book', book)
    manifest['book_hashes'] = hashes(directory / 'book')
    manifest['completed_stages'] = ['scrape']
    save(manifest_path, manifest)
    if stop_after == 'scrape':
        return directory
    common = {'book': str(directory / 'book'), 'book_id': book, 'snapshot': str(snapshot),
              'slug': cfg['slug'], 'ref': cfg['ref'], 'words': cfg.get('words')}
    dependencies = {'book': manifest['book_hashes'], 'snapshot': manifest['snapshot_hashes'],
                    'runner': manifest['runner_sha256'], 'codex': command_identity(codex)}
    if cfg.get('words'):
        dependencies['words'] = digest(Path(cfg['words']).expanduser().read_bytes())
        common['words'] = str(Path(cfg['words']).expanduser().resolve())
    fragments = []
    active = {}
    for start in range(1, len(pages) + 1, size):
        end = min(start + size - 1, len(pages))
        number = str((start - 1) // size + 1)
        folder = directory / 'batches' / number
        folder.mkdir(parents=True, exist_ok=True)
        state = manifest['batches'].setdefault(number, {})
        active[number] = state
        for stage, default_model in (('extract', 'gpt-6-astra'), ('check', 'gpt-6.1-sol')):
            output = folder / ('fragment.json' if stage == 'extract' else 'checked.json')
            prompt_path = folder / f'{stage}.prompt.txt'
            model, effort = cfg.get(stage + '_model', default_model), cfg.get(stage + '_effort', 'medium')
            context = dict(common, stage=stage, **{'from': start, 'to': end}, output=str(output),
                           extracted=str(folder / 'fragment.json'))
            template = (SKILL / 'templates' / f'{stage}.tmpl').read_text()
            if stage == 'check':
                template += (SKILL / 'templates/extract.tmpl').read_text()
            prompt = 'IMPORT_CONTEXT=' + json.dumps(context, ensure_ascii=False) + '\n' + template
            fingerprint = digest(encoded({'inputs': dependencies, 'prompt': prompt, 'model': model, 'effort': effort,
                                          'extracted': digest((folder / 'fragment.json').read_bytes()) if stage == 'check' else None}))
            previous = state.get(stage, {})
            if (previous.get('fingerprint') == fingerprint and output.is_file()
                    and previous.get('output_sha256') == digest(output.read_bytes())
                    and prompt_path.is_file()
                    and previous.get('prompt_sha256') == digest(prompt_path.read_bytes())):
                validate_fragment(load(output), range(start, end + 1), cfg['slug'], cfg['ref'], stage == 'check')
                continue
            state.pop(stage, None)
            if stage == 'extract':
                state.pop('check', None)
            save(manifest_path, manifest)  # invalidate BEFORE a process can fail or be interrupted
            output.unlink(missing_ok=True)
            prompt_path.write_text(prompt)
            command = [*codex, 'exec', '-C', str(snapshot), '--skip-git-repo-check', '--sandbox', 'workspace-write',
                       '--add-dir', str(folder), '-m', model, '-c', f'model_reasoning_effort={json.dumps(effort)}',
                       '-o', str(folder / f'{stage}.out'), '-']
            pid = attempt(number + '-' + stage, fingerprint, command, snapshot, folder / f'{stage}.log', prompt)
            intact()
            validate_fragment(load(output), range(start, end + 1), cfg['slug'], cfg['ref'], stage == 'check')
            state[stage] = {'fingerprint': fingerprint, 'model': model, 'effort': effort, 'pid': pid,
                            'coverage': [start, end], 'prompt_sha256': digest(prompt.encode()),
                            'output_sha256': digest(output.read_bytes())}
            save(manifest_path, manifest)
        fragments.append(folder / 'checked.json')
    manifest['batches'] = active
    manifest['completed_stages'].append('batches')
    save(manifest_path, manifest)
    if stop_after == 'batches':
        return directory
    intact()
    rows = combine(snapshot / 'data', fragments, cfg['slug'], cfg['ref'])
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
        save(staging / name, sorted(entries, key=lambda e: e['id']))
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
    parser.add_argument('--stop-after', choices=['scrape', 'batches', 'build'], default='build')
    args = parser.parse_args()
    try:
        directory = run(args.config, stop_after=args.stop_after)
        print(f'Staged run: {directory}; review manifest.json and merge-report.json. Publication pending review gate.')
    except (ValueError, KeyError, TypeError, OSError, RuntimeError, subprocess.CalledProcessError) as error:
        parser.exit(1, f'Import stopped: {error}\n')


if __name__ == '__main__':
    main()
