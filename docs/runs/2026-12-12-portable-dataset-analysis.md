# Portable mutashabihat dataset: analysis

## Ask

> since our dataset depends on qul, what is the famous way to do things. can we make another version
> of that dataset with way useable to any one, and in future when we add new books we add it to both?
> ... yes tanzil text, but make sure that I want this repo to be clear for anyone to use it

Scope: the dataset repo only (`/home/ahmadjz/Documents/quran-mutashabihat`). One feature: a portable
export built from the same `data/` as the app file, plus the docs that make the repo clear for anyone.
Excluded: app changes, server/VPS publishing of the portable files, an HTML viewer.

## Baseline

- quran-mutashabihat: branch `main`, base `5c0faa0717139367e0c5a7071e5176dbfbab10e7`, clean.
- grey-mushaf (rulings only): branch `main`, `d09f0b2`. Dirty files not ours, left alone:
  `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`,
  `.claude/skills/quran-quick/references/analyse.md`, `docs/runs/2026-12-12-clear-marks-analysis.md`,
  `docs/runs/2026-12-12-clear-marks-run-log.md`, `pic/` (another session's clear-marks work).

## Analysts

- Astra · gpt-6-astra medium · 01a2663a-31cb-7441-9a7a-74f87676b450
- Sol · gpt-6.1-sol medium · 01a2696e-c56a-7eb1-91fc-9c4cbfee51dc
- Claude Opus 5.5 medium (verification), session id unknown.

## Verified findings

- `ranges`/`diff` are 1-based word numbers from `words.word` (`tools/dataset.py:35-47`), the same
  `surah:ayah:word` numbering as QUL/Quran.com/Corpus; ayah-number rows are dropped, never renumbered.
- **Tanzil Uthmani v1.1 aligns 1:1 with the dataset's cells** (Claude's check,
  per-ayah token count + word-number comparison against `imlaei-simple.db`): across all 6,236 ayahs, after (a) dropping the
  4-token basmala Tanzil prefixes to ayah 1 of every surah except 1 and 9, and (b) dropping standalone
  sign tokens (ۖ ۗ ۘ ۙ ۚ ۛ ۜ ۞ ۩), token index == cell number, contiguous 1..n. Single exception:
  37:130 «إِلْ يَاسِينَ» is 2 Tanzil tokens, 1 cell. Uthmani writes vocatives (يَـٰٓأَيُّهَا) as one
  token, matching cells like `يا ايها`.
- Tanzil Simple Clean has one token per whitespace-split cell word (after basmala), so it is used only
  as a whole-ayah plain-text column, never for positions.
- Tanzil licence (file trailer, CC BY 3.0): verbatim only, credit + link to tanzil.net, keep the notice
  in copies and reproduce it in derived files. Download used:
  `https://tanzil.net/pub/download/index.php?marks=true&sajdah=true&rub=true&tatweel=true&quranType=<uthmani|simple-clean>&outType=txt-2&agree=true`.
- App contract: `tools/dataset.py:141-148` emits schema 1 / `qul-v4-hafs`; consumer
  `Quran/app/lib/mutashabihat.dart:43-47,81-82,113-140,264-274` must see identical bytes for the same
  entries/version.
- `.gitignore` ignores `dist/`; `tools/publish.py:26-48` knows only the app pair.
- 701 verified entries, 2,152 members, 1,549 with `diff`.

## Rejected / adjusted claims

- Both analysts expected a hard, fail-closed alignment project and possibly a public crosswalk derived
  from QUL. Rejected: the 1:1 rule plus one listed exception is the whole crosswalk, derivable from
  Tanzil alone. Keep the exhaustive test anyway.
- "Similar words = ranges − diff" is wrong (both agreed): `ranges` = passage membership; absent `diff`
  = no differing-word claim.

## Uncertainties

- Full Quran.com API parity not fetched; claim only "same numbering as QUL / Quran.com word
  `position`" after a sampled check, or phrase as QUL-compatible.
- Tanzil bytes may change in future updates; pin SHA-256 and fail the build on mismatch.

## Rulings

R199–R200 (portable copy with Tanzil text; repo clear for anyone), R202–R204 (export/ folder + GitHub
release assets; Uthmani + plain column; CSV row shape) in `docs/rulings.md`.

## Claude defaults

- Commit the two Tanzil files untouched under `third_party/tanzil/` with their notice, source URL,
  options and SHA-256; README states Tanzil text is CC BY 3.0, not CC0.
- No bracketed ayah copy (R204): Tanzil forbids changing the text.
- Portable JSON has its own schema id; shares the release number with the app file.
- Marked words are given as word numbers plus the exact Tanzil token text, never by rewriting the ayah.
- The build validates positions against Tanzil, so outsiders need no QUL table; the QUL check stays as
  an optional maintainer cross-check.
- Add `CITATION.cff` and a data dictionary (`docs/format.md` or in README).

## Plan sketch

1. `third_party/tanzil/` with `quran-uthmani.txt`, `quran-simple-clean.txt`, `README.md`
   (source, options, hashes, licence).
2. `tools/tanzil.py`: load, verify hash, strip basmala/standalone signs, map cells → tokens with the
   37:130 exception; exhaustive test over 6,236 ayahs.
3. `tools/dataset.py build` additionally writes `export/mutashabihat.json` (portable),
   `export/mutashabihat.csv` (UTF-8 with BOM, columns: entry_id, kind, ayah, ayah_text_uthmani,
   ayah_text_plain, similar_words (word numbers + text), differing_words, sources, note) and
   `export/LICENSE-TANZIL.txt`. App `dist/` output byte-identical.
4. Validation works with Tanzil only; `--words` QUL becomes optional cross-check.
5. Tests: every entry/member present in both outputs, ids/sources equal, candidates excluded, deterministic
   bytes, CSV round-trip, 37:130 and basmala cases, app artifact unchanged vs release 6.
6. README: downloads first (export/ folder + releases), Arabic-friendly example row, Excel opening
   tip, licence split; MAINTAINING: build/release steps incl. attaching export files to a GitHub release.
7. Release 7: build, commit export/, publish app file as usual, create GitHub release v7 with assets.

## Route, size, proofs

- Route: sensitive (committed third-party licensed text; app artifact must not change).
- Size: ~8–12 files in the dataset repo; no app change.
- Proofs: alignment test green for all ayahs; app `dist/mutashabihat.json` for release 6 inputs
  byte-identical; export reproducible from a clean clone without the QUL DB; CSV opens in LibreOffice
  with Arabic intact; release 7 live and GitHub release has both export files.

## Delivery

Mode: codex-only (owner prefers Codex). Next action: `/quran-quick --codex-only --from-analysis
docs/runs/2026-12-12-portable-dataset-analysis.md`, run here (owner confirmed 2026-12-12).
