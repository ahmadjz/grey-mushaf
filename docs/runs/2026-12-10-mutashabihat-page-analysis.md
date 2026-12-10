# Mutashabihat page in the app — analysis (feature 2 of 2)

## Ask

Same thread as `2026-12-10-mutashabihat-dataset-analysis.md` (verbatim there). This feature: the
in-app «المتشابهات» page and fetching the dataset. Depends on feature 1 (data format + VPS URL).

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, base `3238e3208230bc6204d590d1a04bcfda1a159c8b`
  plus ledger-only commits through f8591e5. Revalidate against HEAD at start (feature 1 may land first).
- Dirty, not ours, exclude: `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`,
  `.claude/skills/quran-quick/references/analyse.md`, `pic/`.

## Analysts

Claude Opus medium (session); Astra medium `01a25f8c-41f5-7192-8fc2-e4830af92509`; Sol medium
`01a25fae-4dde-7f42-90db-b5a3cad2d2ec` (dataset only).

## Verified findings

- Long-press: `app/lib/main.dart:1497` `_start` applies every active tool; with only reveal on and the
  word already black it does nothing — the free gesture R172 uses. Tap: `main.dart:1515` `_tapWord`
  opens the mark box or re-greys; must stay (R3, R48, R167, R168). Gestures wired near `main.dart:1837`.
- Navigation: search returns a `NavTarget` to `_goTo` (`main.dart:624`), which shades the target ayah
  without changing reveals (`main.dart:575`); `quran_index.dart:38` resolves ayah → page. Reuse it.
- Readable ayah text in the app: `search.json` (6,236 ayahs) via `app/lib/quran_index.dart:123` —
  enough to show the whole ayah. Highlighting differing words needs per-cell text or ranges mapped to
  word cells; `scripts/bundle_index.py:80` joins cells, so a cell-preserving form is needed (or ship
  the cell texts of dataset ayahs inside the dataset).
- Sync: `app/lib/sync_local.dart:1` — nothing to sync (R173).

## Rulings

R172 (long-press black word → full page; first long-press still applies a missing mark; filters same
surah / chosen surahs / whole Quran), R173 (nothing saved), R174 (sourced entries only, whole ayah,
differing words highlighted, no all-occurrences list, easiest UX), R176 (download with version check,
bundled copy), R178 (families).

Claude defaults: page opens on «السورة» filter, with «القرآن كله» and «سور مختارة» as three large
buttons; a word with no entries shows «لا توجد متشابهات مسجلة لهذه الكلمة» instead of an empty list;
each result row = surah name + ayah number + whole ayah, differing words in the reveal colour; tapping a
row jumps to that page with the ayah shaded (search behaviour); dataset check at app start and at most
once a day, silent, keeps the last good copy on failure; web and Boox behave the same.

## Plan sketch

Dataset loader (bundled asset + cached download + version compare) → lookup by word location →
page widget with filters → long-press hook in `_start` (only when the press applies nothing) →
navigation via `_goTo`.

Route: **routine** — read-only lookup, no reveal persistence, sync, auth or schema change. Becomes
sensitive if it touches reveal/mark storage or the action queue.

Size: ~6–10 app files + tests; assets pipeline for the bundled copy.

Acceptance proofs: long-press on a black word with only reveal on opens the page; with an unapplied
mark tool the first long-press marks, the second opens; tap behaviour unchanged (R3/R48/R167/R168
tests); filters correct for 16:127 (whole Quran shows 27:70, same surah does not); differing words
highlighted for Yusuf 11/12; offline first run uses the bundled copy; a newer server version replaces
it; zero reveal/mark/sync writes from the page; device proof on phone and Boox.

## Delivery

Mode: codex-only (owner, 2026-12-10). Next: new session after feature 1.
Prompt: `/quran-quick --codex-only --from-analysis docs/runs/2026-12-10-mutashabihat-page-analysis.md mutashabihat page + dataset download`
