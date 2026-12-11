import argparse
import concurrent.futures
import http.client
import json
import re
import sys
import threading
import time
from html.parser import HTMLParser
from pathlib import Path


connections = threading.local()


class PageParser(HTMLParser):
    void_tags = {"area", "base", "br", "col", "embed", "hr", "img", "input", "link", "meta", "param", "source", "track", "wbr"}
    block_tags = {"p", "div", "section", "li", "blockquote", "h1", "h2", "h3", "h4", "tr"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.depth = 0
        self.nass_depth = None
        self.skip_depth = None
        self.metadata = {}
        self.parts = []
        self.title = []
        self.in_title = False
        self.nass_count = 0

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag not in self.void_tags:
            self.depth += 1
        if tag == "title":
            self.in_title = True
        if tag == "div" and "nass" in attrs.get("class", "").split():
            self.nass_count += 1
            self.nass_depth = self.depth
            self.metadata = attrs
        if self.nass_depth is not None:
            if self.skip_depth is None and (tag in {"script", "style", "button"} or "btn_tag" in attrs.get("class", "").split()):
                self.skip_depth = self.depth
            if self.skip_depth is None and tag in self.block_tags | {"br", "hr"}:
                self.parts.append("\n\n")

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        if tag not in self.void_tags:
            self.handle_endtag(tag)

    def handle_endtag(self, tag):
        if tag in self.void_tags:
            return
        if tag == "title":
            self.in_title = False
        if self.nass_depth is not None:
            if self.skip_depth is None and tag in self.block_tags:
                self.parts.append("\n\n")
            if self.depth == self.skip_depth:
                self.skip_depth = None
            if self.depth == self.nass_depth:
                self.nass_depth = None
        self.depth -= 1

    def handle_data(self, data):
        if self.in_title:
            self.title.append(data)
        if self.nass_depth is not None and self.skip_depth is None:
            self.parts.append(data)


def parse_page(data, page_id):
    parser = PageParser()
    parser.feed(data.decode("utf-8-sig"))
    if parser.nass_count != 1 or parser.metadata.get("data-page-id") != str(page_id):
        raise ValueError(f"Missing, duplicate, or mismatched nass for page {page_id}")
    paragraphs = [re.sub(r"\s+", " ", part).strip() for part in re.split(r"\n\s*\n", "".join(parser.parts))]
    text = "\n\n".join(part for part in paragraphs if part)
    title = "".join(parser.title).strip()
    title = re.sub(r"\s*-\s*المكتبة الشاملة\s*$", "", title)
    title = re.sub(r"^.*?كتاب\s+.*?\s+-\s+", "", title)
    chapter = title.split(" - ", 1)[-1] if "كتاب" not in "".join(parser.title) else title
    page_num = parser.metadata.get("data-page-num", "")
    if not text or not chapter or not page_num:
        raise ValueError(f"Empty text or metadata for page {page_id}")
    return {"page_id": page_id, "page_num": page_num, "chapter": chapter, "text": text}


def atomic_write(path, data):
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_bytes(data)
    temporary.replace(path)


def fetch_page(book_id, raw_dir, page_id):
    path = raw_dir / f"{page_id}.html"
    if path.exists():
        data = path.read_bytes()
        try:
            return parse_page(data, page_id), data
        except (ValueError, UnicodeError):
            pass
    for attempt in range(6):
        try:
            if not getattr(connections, "connection", None):
                connections.connection = http.client.HTTPSConnection("shamela.ws", timeout=90)
            connection = connections.connection
            connection.request("GET", f"/book/{book_id}/{page_id}", headers={"User-Agent": "Mozilla/5.0", "Accept": "text/html"})
            response = connection.getresponse()
            data = response.read()
            atomic_write(path, data)
            if response.status != 200:
                raise ValueError(f"HTTP {response.status}")
            page = parse_page(data, page_id)
            time.sleep(0.5)
            return page, data
        except (OSError, ValueError, UnicodeError, http.client.HTTPException) as error:
            if getattr(connections, "connection", None):
                connections.connection.close()
                connections.connection = None
            if attempt == 5:
                raise RuntimeError(f"Page {page_id}: {error}") from error
            delay = min(60, 2 ** (attempt + 1))
            print(f"Retry page {page_id} in {delay}s: {error}", file=sys.stderr, flush=True)
            time.sleep(delay)


def main():
    parser = argparse.ArgumentParser(description="Download Shamela pages as inert HTML and searchable UTF-8 text.")
    parser.add_argument("book_id", type=int)
    parser.add_argument("out_dir", type=Path)
    args = parser.parse_args()
    if args.book_id < 1:
        parser.error("book_id must be positive")
    raw_dir = args.out_dir / "raw"
    raw_dir.mkdir(parents=True, exist_ok=True)
    first, data = fetch_page(args.book_id, raw_dir, 1)
    links = re.findall(rf"/book/{args.book_id}/(\d+)", data.decode("utf-8"))
    last_id = max(map(int, links))
    print(f"Book {args.book_id}: pages 1..{last_id}", flush=True)
    pages = {1: first}
    failures = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as executor:
        futures = {executor.submit(fetch_page, args.book_id, raw_dir, page_id): page_id for page_id in range(2, last_id + 1)}
        for future in concurrent.futures.as_completed(futures):
            page_id = futures[future]
            try:
                page, _ = future.result()
                pages[page_id] = page
            except Exception as error:
                failures[str(page_id)] = str(error)
                print(str(error), file=sys.stderr, flush=True)
            if (len(pages) + len(failures)) % 20 == 0:
                print(f"Processed {len(pages) + len(failures)}/{last_id}; failures={len(failures)}", flush=True)
    ordered = [pages[page_id] for page_id in sorted(pages)]
    atomic_write(args.out_dir / "pages.jsonl", "".join(json.dumps(page, ensure_ascii=False) + "\n" for page in ordered).encode("utf-8"))
    atomic_write(args.out_dir / "book.txt", "\n\n".join(f"=== [{page['page_num']}] {page['chapter']} ===\n\n{page['text']}" for page in ordered).encode("utf-8") + b"\n")
    report = {"book_id": args.book_id, "last_page_id": last_id, "page_count": len(pages), "empty_pages": [p["page_id"] for p in ordered if not p["text"].strip()], "gaps": sorted(set(range(1, last_id + 1)) - pages.keys()), "failures": failures}
    atomic_write(args.out_dir / "report.json", (json.dumps(report, ensure_ascii=False, indent=2) + "\n").encode("utf-8"))
    print(json.dumps(report, ensure_ascii=False), flush=True)
    return 1 if failures or report["gaps"] else 0


if __name__ == "__main__":
    sys.exit(main())
