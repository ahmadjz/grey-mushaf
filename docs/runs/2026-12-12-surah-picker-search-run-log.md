# surah-picker-search · run log

mode codex-only · route routine (local UI widget, no sync/auth/storage) · writer Sol high · reviewers Astra medium, Sol medium · gate Sonnet high

- base `70d2621` (picker work landed after unrelated `9b9c62f`; review scope `9b9c62f..HEAD -- app/lib/mutashabihat_screen.dart app/test/mutashabihat_test.dart`, other commits in range belong to other sessions)
- dirty at start, not ours: .claude/settings.json, .claude/skills/**, tests/test_import_shamela_book.py, docs/runs/2026-12-12-shamela-*/tutorial-video-*, pic/

## Step 1 · done
- Problem: «سور مختارة» dialog (app/lib/mutashabihat_screen.dart:33) is a 114-row checkbox list with no search.
- Rulings needed: none from owner. Claude's default: field also accepts surah numbers (27 / ٢٧ → النمل).
- Surfaces: _chooseSurahs; reuses surahsNamed + readNumber (app/lib/quran_index.dart:139,147).
- Proof: widget tests (names, digits, zero match, clear, picks across queries, cancel, RTL, keyboard insets portrait+landscape); Android emulator screenshot.
- Sessions: writer Sol high 01a26b12; pre-check + reviewer Astra medium 01a26b14; reviewer Sol medium 01a26b20; gate Sonnet high.

## Step 3 · done
Astra pre-check: 5 items (2 medium, 3 low), all accepted by writer.

## Step 4 · done — 60e840c
- red: docs/runs/shots/surah-picker-red.log (missing field, exit 1)
- flutter analyze ok; flutter test 575 passed
- live: Android emulator, keyboard open, `27` shows only النمل, تم shows 27:70 (docs/runs/shots/surah-picker-filtered-preview.png)

## Step 5 · done
- Sol r1: MEDIUM landscape+keyboard leaves no room for results (screen:47). Astra cross-verify: keep (R4 allows landscape).
- Astra r1: LOW fresh-lookup test does not assert prior picks cleared (R173). Sol cross-verify: keep.

## Step 7 · done — 1983c23
- landscape places search beside results; test at 160 and 112 px above keyboard; reset test added.
- flutter analyze ok; flutter test 576 passed. Second review not needed (1 medium + 1 low).

## Step 8
- gate Sonnet high 9b9c62f..1983c23 (picker files only): analyze ok, mutashabihat_test 74 passed.
  - MEDIUM no large-text-scale landscape test: dropped, no failure reproduced; label ellipsizes, fixed height predates change.
  - LOW marks-only query shows no-match: dropped, practically unreachable.
  - LOW landscape hides title: dropped, deliberate trade-off for keyboard room (R4).
- disputed: none. Physical-device proof: not observed (emulator only).
- next action: none; pushed.
