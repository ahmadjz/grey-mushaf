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


BACKFILL_CITATION = re.compile(SHAMELA_CITATION + r'(?:\s*\(answer through page\s+(\d+)\))?', re.I)
EXPLANATION_CHECKS = ('author_text', 'reasoning', 'qualifiers', 'summary')


def backfill_catalog(entries, book, last_page, *, verified=True):
    catalog = []
    for entry in entries:
        for source in entry['sources']:
            spans = sorted({(int(start), int(through or end or start))
                            for bid, start, end, through in BACKFILL_CITATION.findall(source['locator'])
                            if int(bid) == book})
            if not spans:
                continue
            if (source['type'] != 'book' or any(not 1 <= a <= b <= last_page for a, b in spans)
                    or (verified and entry['status'] != 'verified')):
                raise ValueError(f'Unusable backfill citation: {entry["id"]} / {source["id"]}')
            catalog.append({'entry_id': entry['id'], 'source_id': source['id'],
                            'ayahs': [m['ayah'] for m in entry['members'] if source['id'] in m['source_ids']],
                            'owner': spans[0][0], 'spans': spans, 'locator': source['locator']})
    if not catalog or any(not c['ayahs'] for c in catalog):
        raise ValueError('Backfill requires book citations with pinned member support')
    return sorted(catalog, key=lambda row: (row['owner'], row['entry_id'], row['source_id']))


def citation_key(row):
    return row['entry_id'], row['source_id']


def require_edition(cfg):
    evidence = cfg.get('explanation_edition')
    fields = ('rights_basis', 'edition_evidence', 'author_boundaries')
    if (not isinstance(evidence, dict) or set(evidence) != set(fields) | {'allow_author_quotes'}
            or type(evidence['allow_author_quotes']) is not bool
            or any(not isinstance(evidence[key], str) or not evidence[key].strip()
                   or evidence[key].lstrip().casefold().startswith('replace:') for key in fields)):
        raise ValueError('Record the edition, quotation rights basis and author/editor boundaries before extraction')
    return evidence['allow_author_quotes']


def author_excerpt(page, profile):
    n = page['page_id']
    if n < profile['author_start'] or any(a <= n <= b for a, b in profile['editor_ranges']):
        return ''
    # Shamela separates main text from marked footnotes with a horizontal rule.
    return re.split(r'(?:^|\n)\s*[_ـ=━-]{3,}\s*(?:\n|$)', page['text'], maxsplit=1)[0]


AYAH_MARKS = re.compile(r'[\u064b-\u065f\u0670ـ]')
AYAH_WORD = re.compile(r'[ء-غف-يٱ][ء-غف-يٱ\u064b-\u065f\u0670ـ]*')
AYAH_DELIMITERS = re.compile(r'«([^»]*)»|\{([^}]*)\}|\(([^)]*)\)|"([^"]*)"|“([^”]*)”')
HAMZA_SEATS = str.maketrans('آأإٱؤئ', 'ااااوي')
AYAH_REFERENCE = re.compile(r'(?<!\d)[1-9]\d{0,2}:[1-9]\d{0,2}(?!\d)')
ITEM_HEADING = re.compile(
    r'^[^\S\n]*(?:(?:ال)?مسألة\s*[:：]?\s*(\d+)|(\d+)\s*[-–—.)])', re.M)
ITEM_LOCATOR = re.compile(r'\b(?:item|(?:ال)?مسألة)\s+(\d+)', re.I)


def read_ayah_text(snapshot):
    rows = (snapshot / 'third_party/tanzil/quran-simple-clean.txt').read_text(encoding='utf-8')
    text = {}
    for row in rows.splitlines():
        if row and not row.startswith('#'):
            surah, ayah, verse = row.split('|', 2)
            text[f'{surah}:{ayah}'] = verse
    return text


def near_word(left, right, limit=2):
    if left == right:
        return True
    if not limit or abs(len(left) - len(right)) > limit:
        return False
    mismatch = next((i for i, (a, b) in enumerate(zip(left, right)) if a != b),
                    min(len(left), len(right)))
    left, right = left[mismatch:], right[mismatch:]
    if not left or not right:
        return max(len(left), len(right)) <= limit
    return (near_word(left[1:], right[1:], limit - 1)
            or near_word(left[1:], right, limit - 1)
            or near_word(left, right[1:], limit - 1))


