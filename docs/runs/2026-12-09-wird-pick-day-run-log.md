# wird-pick-day run log

mode low-claude · route routine (new dated logs only; no auth, deletion, migration or reveal data) · dual exploration: no (localized, established pattern)

base e41c526 · dirty files at start: none

## Step 1 block
Problem: recording stamps the loaded day (`_date`, wird_screen.dart:365/495/521), so after-midnight reading lands on the next day.
Rulings needed: none open; R151–R155 from owner, two Claude defaults (see rulings.md).
Surfaces: wird_screen.dart review/quick dialog :365, hifz :495, recent :521, `_today` :286; wird_planner.dart canExtendHifz :216, DayLog.extend :125, window from latest dated log :174–209; reveal_store.dart (kind,date) projection :103; server/pb_hooks/wird.pb.js:21–23 date check (confirmed: any real date, no today-only rule).
Risks noted: backdated save changes stats without moving current window; backdated hifz changes today's portion; remote today-hifz arriving after local check can't be enforced (sync unchanged by ruling).
Proof: wird_screen_test + wird_planner_test cases per ask; emulator: review for أمس, stats week shows it, today's card still not-recorded.
Sessions: writer Sol medium thread 01a24a8d-3651-7892-8c1c-3368f3a8e4cd · reviewer Sonnet high (Agent)

## Steps
0 done · 1 done · 2 done (rulings committed)
next action: Step 3 open-items reply, then Step 4 implement.
