# Mutashabihat explanations — analysis (2026-12-12)

## Ask (verbatim)

"right now we have extracted some books from shamela, now we have them in our files. now I was thinking of
adding another feature that would help a lot ... I'm thinking of adding the option in page المتشابهات to
explain the difference between those متشابهات and why it says this one and not this one, some thing like
بلاغة and فوائد — why quran used يقتلون in place and يذبحون in another one. if the books I gave you does
have some of those info we can add it to the dataset and also use it in our app and extract some new books
that will make our dataset richer."

Scope: explanations in the dataset and import skill, backfill from the four imported books, app «وجه الاختلاف»
section. Excluded: importing new books (owner picks them one at a time later, each via /import-shamela-book).

Feature boundaries (one handoff each, in order):
1. Dataset + import skill + backfill of the four books (repo `quran-mutashabihat` + `.claude/skills/import-shamela-book/`).
2. App «وجه الاختلاف» section (`app/lib/mutashabihat*.dart`).

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, base `55b150dc51fade768c05c0ff8b224a179320be85`
  (ledger commit `37cf07b` on top).
- Dirty files not ours, excluded: `.claude/settings.json`, `.claude/skills/quran-quick/SKILL.md`,
  `.claude/skills/quran-quick/references/modes.md`, `.claude/skills/quran-quick/references/analyse.md`,
  `app/test/page_slider_test.dart`, `app/lib/main.dart`, `app/lib/page_slider.dart`,
  `docs/runs/2026-12-12-page-slider-*.md`, `pic/` (page-slider work of another session).
- Dataset repo `/home/ahmadjz/Documents/quran-mutashabihat`: clean, v9 (591 entries).

## Analysts

- Astra · gpt-6.3-astra medium · `01a26b83-9a89-7cb2-8e20-c8ce2aa57a38`
- Sol · gpt-6.2-sol medium · `01a26b86-d703-7542-95d6-889994d2e2df`
- Claude session (Opus medium): id unknown.

## Verified findings

- The example family exists: `burhan-baqarah-slaughter-conjunction` (2:49, 7:141, 14:6),
  `quran-mutashabihat/data/002.json:2258`, five citations from four books. Its `note` covers only the واو
  («يناسب البدل ذكر النعمة، والعطف تعداد المحن…»), not the يذبحون/يقتلون choice.
- ملاك التأويل answers the verb question directly: `assets-src/books/milak-al-tawil/book.txt:537`
  (ج١ ص٣٣–٣٥، المسألة ١١; الذبح منبئ عن القتل وصفته … الأعراف بالقتل لأنه أوجز … لأجل التضعيف). Two ملاك
  citations with different scopes (2:49↔7:141 Q1–2, 2:49↔14:6 Q3).
- كشف المعاني covers all three: `assets-src/books/kashf-al-maani/import/release-9/book/book.txt:409-435`
  (ص٩٥–٩٦، مسألة ٢٨); transcription typos at 417, 431.
- البرهان `burhan-karmani/book.txt:107` (ص٧٢ م١٥) and درة `durrat-al-tanzil/book.txt:3165-3185`
  (ج١ ص٢٣٠–٢٣٢) explain the واو only; درة covers 2:49↔14:6 only.
- Coverage (both analysts, matching): Durra cited in 264 entries, Burhan 422, Milak 363, Kashf 286; 588/591
  cite a book; 318 cite 2+; most cited spans contain answer markers (indicator, not a verified count).
- Schema rejects unknown fields (`quran-mutashabihat/schema.json:4-24`); R212 merge remaps source ids and
  unions notes as text (`tools/dataset.py:185-251`); app build/portable export pass entries through
  (`tools/dataset.py:318-339`, `tools/export.py:49-75`); strict `export/schema.json:189-223`.
- App: `app/lib/mutashabihat.dart:150` `places()` flattens by ayah, losing entry identity; screen separates
  origin from list (`app/lib/mutashabihat_screen.dart:164-193`).
- Bundled offline dataset is release 1 (`app/assets/mutashabihat/README.md:1`); explanations reach users by
  the R176 download.
- Durra edition carries «حقوق الطبع محفوظة لجامعة أم القرى» (`durrat-al-tanzil/book.txt:31`): quote the
  author's text only, never the muhaqqiq's footnotes/introduction.
- CSV size gate 512,000 bytes per surah (`tools/export.py:84-87`); `export/csv/002.csv` is 339,262.

## Rejected / disputed

- None between analysts. Both: current `note`/`diff_evidence` unsuitable to show as is.

## Uncertainties and disconfirming checks

- Real count of publishable explanations: sample per book across surahs during the backfill.
- Old app ignoring a new optional field under schema 1: prove with old-reader/new-payload test.
- CSV size after verbatim quotes: may force a separate explanations CSV; check every shard.
- Modern books (R227) in a CC0 dataset: their verbatim words are under copyright; decide per book at import.

## Rulings

R223–R227 (`docs/rulings.md`, commit `37cf07b`).

Claude defaults: `explanations[]` per entry `{source_id, ayahs[], quote, summary}`, scoped to covered ayahs,
remapped through R212 merges and deduped only when identical; backfill keeps entry ids, members, ranges,
highlights; app schema stays 1 if old-reader test passes; quotes drop muhaqqiq footnotes and fix nothing in
the author's text except obvious Shamela OCR typos checked against the page.

## Plan sketch

1. Dataset: add optional `explanations` to authoring schema, validator (source membership, covered ayahs ⊆
   citation's ayahs, non-empty quote and summary), R212 merge, portable schema/format docs, CSV column (or
   separate file if the size gate needs it).
2. Import skill: extract.tmpl asks for the author's answer (quote + covered ayahs + page) and an AI summary;
   check.tmpl verifies quote against page and summary against quote, keeps «ويحتمل» qualifiers; runner
   validates. Backfill run over the four books against v9 entries; release v10 (R226: live after check).
3. App: «وجه الاختلاف» folded section under the top ayah; per book a header with the book name, two
   independently expandable parts «نص المؤلف» and «ملخص بالذكاء الاصطناعي»; separate items per question;
   rows unchanged; nothing saved or synced.

## Route, size, proofs

- Route: sensitive (public CC0 dataset release and the payload older apps download). No sync/accounts.
- Size: two repos; ~5 dataset files, ~4 skill files, 2 app files + tests; regenerated exports; backfill data.
- Proofs: example family shows three distinct explanations with correct scopes (درة not on 7:141, both ملاك
  scopes); repeated merge/backfill stable; old/new app×data compatibility; CSV shards under gate; widget test
  + Android screenshot of collapsed/expanded parts, filters, entry with no explanation, R184/R185.

## Delivery

- Mode: default (sensitive route). Feature 1 first, then feature 2.
- Next action: pending owner's choice of here / new session.