def ayah_words(text):
    return [(word.start(), AYAH_MARKS.sub('', word.group())) for word in AYAH_WORD.finditer(text)]


def aligned_ayah_words(quote, ayah_text, refs, *, for_scan=False):
    best = {}
    marked = [m.span(m.lastindex) for m in AYAH_DELIMITERS.finditer(quote)]
    segments = [(0, len(quote)), *marked]
    word_lists = {ref: [word for _, word in ayah_words(ayah_text[ref])] for ref in dict.fromkeys(refs)
                  if ref in ayah_text}
    for lo, hi in segments:
        positions = ayah_words(quote[lo:hi])
        words = [word.translate(HAMZA_SEATS) for _, word in positions]
        delimited = (lo, hi) in marked
        single = delimited and len(words) == 1 and len(words[0]) >= 6
        if not single and len(words) < (2 if delimited else 3):
            continue
        for ref, spelled in word_lists.items():
            verse = [word.translate(HAMZA_SEATS) for word in spelled]
            for offset in range(1 - len(words), len(verse)):
                run = []
                anchors = 0
                start = max(0, -offset)
                end = min(len(words), len(verse) - offset)
                for i in range(start, end + 1):
                    if i < end and near_word(words[i], verse[i + offset], 1 if single and for_scan else 2):
                        run.append(i)
                        anchors += words[i] == verse[i + offset]
                        continue
                    if ((single and run) or (delimited and anchors >= 1 and len(run) == len(words))
                            or anchors >= 2 and len(run) >= (3 if for_scan else 2)):
                        score = (delimited, anchors, len(run))
                        eligible = run[1:-1] if for_scan and not delimited else run
                        for j in eligible:
                            position = lo + positions[j][0]
                            current, options = best.get(position, ((), set()))
                            option = (ref, spelled[j + offset])
                            if score > current:
                                best[position] = (score, {option})
                            elif score == current:
                                options.add(option)
                    run = []
                    anchors = 0
    return {position: options for position, (_, options) in best.items()}


def quran_quote_differences(quote, ayah_text, refs):
    aligned = aligned_ayah_words(quote, ayah_text, refs, for_scan=True)
    differences = []
    for position, token in ayah_words(quote):
        options = aligned.get(position, set())
        spellings = {word for _, word in options}
        if len(spellings) == 1 and token not in spellings:
            ref, expected = min(options)
            differences.append((ref, token, expected))
    return differences


def scan_quran_quotes(dataset):
    ayah_text = read_ayah_text(dataset)
    result = {'quotes': 0, 'differences': []}
    for path in sorted((dataset / 'data').glob('*.json')):
        for entry in load(path):
            for index, explanation in enumerate(entry.get('explanations', [])):
                result['quotes'] += 1
                source = explanation['source_id']
                refs = [m['ayah'] for m in entry['members'] if source in m['source_ids']]
                for ref, actual, expected in quran_quote_differences(explanation['quote'], ayah_text, refs):
                    result['differences'].append({'entry_id': entry['id'], 'source_id': source,
                                                  'explanation': index, 'ayah': ref,
                                                  'actual': actual, 'expected': expected})
    return result


def continuation_excerpts(ending, following, locator):
    headings = list(ITEM_HEADING.finditer(ending))
    labels = {int(number) for number in ITEM_LOCATOR.findall(locator)}
    cited = [i for i, heading in enumerate(headings) if int(heading.group(1) or heading.group(2)) in labels]
    if cited and cited[-1] != len(headings) - 1:
        raise ValueError('Continuation crosses the next numbered item on the citation end page')
    if headings:
        ending = ending[headings[-1].start():]
    next_item = ITEM_HEADING.search(following)
    return ending, following[:next_item.start()] if next_item else following


