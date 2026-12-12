# surah-list-bar run log

Mode codex-only · analysis docs/runs/2026-12-12-surah-list-bar-analysis.md (analysis base 3ed9a26)
Run base bb00b9a (main). Remote ahmadjz/grey-mushaf.
Dirty, not ours: .claude/skills/quran-quick/SKILL.md, references/modes.md, references/analyse.md, scripts/post_telegram.py (staged), tests/fake_telegram_transport.py (staged), tests/test_telegram_release.py (staged), docs/runs/2026-12-12-merge-overlaps-*, docs/runs/2026-12-12-telegram-apk-*, pic/.
Drift since analysis base: clear-marks landed (main.dart +309/-, reveal_store.dart, reader ⋮ shortened, controls moved to Settings); line refs in main.dart to re-check. navigation_screen.dart unchanged.

## Step 0 baseline — done

## Step 1
Problem: surah list bar per R205–R206 (no back arrow; book «الصفحة الأخيرة», search, ⋮ with flagged pages/wird/quick jump/Settings).
Rulings: R205–R207 settled (commit 54dd827). Claude's defaults: Settings from list redraws it; book = pop to live reader.
Surfaces: app/lib/navigation_screen.dart, app/lib/main.dart, tests.
Proof: see analysis "Acceptance proofs".
Sessions: route routine (navigation only, nothing on the sensitive list) · writer Sol high `01a269e8-ead8-76e2-8bdc-86410767cce8` (favicon thread, reused) · pre-check Astra medium (fresh) · reviewers Astra medium + Sol medium (fresh), cross-verified · gate Sonnet high.

Next action: writer gap check + plan.

## Step 1 — done
Writer thread rotated: 01a269e8 locked by another session → new Sol high `01a26a03-fde7-7eb3-be54-39dc8b923285`.
Design (verified at HEAD b14c98a): hybrid — typed list result for page targets + terminal menu actions; callbacks for search and Settings (they stay above the list). `automaticallyImplyLeading: false` (navigation_screen.dart:132). Book pops null; `_goTo(null)` keeps reader as-is (main.dart:558). Shared menu definitions extracted from reader ⋮ (main.dart:2288), filtered per surface. Search split from `_openSearch` (main.dart:634), returns full target incl. ayah; cancel keeps list. Settings (main.dart:1137) notifies a route-local theme rebuild while open (list captured Theme at main.dart:620). Wird/jump via existing handlers 662/721; R149 via `_goTo`. Bars: route-current logic main.dart:296.
Open decisions: none. Wrong premises: search/Settings can't "close list then navigate"; stale line refs (fixed above).
Next action: Astra pre-check (fresh thread).

## Step 3 pre-check — done
Astra `01a26a0e-74f6-7f60-9935-3b5962a7ea8a`: P2 main.dart:443 `_openFlagged` early-return when already flagged. Claude's default (consistent with 2026-12-06 fixed-membership default): picking flagged pages from the list while in flagged mode resumes the current session unchanged; pinned by test.

## Step 4 implement — done
Writer commit d355668 (bb00b9a..d355668). New app/lib/reader_menu.dart (shared menu entries).
- analyze exit 0, no issues (docs/runs/shots/surah-list-analyze-capture.log)
- flutter test exit 0, 560 passed (surah-list-full-test.log); red-first logs surah-list-{red,bars-red,flagged-red}.log
- Android integration exit 0, 13 passed (surah-list-android-2.log): book/back, search/cancel, R149, flagged resume, theme, layout
- screenshots docs/runs/shots/surah-list-direct-{portrait,landscape}-preview.png
- not run: web browser back (no browser surface for writer; temp web fixture failed to compile)
Writer thread at SOFT (128k) after Step 4 → rotate before fixes.
Next action: Astra + Sol medium review, cross-verify.

## Step 5 review — done
Astra `01a26a0e…` + Sol medium `01a26a26-986b-71d1-8757-a22f0da0faa9`; both ran analyze ok + 560 tests; Android proof stalled for both (from code only); web back not run (no browser surface). No app behaviour defect.
Agreed after cross-verify:
- F1 LOW (Astra MEDIUM) integration_test/surah_list_bar_proof_test.dart:14 `converted` persists; landscape capture throws.
- F2 LOW proof_test.dart:39 replacing reportData drops screenshots.
- F3 gap: wird shading on system back untested (surah_list_bar_test.dart:287).
- F4 gap: fresh flagged entry via list ⋮ untested (surah_list_bar_test.dart:124,210).
Disputed: none.
Next action: rotate writer (SOFT) and fix F1–F4.

## Step 7 fix — done
Writer Sol high `01a26a2a-ce6a-7392-a650-a5a19cc0c215` (handoff from 01a26a03 at SOFT). Commit b946c0a (proof test + surah_list_bar_test only).
- red exit 1 (3 expected failures); analyze exit 0; flutter test exit 0, 562 passed (docs/runs/shots/surah-list-fix-*.log)
- Android integration proof re-run: stalled on first layout test, terminated, no report JSON — not a pass (surah-list-fix-android.log)
F1–F4 fixed. Second review not needed (no C/H, no sync/auth/migration/reveal/export, 4 fixed).
Next action: closing gate (Sonnet high) on bb00b9a..b946c0a, own commits d355668 + b946c0a.

## Step 8 closing gate
Gate Sonnet high, bb00b9a..1d42d0f (own commits d355668, b946c0a, 1d42d0f; other sessions' commits in range excluded). Gate test run: 75 passed (surah_list_bar, bars_autohide, flagged_pages).
- G1 MEDIUM proof harness integration_test/surah_list_bar_proof_test.dart: Android re-runs stall at first capture (no timeout); not proven a code bug (writer's d355668 run passed 13/13). Kept as live-proof `not observed`; live layout proven by direct adb captures instead.
- G2 LOW search double-tap pushes two search routes (navigation_screen.dart:51) → fixed 1d42d0f (verified by Claude).
- G3 LOW no-wird list menu untested → test added 1d42d0f.
- G4 LOW saved last page unchanged after book return not asserted → accepted (book never writes it; gate confirmed).
Gate fix gates: analyze exit 0; flutter test exit 0, 564 passed (docs/runs/shots/surah-list-gate-fix-*.log).
Disputed findings: none.

## Proofs
- No back arrow; book/search/⋮; RTL; portrait + landscape fit: seen (docs/runs/shots/surah-list-direct-{portrait,landscape}-preview.png) + widget test surah_list_bar_test.dart:132
- Book/system back keep page/spread/flagged/wird: widget tests; Android 13/13 at d355668 (surah-list-android-2.log)
- Search result closes list / cancel returns; wird, jump, flagged from list incl. R149: widget tests + Android 13/13 at d355668
- Night mode redraw from list; bars fresh 10 s: widget tests
- Android integration re-run after fixes: not observed (harness stalls at capture)
- Web browser back: not observed (no browser surface available to the writer/reviewers)

Gate closed at 1d42d0f (G2, G3 re-read and closed). No VPS change in this task.
Next action: none — pushed.
