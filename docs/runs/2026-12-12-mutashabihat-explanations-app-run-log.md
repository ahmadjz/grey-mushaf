# Mutashabihat explanations, feature 2 (app «وجه الاختلاف» section) — run log

- mode: codex-only (flag `--codx-only`, read as `--codex-only`)
- analysis: docs/runs/2026-12-12-mutashabihat-explanations-analysis.md (analysis base 55b150d; drift to HEAD:
  page-slider, tutorial recorder, import-skill files, ledger; no `app/lib/mutashabihat*.dart` change, app
  claims unchanged)
- base: 6c0edee (Quran repo)
- dirty at start, not ours: .claude/settings.json, .claude/skills/quran-quick/SKILL.md,
  .claude/skills/quran-quick/references/modes.md, .claude/skills/quran-quick/references/analyse.md,
  docs/runs/2026-12-12-mutashabihat-explanations-analysis.md,
  docs/runs/2026-12-12-mutashabihat-explanations-run-log.md (feature 1, another session), pic/
- rulings: R223–R225 settled (commit 37cf07b)
- route: routine (app display of downloaded data; nothing saved, synced or migrated)
- owner constraint: no commit touching app/lib/mutashabihat.dart until feature 1's backfill run reaches its
  review step; build the screen against test data with explanations. Feature 1 status at start: Step 4
  backfill running (queue pid 2981662), dataset local commit 0af2c5a, schema `explanations[]`
  {source_id, ayahs, quote, summary}.

## Step 0 baseline — done

Next action: Step 1, writer investigates gaps against the analysis plan.

## Step 1 investigate — done

Writer: writer-sol-high 01a26be8-6754-7a23-bd05-5726884ced78 (gpt-6.2-sol high; 01a26bb3 locked by another
session).

Problem: parse optional `explanations[]` in `MutashabihatData.decode` (app/lib/mutashabihat.dart:67), kept per
entry (places() at :150 flattens identity); select items whose `ayahs` include the top ayah; folded
«وجه الاختلاف» section after the top ayah, before the filter chips (app/lib/mutashabihat_screen.dart:126,193);
one item per explanation record with short book name + covered ayahs + two independent parts «نص المؤلف» /
«ملخص بالذكاء الاصطناعي»; independent of the surah filter; rows unchanged.
Rulings needed: none (R223–R225 settled).
Surfaces: app/lib/mutashabihat.dart (uncommitted until feature 1 review), app/lib/mutashabihat_screen.dart,
app/test/mutashabihat_test.dart.
Proof: red-first parser tests (old payload without field, aliases, single-ayah scopes, many items per book);
widget tests (independent expand, filter change while open, no-explanation entry, R184/R185 rows, book names
only inside section); flutter analyze + test; Android emulator captures collapsed/expanded with filter on,
plus entry without explanations; later: download + cache reopen with the final v10 payload.
Writer premise corrections: `source_id` is entry-local citation id (aliased by R212 merges); payload has only
the full `sources[].ref`, no short title (tools/export.py:84 uses an exporter-only TITLES map).

Claude defaults: no section at all when the top ayah has no explanation; book header is the short title
(«ملاك التأويل») from an app map matching the exporter's titles, falling back to the title part of `ref` for
books the map doesn't know.

Sessions: writer Sol high (above); pre-check Astra medium (fresh); reviewers Astra medium + Sol medium (fresh),
cross-verified; gate Sonnet high (routine).

## Step 2 rulings — done (none needed)

## Step 3 pre-check — done

Astra medium 01a26bea-47bb-7703-af50-7f305f642e68: 1 HIGH (a book's explanation must only cover members that
book cites, e.g. no درة on 7:141; mutashabihat.dart:78–95), 2 MEDIUM (restrict to byWord[location] before
scope check, :152; validate blank/duplicate records, :67), 1 LOW (headings for كشف المعاني and hashed ملاك
aliases). Missing tests: invalid records, same ayah at other word locations, real 2:49 family, folded start +
same-book independence, old/new app × payload. Relayed unverified.
Claude default sent with it: a bad explanation record is dropped on its own, never the whole dataset.

Next action: writer implements against fixtures; gates + emulator proof; mutashabihat.dart stays uncommitted.