def explanation_quote_matches(quote, excerpts, corrections, continuation_page, ayah_text, refs):
    edits = {page: [] for page in excerpts}
    for correction in corrections:
        if (not isinstance(correction, dict) or set(correction) != {'page', 'original', 'corrected', 'evidence'}
                or type(correction['page']) is not int or correction['page'] not in excerpts
                or any(not isinstance(correction[key], str) or not correction[key].strip()
                       for key in ('original', 'corrected', 'evidence'))):
            raise ValueError('OCR correction requires original text, corrected text and page evidence')
        page = correction['page']
        original, corrected = (' '.join(correction[key].split()) for key in ('original', 'corrected'))
        before, after = original.split(), corrected.split()
        if len(before) != len(after) or any(
                not near_word(a, b) for a, b in zip(before, after)):
            raise ValueError('OCR correction must keep the token count and edit each token by at most two characters')
        word_edge = r'[\w\u064b-\u065f\u0670ـ]'
        matches = list(re.finditer(f'(?<!{word_edge}){re.escape(original)}(?!{word_edge})', excerpts[page]))
        if original == corrected or len(matches) != 1:
            raise ValueError('OCR correction must identify a unique original passage on its page')
        edits[page].append((*matches[0].span(), original, corrected, correction['evidence']))
    text = ''
    changed = []
    continuation_start = -1
    for page, excerpt in excerpts.items():
        if page == continuation_page:
            continuation_start = len(text)
        previous_end = 0
        for start, end, original, corrected, evidence in sorted(edits[page]):
            if start < previous_end:
                raise ValueError('OCR corrections cannot overlap')
            text += excerpt[previous_end:start]
            changed.append((len(text), len(text) + len(corrected), original, corrected, evidence))
            text += corrected
            previous_end = end
        text += excerpt[previous_end:] + ' '
    quote = ' '.join(quote.split())
    for match in re.finditer(re.escape(quote), text):
        if match.end() <= continuation_start or any(
                not match.start() <= a <= b <= match.end() for a, b, *_ in changed):
            continue
        for start, end, original, corrected, evidence in changed:
            lo, hi = start - match.start(), end - match.start()
            cited_refs = [ref for ref in AYAH_REFERENCE.findall(evidence) if ref in ayah_text]
            verify_ayah_correction(quote, lo, hi, original, corrected, ayah_text, refs, cited_refs)
        return True
    return False


def verify_ayah_correction(quote, lo, hi, original, corrected, ayah_text, refs, cited_refs):
    before, after = ayah_words(original), ayah_words(corrected)
    if len(before) != len(after):
        raise ValueError('OCR correction must keep the Arabic token count')
    refs = cited_refs or refs
    original_quote = quote[:lo] + original + quote[hi:]
    original_alignment = aligned_ayah_words(original_quote, ayah_text, refs)
    alignment = aligned_ayah_words(quote, ayah_text, refs)
    delimiters = [m.span(m.lastindex) for m in AYAH_DELIMITERS.finditer(quote)]
    for (old_pos, old), (pos, word) in zip(before, after):
        if old == word:
            continue
        options = alignment.get(lo + pos, set())
        in_ayah = cited_refs or options or original_alignment.get(lo + old_pos) or any(
            a <= lo + pos < b for a, b in delimiters)
        if in_ayah and not any(word == expected for _, expected in options):
            raise ValueError('OCR correction in a quoted ayah must match the cited Tanzil text')


