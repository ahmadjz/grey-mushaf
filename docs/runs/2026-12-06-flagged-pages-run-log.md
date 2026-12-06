# flagged-pages run log (2026-12-06)

mode low-claude · base 29f46c0 · dirty files at start: none

## Step 1 — done
- Problem: new reader mode showing only pages with a black word or any mark (R144–R147).
- Rulings needed: start page; what search/jump/surah/bookmark/wird do while in the mode; app restart inside the mode.
- Surfaces: app/lib/main.dart (groups 1477, PageView 1615, _turn 629, _goTo/_groupOf 315/361, ⋮ menu 1743, lastPage 1057/1414), app/lib/mushaf_bundle.dart:88 (loadNear window of 10 consecutive pages — sparse neighbours), app/lib/reveal_store.dart (state/marks maps; no page index), planner.json word index for word→page.
- Proof: widget tests (reveal-only, mark-only, removed mark, grey word with old count, edge-only display, empty, sparse, landscape partner, rotation, fixed list, refresh on reopen); live emulator run of a distant flagged turn + label/exit + screenshot.
- Sessions: route routine (reader UI over existing reveal/mark data; no storage/sync change). Single exploration (established reader pattern, no sync/persistence change). writer Sol medium thread 01a24a61 (new; 01a24a4d at SOFT). pre-check: open-items reply on writer thread. reviewer Sonnet high.
- Claude verified main.dart:1477, 1743, 315; mushaf_bundle.dart:88.

## Step 2 — done
Rulings R148–R150 (owner: 1a 2a 3a).

## Step 3 — done
Rulings sent on writer thread; no open items.

## Step 4 — done
base..head ab1c95e..ac4edf2 (2514594 sparse bundle window · e7a76d2 mode + widget tests · ac4edf2 integration proof + retained-install harness)
- red-first: flagged_pages_test failed on missing menu entry, exit 1
- flutter analyze: exit 0 (docs/runs/shots/flagged-followup-analyze.log)
- flagged widget suite: 14 passed (flagged-followup-widget.log)
- full suite: +319 all passed (flagged-full-test-final.log), before final commit split; not rerun after
- Android write proof: turns 50→300→604, lastPage stayed 22; screenshot docs/runs/shots/flagged-mode-preview.png
- Android separate-process read: PIDs 10408→10549, normal reader at page 22 (flagged-retained-proof-run.log); first attempt failed because flutter drive uninstalled the app (harness, fixed in scripts/flagged_pages_proof.sh)
- proof records removed with flagged-pages-proof.db

## Step 5 — done (Sonnet high, report only)
r1 0/0/1 (C/H/M) + 4 LOW:
1. MEDIUM header without surah/juz after exit to a dropped page — kept, fixed 4076e4a
2. LOW pending/failed saves not counted as flagged — kept, fixed 4076e4a
3. LOW entry captured before awaits (swipe during open) — dropped: narrow window, mode just doesn't open / returns one page off
4. LOW new comment main.dart:1612 — kept, fixed 4076e4a
5. LOW lastPage skip if swipe settles after open — dropped: narrow window
Edge pairs 1|2 and 603|604 lacked tests — added 4076e4a.

## Step 6 — done
Claude read the fix diff; looked at device screenshot: label clipped first text line → sent back, fixed 2d7e917 (reserved 32px row, overlap tests). Flagged word وَلَقَدْ 18:54:1 visible on page 300 (docs/runs/shots/flagged-label-device-preview.png).

## Step 7 — done
Writer thread rotated at SOFT → 01a24a8d. Fix evidence: analyze exit 0; full suite 328 passed (flagged-label-full.log); Android proof exit 0, restart → page 22, records removed (flagged-label-device/records.txt). Second review not needed (no C/H, no sync/persistence, ≤4 fixes).

## Step 8 — done
All Step 1 proofs have evidence. Not observed: Boox.
head 2d7e917, pushed main (see git log).

next action: none; release only when owner asks.