## Step 4 implement — done (uncommitted by owner constraint)

- base..head 6c0edee..6c0edee; all feature work uncommitted (screen depends on the reader change):
  app/lib/mutashabihat.dart, app/lib/mutashabihat_screen.dart, app/test/mutashabihat_test.dart; new
  app/test/mutashabihat_explanations_test.dart, app/test/mutashabihat_explanations_fixture.dart,
  app/integration_test/mutashabihat_explanations_proof_test.dart
- red: exit 1, «وجه الاختلاف» missing (docs/runs/shots/explanations-app-red.log)
- flutter analyze: exit 0, no issues (explanations-app-analyze-verified.log)
- flutter test: exit 0, 609 passed (explanations-app-tests-final.log)
- live: emulator-5554 fixture proof 1 passed (explanations-app-android-final.log); captures
  explanations-app-collapsed-raw.png, -expanded-raw.png (filter السورة), -no-explanations-raw.png
- not run: final feature 1 payload (download + cache reopen with v10) — waits for feature 1 review
- pre-check items: all reported folded in, none rejected

Next action: Step 5 reviews (Astra 01a26bea + fresh Sol medium), cross-verify.

## Step 5 review — done

Astra medium 01a26bea + Sol medium 01a26bf6-c49f-7000-9267-f31d27b8d075, cross-verified, all agreed:
r1 0 C / 0 H / 2 M / 2 L
- M mutashabihat.dart:89 title-only ref (no «،») → empty title, explanation dropped
- M no flow test download → SQLite cache reopen → screen opened from the reader
- L no `explanations: null` test
- L mutashabihat.dart:72 extra keys accepted despite schema additionalProperties false
Sol reviewer ran: analyze clean, 609 passed, Android disclosure + legacy checks passed
(docs/runs/shots/explanations-app-review-sol-*.log).

## Step 6 — skipped (codex-only)

## Step 7 fix — done

- 1 fixed (trimmed ref fallback; red docs/runs/shots/explanations-app-fix-red.log)
- 2 fixed: Android test downloads over mocked HTTP, closes/reopens native SQLite cache, opens the section via
  the reader long-press (explanations-app-fix-android-final.log; explanations-app-fix-reader-expanded-raw.png);
  temp mutashabihat.db files + cache rows removed
- 3 fixed (explicit null test)
- 4 disputed: writer keeps accepting extra keys for forward compatibility (test at
  app/test/mutashabihat_explanations_test.dart:214) → closing gate
- flutter analyze no issues; flutter test 612 passed (explanations-app-fix-*.log)
- r2 not needed (no C/H, no sync/auth/migration, ≤4 fixed)
- still uncommitted (owner constraint)

Next action: closing gate (Sonnet high) on uncommitted work; then hold commit + push until feature 1 reaches
its review step; then rewire/prove against the final v10 payload.

## Step 8 closing gate — passed on uncommitted work; commit + push held

- gate sonnet high 6c0edee..6c0edee + uncommitted · dirty 8a77bffb0857 · untracked:
  app/test/mutashabihat_explanations_test.dart, app/test/mutashabihat_explanations_fixture.dart,
  app/integration_test/mutashabihat_explanations_proof_test.dart
- verdict APPROVE: 0 C / 0 H / 0 M; fixed findings 1–3 confirmed; ruling→test map complete, none missing
- disputed 4 (extra keys accepted) → gate KEEP-AS-IS (decoder is lenient elsewhere, dataset enforces the
  schema, rejecting would hide explanations from older apps after an additive field)
- gate LOWs (Claude verified): (a) mutashabihat.dart:89–93 ref «مؤلف،» with an empty title part gives an
  empty title and drops the explanation, should fall back to the trimmed ref — confirmed; (b) alias regex
  `-x`/double-hash suffixes untested; (c) PageStorageKey by index, fine today. Not blocking; fold (a) into
  the wiring pass.
- gate ran: flutter test explanations + mutashabihat tests exit 0, 81 passed
  (docs/runs/shots/explanations-app-gate-tests.log)
- not observed yet: real v10 payload end-to-end (feature 1 backfill still running)