def verify_explanation(explanation, citation, pages, profile, checked, ayah_text):
    required = {'ayahs', 'quote', 'summary', 'pages'}
    if checked:
        required.add('review')
    if not isinstance(explanation, dict) or not required <= set(explanation) <= required | {'ocr_corrections', 'continuation'}:
        raise ValueError('Explanation requires ayahs, quote, summary, pages and its independent review when checked')
    scope, span = explanation['ayahs'], explanation['pages']
    if (not isinstance(scope, list) or not scope or not all(isinstance(a, str) for a in scope)
            or len(set(scope)) != len(scope) or not set(scope) <= set(citation['ayahs'])):
        raise ValueError('Explanation scope must match the exact pinned citation')
    if (not isinstance(span, list) or len(span) != 2 or not all(type(p) is int and p in pages for p in span)
            or span[0] > span[1]):
        raise ValueError('Explanation requires ordered Shamela pages from the pinned book')
    continuation_page = None
    if 'continuation' in explanation:
        continuation = explanation['continuation']
        if (not isinstance(continuation, dict) or set(continuation) != {'citation_end', 'evidence'}
                or type(continuation['citation_end']) is not int or not isinstance(continuation['evidence'], str)
                or not continuation['evidence'].strip()
                or not any(b <= span[0] <= span[1] == b + 1 and b == continuation['citation_end']
                           for a, b in citation['spans'])):
            raise ValueError('Continuation needs evidence linking the quote to the end of a pinned citation span')
        continuation_page = continuation['citation_end'] + 1
    elif not any(a <= span[0] <= span[1] <= b for a, b in citation['spans']):
        raise ValueError('Explanation pages must lie in a pinned citation span')
    for field in ('quote', 'summary'):
        if not isinstance(explanation[field], str) or not explanation[field].strip():
            raise ValueError(f'Explanation requires nonblank {field}')
    corrections = explanation.get('ocr_corrections', [])
    if not isinstance(corrections, list) or ('ocr_corrections' in explanation and not corrections):
        raise ValueError('OCR corrections must be a nonempty list when recorded')
    excerpts = {p: author_excerpt(pages[p], profile) for p in range(span[0], span[1] + 1)}
    if continuation_page is not None:
        end = continuation_page - 1
        ending, excerpts[continuation_page] = continuation_excerpts(
            author_excerpt(pages[end], profile), excerpts[continuation_page], citation['locator'])
        if end in excerpts:
            excerpts[end] = ending
    excerpts = {p: ' '.join(text.split()) for p, text in excerpts.items()}
    if not all(excerpts.values()) or not explanation_quote_matches(
            explanation['quote'], excerpts, corrections, continuation_page, ayah_text, citation['ayahs']):
        raise ValueError(f'Quote does not match the cited author text and recorded OCR corrections: {citation_key(citation)}')
    if checked:
        review = explanation['review']
        if (not isinstance(review, dict) or set(review) != set(EXPLANATION_CHECKS) | {'evidence'}
                or any(review[key] is not True for key in EXPLANATION_CHECKS)
                or not isinstance(review['evidence'], str) or not review['evidence'].strip()):
            raise ValueError('Every accepted explanation needs independent author, reasoning, qualifier and summary evidence')
    return {'source_id': citation['source_id'], 'ayahs': sorted(scope, key=lambda a: tuple(map(int, a.split(':')))),
            'quote': explanation['quote'], 'summary': explanation['summary']}


def validate_backfill(value, catalog, pages, profile, *, checked, ayah_text=None):
    fields = {'results', 'evidence_probe'} | ({'verdict'} if checked else set())
    if (not isinstance(value, dict) or set(value) - fields or not isinstance(value.get('results'), list)
            or (checked and value.get('verdict') != 'checked')):
        raise ValueError('Backfill requires citation results and the independent checker verdict')
    ayah_text = ayah_text or {}
    remaining = {citation_key(citation): citation for citation in catalog}
    overlay = []
    for result in value['results']:
        if (not isinstance(result, dict) or set(result) - {'entry_id', 'source_id', 'explanations', 'exclusion'}
                or not all(isinstance(result.get(key), str) for key in ('entry_id', 'source_id'))
                or not isinstance(result.get('explanations'), list)):
            raise ValueError('Invalid backfill citation result')
        key = citation_key(result)
        citation = remaining.pop(key, None)
        if citation is None:
            raise ValueError(f'Unknown, duplicate or out-of-batch citation result: {key}')
        if result['explanations']:
            if 'exclusion' in result:
                raise ValueError('A citation with explanations cannot carry an exclusion')
            items = [verify_explanation(e, citation, pages, profile, checked, ayah_text) for e in result['explanations']]
            if len({encoded(item) for item in items}) != len(items):
                raise ValueError(f'Duplicate explanation: {key}')
            overlay.extend((result['entry_id'], item) for item in items)
        else:
            exclusion = result.get('exclusion')
            if (not isinstance(exclusion, dict) or set(exclusion) != {'page', 'reason'}
                    or type(exclusion['page']) is not int
                    or not any(a <= exclusion['page'] <= b for a, b in citation['spans'])
                    or not isinstance(exclusion['reason'], str) or not exclusion['reason'].strip()):
                raise ValueError(f'Missing located exclusion for citation: {key}')
    if remaining:
        raise ValueError(f'Missing checked citation results: {len(remaining)}; first {next(iter(remaining))}')
    return overlay


