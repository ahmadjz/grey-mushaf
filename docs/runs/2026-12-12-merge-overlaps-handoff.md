# Merge overlapping mutashabihat entries + book-import skill: handoff

Ruling: R212 (merge contained entries into the bigger one; keep the longer passage and every highlight;
apply to existing data and every future import). Earlier: R199–R204 (portable export, release 7).

Dataset repo: /home/ahmadjz/Documents/quran-mutashabihat, main, base 8d9ed2c (clean, release 7 live,
GitHub release v7). Build: `tools/dataset.py build --version N` writes dist/ (app) + export/ (commit it).
Publish: `tools/publish.py dist --after-gate`, `tools/check_live.py ... --old-version N-1`, tag vN,
`gh release create vN` with export/mutashabihat.json, mutashabihat.csv, schema.json, LICENSE-TANZIL.txt
(gh upload of the CSV times out on this link: upload it with curl to uploads.github.com).

Counts on 2026-12-12: 701 entries; 0 identical ayah sets; 184 pairs where one entry's ayah set is a
strict subset of another's; 51 pairs sharing >=2 ayahs without containment (not covered by R212: leave,
list them in the report).

Owner-checked examples (R212):
- durra-baqarah-slaughter-conjunction (2:49, 14:6) → burhan-baqarah-slaughter-conjunction (+7:141): same highlights.
- burhan-baqarah-forgiving-lord (2:173, 6:145) → durra-baqarah-necessity-forgiveness (+16:115): Durra's longer passage already covers it.
- durra-baqarah-fathers-found (2:170, 31:21) → burhan-baqarah-fathers-found (+5:104): keep Durra's longer passage from «وَإِذَا قِيلَ لَهُمُ».

Claude defaults (owner cannot see; decided):
- Per shared ayah: ranges = union; diff = union; source_ids / diff_source_ids = union; diff_evidence
  joined per source. Sources deduped by id; same id with a different locator gets a distinct id.
- The bigger entry keeps its id and file; the contained entry's id is removed (the app stores no entry ids
  in user data; checked app/lib/mutashabihat.dart).
- Chains: process smallest first until nothing changes. A contained entry inside two unrelated bigger
  entries merges into each of them.
- Kind mismatch (e.g. continuation vs pair): do not merge; list it in the report.
- Validator: refuse identical ayah sets and same-kind strict subsets, so the repo itself blocks them.
- Each run writes a report: merged ids, kind-mismatch skips, the 51-style partial overlaps.
- Release 8 after the merge.

Second feature: a Claude skill for importing a new Shamela book end to end (scrape with
scripts/scrape_shamela_book.py → batch extract (Astra) → check (Sol) → merge (now including the R212
contained-entry merge) → validate/build → publish + export + GitHub release). Prior recipe and scripts:
assets-src/books/milak-al-tawil/import/ (run_batch.sh, extract.tmpl, check.tmpl, merge.py, snapshot.sh),
memory note mutashabihat-reference-books. The skill should take a Shamela link/id and run Codex for the
heavy steps.
