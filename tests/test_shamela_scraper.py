import importlib.util
from pathlib import Path
import pytest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('shamela_scraper', ROOT / 'scripts/scrape_shamela_book.py')
scraper = importlib.util.module_from_spec(spec)
spec.loader.exec_module(scraper)


def html(book=42, page=1, volume=''):
    return (f'<title>Chapter - المكتبة الشاملة</title><link rel="canonical" href="https://shamela.ws/book/{book}/{page}">'
            f'<div class="nass" data-page-id="{page}" data-page-num="7" {volume}>Text</div>').encode()


def test_legacy_cache_reparses_offline_and_checks_book(tmp_path, monkeypatch):
    (tmp_path / '1.html').write_bytes(html())
    monkeypatch.setattr(scraper.http.client, 'HTTPSConnection', lambda *a, **k: pytest.fail('network used'))
    page, _ = scraper.fetch_page(42, tmp_path, 1)
    assert page['volume'] is None
    assert page['book_id'] == 42
    with pytest.raises(ValueError, match='identity'):
        scraper.fetch_page(99, tmp_path, 1)


def test_explicit_volume_and_wrong_page():
    assert scraper.parse_page(html(volume='data-volume="2"'), 1, 42)['volume'] == '2'
    with pytest.raises(ValueError): scraper.parse_page(html(page=2), 1, 42)


def test_terminal_requires_last_link_and_no_next():
    first = html() + b'<a aria-label="last" href="/book/42/2">Last</a>'
    last = html(page=2) + b'<button disabled aria-label="next">Next</button>'
    assert scraper.terminal_evidence(first, last, 42, 2)['page_id'] == 2
    with pytest.raises(ValueError): scraper.terminal_evidence(first, last + b'<a rel="next" href="/book/42/3">Next</a>', 42, 2)
    with pytest.raises(ValueError): scraper.terminal_evidence(html(), last, 42, 2)
    with pytest.raises(ValueError): scraper.terminal_evidence(first, b'Gateway failed', 42, 2)


@pytest.mark.parametrize('slug,book,last', [('durrat-al-tanzil',1340,1361),
    ('burhan-karmani',3580,196), ('milak-al-tawil',1419,513)])
def test_existing_legacy_books_load_offline(slug, book, last, monkeypatch):
    raw = ROOT / 'assets-src/books' / slug / 'raw'
    if not raw.exists(): pytest.skip('Private legacy raw cache not installed')
    monkeypatch.setattr(scraper.http.client, 'HTTPSConnection', lambda *a, **k: pytest.fail('network used'))
    first, first_raw = scraper.fetch_page(book, raw, 1)
    terminal, terminal_raw = scraper.fetch_page(book, raw, last)
    assert first['book_id'] == terminal['book_id'] == book
    assert first['volume'] is None
    assert scraper.terminal_evidence(first_raw, terminal_raw, book, last)['next_disabled']