def apply_backfill(entries, overlay):
    result = copy.deepcopy(entries)
    by_id = {entry['id']: entry for entry in result}
    for ident, explanation in overlay:
        if ident not in by_id:
            raise ValueError(f'Backfill entry is outside the baseline: {ident}')
        existing = by_id[ident].setdefault('explanations', [])
        if explanation not in existing:
            existing.append(explanation)
    for entry in result:
        if 'explanations' in entry:
            entry['explanations'].sort(key=lambda e: (e['source_id'], e['ayahs'], e['quote'], e['summary']))
    return result


def stage_backfill(directory, snapshot, overlay):
    output = directory / 'data'
    output.mkdir(exist_ok=True)
    for path in sorted((snapshot / 'data').glob('*.json')):
        baseline = load(path)
        ids = {e['id'] for e in baseline}
        entries = apply_backfill(baseline, [(ident, e) for ident, e in overlay if ident in ids])
        if entries == baseline:
            shutil.copyfile(path, output / path.name)
        else:
            save(output / path.name, entries, sort_keys=False)
    return output


def read_backfill_overlays(runs, base, version):
    overlay = []
    for book, directory in sorted(runs.items()):
        manifest = load(directory / 'manifest.json')
        if (manifest.get('dataset_base_sha') != base or manifest.get('book_id') != book
                or manifest.get('config', {}).get('version') != version
                or manifest.get('config', {}).get('mode') != 'explanations-backfill'
                or 'build' not in manifest.get('completed_stages', [])):
            raise ValueError(f'Book {book} is not a complete backfill for the pinned release')
        raw = (directory / 'backfill.json').read_bytes()
        if digest(raw) != manifest.get('backfill_sha256'):
            raise ValueError(f'Book {book} checked backfill bytes changed')
        overlay.extend(json.loads(raw))
    return overlay


def assemble_backfills(config_path, project=PROJECT):
    cfg = load(config_path)
    repo = Path(cfg['dataset_repo']).expanduser().resolve()
    base = git(repo, 'rev-parse', 'HEAD')
    if cfg['expected_base'] != base or git(repo, 'status', '--porcelain'):
        raise ValueError('Assembly requires the clean pinned dataset SHA')
    output = config_path.resolve().parent
    ignored = project / 'assets-src' / 'books'
    runs = {book_id(key): Path(value).resolve() for key, value in cfg['backfill_runs'].items()}
    if not runs or not all(path.is_relative_to(ignored) for path in [output, *runs.values()]):
        raise ValueError('Assembly and book runs must be under ignored assets-src/books')
    with (output / '.assembly.lock').open('w') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        overlay = read_backfill_overlays(runs, base, cfg['version'])
        baseline_ids = {row['id'] for file in (repo / 'data').glob('*.json') for row in load(file)}
        if not overlay or any(ident not in baseline_ids for ident, _ in overlay):
            raise ValueError('Assembly requires checked additions targeting the pinned dataset')
        staging = stage_backfill(output, repo, overlay)
        dataset = [sys.executable, str(repo / 'tools/dataset.py')]
        for stage, extra in (
            ('validate', []),
            ('build', ['--version', str(cfg['version']), '--output', str(output / 'dist'),
                       '--export-output', str(output / 'export')]),
        ):
            if git(repo, 'rev-parse', 'HEAD') != base or git(repo, 'status', '--porcelain'):
                raise ValueError('Dataset changed during assembly')
            execute([*dataset, stage, '--data', str(staging), *extra], repo, output / f'{stage}.log')
        save(output / 'assembly.json', {
            'dataset_base_sha': base, 'version': cfg['version'], 'books': sorted(runs),
            'checked_explanations': len(overlay),
            'artifacts': {name: hashes(output / name) for name in ('data', 'dist', 'export')},
        })
    return output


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