Next action: when feature 1's run log reaches its review step: writer (01a26be8) checks the final payload
shape, fixes LOW (a), re-runs gates + emulator proof with the real payload; gate re-reads changed lines;
then commit the app work, commit this log, push.

## Resumed 2026-12-13

- feature 1 is paused (its log "Paused 2026-12-12 ~23:55"), not at review → commit/push still held
- writer thread 01a26be8 at SOFT (142k) → rotate before the wiring pass
- Claude patched: app/lib/mutashabihat.dart:90–93 - gate LOW (a), empty title part falls back to the trimmed
  ref; red test added (app/test/mutashabihat_explanations_test.dart, exit 1 → docs/runs/shots/
  explanations-app-lowa-red.log); after: targeted tests 82 passed, analyze no issues (explanations-app-lowa-*.log).
  Gate re-reads these lines in the wiring pass.

Next action: when feature 1 reaches review: new writer-sol-high thread (handoff from this log) checks the
final payload, re-runs full gates + emulator proof with the real payload; gate re-reads changed lines; commit
app work + this log; push.

## Wiring pass with live v10 — done (2026-12-13)

- feature 1 closed: dataset v10 live (VPS + GitHub release), schema unchanged
- writer rotated (01a26be8 SOFT) → writer-sol-high 01a270c0-a5e6-75d2-901c-98e26a61b435
- commit 8e850ef "Show mutashabihat explanations" (owner lifted the hold); 6c0edee..8e850ef on top of 7a5f2b6
- v10 decode: 591/591 entries, 2,817/2,817 explanations kept, 0 dropped; all 138 source ids → short titles
  (docs/runs/shots/explanations-app-v10-audit-final.log, -source-coverage.json)
- family: 2:49:9 and 14:6 → البرهان، درة، كشف، ملاك; 7:141 → البرهان، كشف، ملاك (no درة)
- analyze no issues; flutter test 613 passed (explanations-app-v10-analyze.log, -tests.log)
- Android API 37: 2:49:9 opens from reader with v10; 2:286:8 no section (explanations-app-v10-android.log,
  -collapsed-preview.png, -expanded-preview.png)
- NEW: Android SQLite "Row too big to fit into CursorWindow" reopening the 3.7 MB v10 cache
  (explanations-app-v10-cache-red-logcat.log). Writer fixed with chunked reads in
  SqliteMutashabihatCache.read() (app/lib/mutashabihat.dart). Not yet gated.
- LIVE IMPACT (Claude verified at 6c0edee:app/lib/mutashabihat.dart load(): read() failure → `on Object`
  → bundled release 1): every released Android app (≤1.0.15) that downloads v10 falls back to the bundled
  release 1 list on its next launch. Web unaffected (no CursorWindow). Feature 1's old-reader proof ran on
  desktop sqflite, which has no CursorWindow limit.

Next action: owner ruling on the live v10 exposure; then gate (Sonnet high) on 8e850ef new lines + any fix.

## Rulings + gate 2 — done

- R228 (owner): 1.0.16 is a required update (min 1.0.16); committed d99c192
- gate sonnet high 6c0edee..8e850ef (re-read of lines added after gate 1: title fallback + chunked SQLite
  read) → APPROVE, 0 C/H/M; LOWs: proof payload is exactly 4 full chunks (short tail not exercised by the
  fixture, but the live 3,708,078 B v10 reopen on Android ran it: explanations-app-v10-android.log); no ffi
  multi-chunk unit test; Uint8List cast same as before. Not blocking.
- gate ran: 82 passed (docs/runs/shots/explanations-app-gate2-tests.log)

Next action: commit release bump 1.0.16, release_vps.sh --dry-run, then --min 1.0.16 (APK), then web.

## Step 8 release + close — done

- APK 1.0.16 (code 2018) published from 73e5b0f, min_supported 1.0.16 (R228); website + Telegram mirror
  confirmed (docs/runs/shots/release-1.0.16-apk.log)
- web deployed from 73e5b0f, served main.dart.js 30446c3a41efb6df (release-1.0.16-web.log)
- pushed main 73e5b0f (release script)
- not observed: a phone on 1.0.15 showing the required-update screen; a physical device/Boox

Next action: none for this feature.
