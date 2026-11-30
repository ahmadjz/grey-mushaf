# Wird plan — Phase B UI, 2026-11-30

Base: 91fcba2, initially clean. UI/test commit: ccbec95.

Implemented the reader menu item الورد and themed Arabic RTL Today / Statistics / Plan tabs.
Today supports replacement review logs, حفظته / زيادة, recent-review ticks, segmented tappable
page ranges, and weekly counts. Plan fields accept Arabic or Western digits, validate bounds and
non-overlapping ranges, and keep existing logs/position. Statistics use the existing planner and
show the recent eight weeks without a chart dependency. A planner SyncChange reloads the open
screen, including saved settings fields. Midnight and foreground resume refresh the date.

Reader portion shading accepts inclusive start/end ayahs over multiple lines/pages and surahs;
search's existing single-ayah target remains supported. The compact planner word index is loaded
without registering additional reader fonts and cached for later opens.

| Check | Exit | Result | Log under docs/runs/shots/ |
|---|---:|---|---|
| Screen red | 1 | Expected missing screen/repository API | phase-b-red.log |
| Range red | 1 | Expected missing range highlight API | phase-b-range-red.log |
| Remote settings red | 1 | Expected stale days field (٥ instead of ٣), four theme cases | phase-b-remote-red.log |
| Initial widget implementation | 1 | 4 passed; validation test tap was outside viewport; fixed test viewport/settling | phase-b-widget-1.log |
| Planner UI + existing search/navigation/B&W | 0 | 36 passed | phase-b-targeted.log |
| Focused UI/reader/range | 0 | 11 passed | phase-b-ui.log |
| Expanded plan-edit widget tests | 0 | 7 passed | phase-b-plan-edit.log |
| Initial analyze | 1 | 11 style lints, corrected | phase-b-analyze.log |
| Final flutter analyze | 0 | No issues | phase-b-analyze-final.log |
| heavy flutter test --concurrency=2 | 0 | 243 passed, including all 12 new tests | phase-b-flutter.log |
| Medium_Phone initial P6 write | 0 | Plan entry, logging, half-page shade, stats; runner +2 including teardown | phase-b-p6-write.log |
| Initial restart read | 1 | Missing state: default flutter drive teardown uninstalls the app | phase-b-p6-read.log |
| Corrected P6 write | 0 | --keep-app-running; PID 7628; runner +2 including teardown | phase-b-p6-write-restart.log |
| Corrected P6 restart read | 0 | --keep-app-running; PID 7789; logged state and stats survived; runner +2 including teardown | phase-b-p6-read-restart.log |

The full suite includes the final position-preserving edit test. Only the proof harness changed
later (optional capture pauses and cleanup only after a successful read); final analyze and the
corrected device runs cover that change. Android's InteractionJankMonitor emitted non-fatal
IllegalArgumentException platform diagnostics in the write logs; the Flutter assertions passed.

P6 used emulator-5554, AVD Medium_Phone (Android API 37), a debug build, foreground timeout-bounded
flutter drive commands, and a dedicated local database. Entered review 1–404 + 515–537, 10/day,
5/week; hifz 405–514, half page, N=10, 5/week. Logged pages 1–10 and marked hifz done. The reference
opened page 405 and shaded 30:6:1–30:9:33. The separate process verified both done indicators,
the two day-log projections and statistics showing 10 reviewed pages.

Two Android captures only, saved through adb screencap and inspected as 720px previews:
- `shots/phase-b-p6-half-page-preview.png` (original: `phase-b-p6-half-page-raw.png`).
- `shots/phase-b-p6-stats-preview.png` (original: `phase-b-p6-stats-raw.png`).

Structured assertions, process IDs and record identifiers: `shots/phase-b-p6-write.json`,
`shots/phase-b-p6-write-restart.json`, `shots/phase-b-p6-read-restart.json`.
All identifiers and cleanup: `shots/phase-b-p6-identifiers.json`. No accounts or tokens were created.
The successful read deleted the dedicated database; adb run-as listed an empty databases directory
(exit 0), saved in `shots/phase-b-p6-cleanup.log`. Initial records were removed by drive's uninstall.

Local proof action identifiers:
- `7203ab3f-e16f-4c43-9234-09f6fbcb1ef2` (plan_actions, review): removed by the initial drive default uninstall.
- `c84a61b9-91d7-4aaf-9665-51451484758b` (plan_actions, hifz): removed by the initial drive default uninstall.
- `5a319582-8498-4755-986e-9088c95b2478` (day_log_actions, review): removed by the initial drive default uninstall.
- `7d1f5d74-2416-432e-9e84-f8c931e4f1b4` (day_log_actions, hifz): removed by the initial drive default uninstall.
- `2111ef52-a3ae-4297-9101-6f182b927e64` (plan_actions, review): deleted with wird-phase-b-proof.db after successful read process.
- `a0f6e22e-e60f-40d1-bcca-bc1cecb9029f` (plan_actions, hifz): deleted with wird-phase-b-proof.db after successful read process.
- `93c32d23-5283-49c3-9a12-f6f504e22633` (day_log_actions, review): deleted with wird-phase-b-proof.db after successful read process.
- `640e560d-0475-4477-8bad-dff353ee0919` (day_log_actions, hifz): deleted with wird-phase-b-proof.db after successful read process.

Not run: separate emulator dark/B&W captures (four variants covered by widget tests); server/Python
checks and VPS/P7 (no server changes/deployment in this phase); Sonnet high and Opus medium reviews.
Next: Sonnet high review, then Opus medium full check. No push.