def validate_import_explanations(value, cfg, pages, *, checked, ayah_text=None):
    prepared = {}
    for entry in value['entries']:
        for explanation in entry.get('explanations', []):
            prepared.setdefault((entry['id'], explanation['source_id']), []).append(explanation)
    evidence = value.get('explanation_evidence', [])
    if not value['entries'] and not evidence:
        return
    catalog = (backfill_catalog(value['entries'], book_id(cfg['input']), len(pages), verified=checked)
               if value['entries'] else [])
    expected = {(entry['id'], source['id']) for entry in value['entries'] for source in entry['sources']}
    if {citation_key(c) for c in catalog} != expected:
        raise ValueError('Every imported book citation needs a Shamela page locator')
    owned = {page['page_id'] for page in value['coverage']}
    if any(c['owner'] not in owned for c in catalog):
        raise ValueError('Imported citation starts outside its owned batch')
    result = {'results': evidence}
    if checked:
        result['verdict'] = value['verdict']
    verified = validate_backfill(result, catalog, pages, cfg['profile'], checked=checked, ayah_text=ayah_text)
    if verified and not require_edition(cfg):
        raise ValueError('This edition has no recorded basis for publishing author quotations')
    public = [(ident, e) for (ident, _), items in prepared.items() for e in items]
    if sorted(map(encoded, verified)) != sorted(map(encoded, public)):
        raise ValueError('Public explanations must exactly match their located evidence')


