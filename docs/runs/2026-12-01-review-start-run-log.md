# review-start run log (2026-12-01)

mode balanced · route routine (synced plan data gains optional fields; no schema change, no deletion,
no reveals) · writer Sol medium (new thread, writer-sol FULL) · pre-check skipped (routine) ·
reviewer Sonnet high. base c8881d3. Dirty files at start: none.

## Step 1 (done)

Problem: الخطة has no way to set where the next مراجعة portion starts; position is only the last
review log's end (`app/lib/wird_planner.dart:200-215`).

Rulings: R114–R119 from the owner's ask, committed e447f85. Claude's defaults recorded there.

Design:
- Review plan data gains optional `start` (page), `startDate` (local yyyy-mm-dd), `startAt` (UTC ms).
  Plan form (`app/lib/wird_screen.dart:794-848`) adds field `review-start`; when filled, saves the
  three fields; when empty, copies the current plan's start fields forward (R116/R109). Validation:
  page in `rangePages` of the ranges being saved, else "اختر صفحة من نطاق المراجعة". Controller
  cleared after a successful save; hint shows the current position (R118).
- Review day logs (`app/lib/wird_screen.dart:369`) gain `at` (UTC ms). `DayLog` carries `at`.
- A log is "after the start" iff date > startDate, or date == startDate and at > startAt.
- `WirdPlanner.review`: with a start, position = latest after-start review log end, else the portion
  starts at the first plan page >= start (wrapping).
- `WirdPlanner.stats`: cycle `pass` cleared before the first after-start review log (R117); pages
  reviewed, weekly bars, streak and this-week untouched (R115).
- `validWird` (`app/lib/wird_data.dart:27`): optional start fields validated together; `at` optional
  int. Server hook already accepts extra keys; not redeployed.
- Screen parses start from plan row (`app/lib/wird_screen.dart:135`) and `at` from log rows (:150).

Surfaces: wird_planner.dart, wird_data.dart, wird_screen.dart, tests in app/test.

Proof:
- P1 planner unit: ranges 1–404 + 515–537, 10/day, start 201 → 201–210; same-day log after start →
  next day 211–220; same-day log before start → still 201; plan edit without start keeps position;
  cycle from 201 completes after 200; stats pages reviewed 0 after only the start.
- P2 form: invalid start shows the error; field empty after save; re-save keeps position.
- P3 sync: start fields survive the store/sync round trip (existing wird_sync_test pattern).
- P4 emulator: owner scenario (201–210, 0 pages reviewed, log → tomorrow 211–220).
- P5 release arm64 APK → grey-mushaf.apk.

Sessions: writer Sol medium (thread below) · reviewer Sonnet high (Agent).

Writer thread: 01a23066-accb-72c1-a655-4f797a46184b (Sol medium).

## Step 4 (done) — e447f85..e9e419e

- P1 planner: wird_planner_test start/after-start/correction/plan-edit/cycle/zero-activity passed.
- P2 form: bad start error, cleared field + hint, empty re-save keeps start — wird_screen_test passed.
- P3 sync: wird_sync_test round-trip + 4 emulator SQLite store tests passed (exit 0).
- P4 emulator-5554 Medium_Phone API 37, injected clock: 201–210, 0 pages/no logs, next day 211–220
  (review-start-proof.json, docs/runs/shots/review-start-tomorrow-preview.png).
- Gate: flutter analyze clean; heavy flutter test 258 passed, exit 0.
Evidence: docs/runs/shots/review-start-evidence.txt.

## Step 5–7 review-start (done)

Sonnet high r1: 0 C / 0 H / 2 M / 5 L.
- M1 hint ignores today's log (wird_screen.dart:665): kept, fixed d72756d (hint 206 after 201–205).
- M2 no whole-flow proof: dropped, P4 emulator integration ran (evidence above).
- L7 30 s delay + debugPrint in proof test: fixed d72756d.
- L3 carried start not re-checked vs edited ranges, L4 device clocks, L5 null start rejects record,
  L6 no wrap test with start: accepted (R114 validates only a typed start; Claude's default covers clocks).
r2 not needed (no C/H, fixes outside sync/auth/migration).

## Follow-up hide-unset (same session, rulings R120–R125, ff9ce37)

Route routine (UI visibility only). Writer same Sol thread. Reviewer Sonnet high.
- Part A d72756d: analyze clean; 259 tests passed; emulator proof 7 s, 3 assertions passed.
- Part B 86555f4: red 3 failing tests; analyze clean; heavy flutter test 263 passed; emulator
  (PID 7813) assertions: review-only Today one card (1–10), Stats no memorization figures, saving
  memorization shows all three Today cards and its Stats without reopening.
- Not observed: screenshots for Part B (driver export failed; assertions passed).
Evidence: docs/runs/shots/review-fixes-hide-unset-evidence.log.

Sonnet high r1 (ff9ce37..86555f4): 0 C / 0 H / 1 M / 3 L.
- M1 untested "ranges filled, number blank": downgraded to LOW; validator at wird_screen.dart:813
  runs whenever ranges are filled, so the save is blocked (code correct, test gap only).
- L2 clearing a section's ranges does not remove that saved plan: accepted, out of scope; told owner.
- L3 no widget test for start-day pre-start hint; L4 review() runs twice per load: accepted.
r2 not needed.

## Close

Release arm64 APK from 86555f4 (exit 0, 92.7 MB) copied to grey-mushaf.apk; not installed.
Not observed: Boox, owner's phone, two-device live sync of start fields (store/sync tests only).

Next action: owner installs grey-mushaf.apk; decide whether a plan section should be removable.
