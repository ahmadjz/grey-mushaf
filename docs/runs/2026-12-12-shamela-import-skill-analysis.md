# Shamela import skill: analysis

## Ask

Owner, verbatim: "I made multiple books now and updated how gitworks and stuff likethis. analyse it with
astra and sol if we wanted to make this into skill to extract from shamela and then include it to our dataset"

Scope: harden the existing `/import-shamela-book` skill (`.claude/skills/import-shamela-book/`) and prove it
with one real book end to end through dataset release 9. Excluded: Flutter app, VPS app hooks other than
dataset publish, dataset schema/export format. One feature.

## Baseline

- `/home/ahmadjz/Documents/Quran`, main, analysis base `1bad3f0a8f444d4b8737da48fb9379766a31bbde`.
  Later commits on main: `a7b6773` (R213–R214, unrelated), `644eb3a` (R215–R216 ledger).
  Dirty files not ours, excluded: `.claude/settings.json`, `.claude/skills/quran-quick/SKILL.md`,
  `.claude/skills/quran-quick/references/modes.md` (diff stat 32+/4−, analyse/rulings workflow text),
  untracked `.claude/skills/quran-quick/references/analyse.md`, `pic/`.
- `/home/ahmadjz/Documents/quran-mutashabihat`, main, base `1e8fa9ebc29a75e3c382333ab2fb62de48cbaa29`
  (= tag v8), clean.

## Analysts

- Astra: gpt-6-astra · medium · `01a26972-87ce-7343-8cef-680706eeb6bf` (analyst-astra)
- Sol: gpt-6.1-sol · medium · `01a2696e-c56a-7eb1-91fc-9c4cbfee51dc` (analyst-sol)
- Claude: Opus, verifier only (`--with sol`). Session id unknown.

These threads must not be used for this feature's pre-checks or reviews.

## Verified findings

1. The skill already exists and covers the current workflow: resolve id/edition → scrape + page check →
   Astra extract → Sol check → combine with baseline → shared `tools/dataset.py merge` → validate/build →
   install → review gate → manual release (`SKILL.md:12-42`, `references/run-and-release.md:45-125`).
   Release 6–8 changes (export/, vN tag, 4 release assets, CSV curl fallback, frozen tests, R212 merge,
   CLI model `gpt-5.6-sol` from `cd10e55`) are encoded.
2. Never run on a real book: only `assets-src/books/book/import/offline-real-api` and
   `runner-proof/import/real-api-fixture` exist, both with fake scraper/model transports; merge-overlaps
   run log :49 says live scrape/model batches were unobserved.
3. Not detached: `run_import.py:149-159` waits on subprocesses in the foreground; no setsid/nohup guidance in
   SKILL.md or the reference. A VS Code restart killed the old Burhan run (burhan log :3). Durable resume exists
   (`run_import.py:165-230,283-307`).
4. Retry limit hole: `attempt()` pops the attempt counter after exit 0 (`run_import.py:243`) but output is
   validated later (`:303`); repeated zero-exit invalid output retries without limit, and each retry
   overwrites the stage log (`:150`).
5. Cross-batch same id aborts the run: `combine()` raises on any duplicate id (`run_import.py:137-139`);
   extraction only gets a book prefix (`templates/extract.tmpl:21`). Past imports dropped 4 (Durra) and
   7 (Burhan) cross-batch duplicates. Plausible, not observed.
6. No per-book profile: config (`templates/run.json`) has no author-text start / editor-study range, volume map
   or printed pagination; scraper emits no volume field (`scripts/scrape_shamela_book.py:87`). Milak's old
   template documented these by hand.
7. Publication recovery gap: reference :82 expects live N−1 before publishing; no steps for live = N with
   matching bytes, existing tag, or partially uploaded assets.
8. No preflight for CLI model availability or the active GitHub account (`references/run-and-release.md:91-92`).
9. Scrape end page is inferred from page-1 links (`scrape_shamela_book.py:138-145`); a layout change could give a
   truncated scrape that looks complete.

## Rejected / disputed

- None rejected. Old per-batch worktrees (`milak-al-tawil/import/run_batch.sh`) and the old corroboration merge
  (`merge.py`) are obsolete by design; do not reuse them.

## Uncertainties

- Whether the CLI sandbox (`--sandbox workspace-write --add-dir`) reads raw book evidence correctly: prove in pilot.
- Sequential runtime on a full book: unknown until the pilot.
- Which account authenticates `git push`: check non-secretly in preflight.

## Rulings

- R215 (docs/rulings.md, 644eb3a): every new book goes live `verified` after the independent check, no owner review.
- R216: first real run is «كشف المعاني في المتشابه من المثاني», https://shamela.ws/book/1403, through release 9.
- Settled before: R172–R187, R202–R204, R212.
- Claude defaults: sequential batches (parallel only if too slow); Astra extract / Sol `gpt-5.6-sol` check.

## Plan sketch

1. Detached launcher (setsid nohup, durable stdout + exit status + pid file) and restart steps.
2. Retry limit counts invalid zero-exit output; keep per-attempt logs.
3. Deterministic ids (from first ayah set / discussion locator) or a documented same-id resolution that keeps
   both contributions before shared merge.
4. Book profile step after scrape: editor-study range, author-text start, volume transitions, printed
   pagination, discussion structure; saved in config; extraction uses it; check first/last page + each volume.
5. Preflight: CLI models answer, `gh auth status` account, dataset repo clean at expected tag.
6. Publication recovery matrix in `references/run-and-release.md`.
7. Add R202–R204, R215 to the skill's required rulings.
8. Tests for 2–5 in the runner's existing test setup.
9. Real run on book 1403 → release 9 via the skill alone; record every intervention the skill didn't cover and
   fold fixes back into the skill.

Route: sensitive (release handles a GitHub API token; quran-quick Setup "secrets/API keys"). Size: medium,
about 6–9 files in skill/runner/tests, plus ignored per-book evidence; no dataset schema or app change.

## Acceptance proofs

- Unit/fixture tests: invalid-output retry stops after 2 with both logs; duplicate-id case resolved without
  losing contributions; profile validation; preflight failure messages.
- Interrupted checker resumes without redoing a valid extraction; runner survives the launching shell exiting.
- Book 1403 imported: every page covered, skip inventory, cited edition/page, R212 merges lossless,
  validator clean, tests pass.
- Release 9: tag v9 = reviewed SHA on remote, 4 asset hashes = committed export/, live version.json = 9, v8 still
  downloadable.

## Delivery

- Mode: `--codex-only` (matches prior dataset work).
- Next action: here, `/quran-quick --codex-only --from-analysis docs/runs/2026-12-12-shamela-import-skill-analysis.md`.