def validate_output(path, owned, cfg, snapshot, log, *, book=None, backfill=None, pages=None):
    value = load(path)
    checked = path.name == 'checked.json'
    ayah_text = read_ayah_text(snapshot) if pages is not None else None
    if backfill is None:
        validate_fragment(value, owned, cfg['slug'], cfg['ref'], checked=checked)
        if pages is not None:
            validate_import_explanations(value, cfg, pages, checked=checked, ayah_text=ayah_text)
    else:
        validate_backfill(value, backfill, pages, cfg['profile'], checked=checked, ayah_text=ayah_text)
    # Use the pinned real validator/corpus. Relationship merging belongs to consolidation.
    code = ('import json,sys; sys.path.insert(0,sys.argv[1]); import dataset; '
            'v=json.load(open(sys.argv[2])); '
            'corpus=dataset.tanzil.load(); cells=dataset.validation_cells(corpus,sys.argv[3] or None); '
            'dataset._validate_entries(v.get("entries",[]),cells,relationships=False); '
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
    backfill = cfg.get('mode') == 'explanations-backfill'
    if cfg.get('mode', 'import') not in ('import', 'explanations-backfill') or (backfill and recheck):
        raise ValueError('Invalid import mode or recheck/backfill combination')
    if stop_after != 'scrape' and (backfill or 'explanation_edition' in cfg):
        allowed = require_edition(cfg)
        if backfill and not allowed:
            raise ValueError('This edition has no recorded basis for publishing author quotations')
    if backfill and cfg.get('backfill_base'):
        original = git(repo, 'rev-parse', cfg['backfill_base'] + ':data')
        if original != git(repo, 'rev-parse', base + ':data'):
            raise ValueError('Dataset authoring rows differ from the requested backfill base')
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
    pages_by_id = {page['page_id']: page for page in pages}
    catalog_by_batch = {}
    if backfill:
        baseline = [entry for path in sorted((snapshot / 'data').glob('*.json')) for entry in load(path)]
        catalog = backfill_catalog(baseline, book, len(pages))
        for citation in catalog:
            start = ((citation['owner'] - 1) // size) * size + 1
            catalog_by_batch.setdefault(start, []).append(citation)
        save(directory / 'citation-catalog.json', catalog)
    starts = list(range(1, len(pages) + 1, size))
    if stop_after == 'pilot' and backfill:
        pilot = cfg.get('pilot_page', catalog[0]['owner'])
        if type(pilot) is not int or not 1 <= pilot <= len(pages):
            raise ValueError('Pilot page is outside the book')
        start = ((pilot - 1) // size) * size + 1
        if start not in catalog_by_batch:
            raise ValueError('Explanation pilot must own at least one pinned citation')
        starts = [start]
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
              'slug': cfg['slug'], 'ref': cfg['ref'], 'words': cfg.get('words'),
              'mode': cfg.get('mode', 'import'), 'explanation_edition': cfg.get('explanation_edition')}

    dependencies = {'book': manifest['book_hashes'], 'snapshot': manifest['snapshot_hashes'],
                    'profile': cfg['profile'], 'runner': manifest['runner_sha256'], 'codex': command_identity(codex)}
    if cfg['words']:
        dependencies['words'] = manifest['words_sha256']
    if recheck:
        dependencies['recheck'] = manifest['recheck']
    def validate_batch(output, owned, log, previous_checked, citations):
        validate_output(output, owned, cfg, snapshot, log, book=book_directory,
                        backfill=citations, pages=pages_by_id)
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
    for start in starts:
        end = min(start + size - 1, len(pages))
        number = str((start - 1) // size + 1)
        citations = catalog_by_batch.get(start, []) if backfill else None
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
            if backfill:
                context['citations'] = citations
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
                validate_batch(output, range(start, end + 1), folder / f'{stage}.log', previous_checked, citations)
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
                          validate=lambda log: validate_batch(output, range(start, end + 1), log, previous_checked, citations),
                          output=output)
            intact()
            state[stage] = {'fingerprint': fingerprint, 'model': model, 'effort': effort, 'pid': pid,
                            'coverage': [start, end], 'prompt_sha256': digest(prompt.encode()),
                            'output_sha256': digest(output.read_bytes())}
            save(manifest_path, manifest)
        fragments.append(folder / 'checked.json')
        if stop_after == 'pilot':
            if backfill and not any(r['explanations'] for r in load(folder / 'checked.json')['results']):
                raise ValueError('Explanation pilot produced no checked explanations; inspect citation outcomes')
            manifest['completed_stages'].append('pilot')
            save(manifest_path, manifest)
            return directory
    manifest['batches'] = active
    manifest['completed_stages'].append('batches')
    save(manifest_path, manifest)
    if stop_after == 'batches':
        return directory
    intact()
    if backfill:
        checked = {'verdict': 'checked', 'results': [r for f in fragments for r in load(f)['results']]}
        overlay = validate_backfill(checked, catalog, pages_by_id, cfg['profile'], checked=True,
                                    ayah_text=read_ayah_text(snapshot))
        if not overlay:
            raise ValueError('No checked explanations for the entire backfill book')
        save(directory / 'backfill.json', overlay)
        manifest['backfill_sha256'] = digest((directory / 'backfill.json').read_bytes())
        staging = stage_backfill(directory, snapshot, overlay)
        id_map = {}
    else:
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
            if backfill:
                for path in sorted((snapshot / 'data').glob('*.json')):
                    before = load(path)
                    after = [{k: v for k, v in e.items() if k != 'explanations'}
                             for e in load(staging / path.name)]
                    if after != [{k: v for k, v in e.items() if k != 'explanations'} for e in before]:
                        raise ValueError(f'Backfill changed the pinned authoring baseline: {path.name}')
            else:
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
    parser.add_argument('config', type=Path, help='Run config, or dataset directory with --scan-quotes')
    parser.add_argument('--stop-after', choices=['scrape', 'pilot', 'batches', 'build'], default='build')
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument('--assemble-backfills', action='store_true')
    mode.add_argument('--scan-quotes', action='store_true')
    args = parser.parse_args()
    try:
        if args.scan_quotes:
            print(encoded(scan_quran_quotes(args.config)).decode(), end='')
            return
        if args.assemble_backfills:
            directory = assemble_backfills(args.config)
        else:
            directory = run(args.config, stop_after=args.stop_after)
        print(f'Staged run: {directory}; review manifest.json and merge-report.json. Publication pending review gate.')
    except (ValueError, KeyError, TypeError, OSError, RuntimeError, subprocess.CalledProcessError) as error:
        parser.exit(1, f'Import stopped: {error}\n')


if __name__ == '__main__':
    main()
