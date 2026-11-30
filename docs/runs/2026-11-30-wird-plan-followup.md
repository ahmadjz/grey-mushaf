# Wird plan — small UI follow-ups, 2026-11-30

Base 600b03a, initially clean.

- `app/lib/wird_planner.dart:179`: canExtendHifz accepts only immediately adjacent words.
- `app/lib/wird_screen.dart:176`: cache that check during load and leave extra mode if a reload
  makes it invalid. Today keeps the done reference but hides زيادة for a backward wrap, a forward
  gap, or no next portion. The next day still offers the pending portion normally.
- `app/lib/wird_screen.dart:525`: the reviewed-pages card label is just صفحات المراجعة; the number
  appears once in large text. Existing device assertions were updated to check the label and value.

Before this fix, tapping حفظته after a backward wrapped زيادة showed تعذر الحفظ، حاول مجددًا;
the screen did not crash and the existing database log remained unchanged (store validation rejects
start > end, caught by _write). The new button guard prevents entering that path.

Tests were written and observed red before implementation:
- `shots/followup-ui-red.log`, exit 1: six failures (the four theme label cases and two disjoint
  extra cases), five passed.
- `shots/followup-planner-red.log`, exit 1: missing canExtendHifz API.
- `shots/followup-targeted.log`, exit 0: 25 passed. Covers adjacent extension, backward wrap,
  forward gaps, no next portion, preserved done reference, next-day availability, and all four
  theme variants of the label/value assertion. The existing no-rebuild-calculation test passes.
- `shots/followup-analyze.log`, exit 0: no issues.
- `shots/followup-flutter.log`, heavy flutter test --concurrency=2, exit 0: 254 passed.

The user waived live proof, but the mandatory worker rules still require a device check for UI
changes. A single foreground timeout-bounded P6 write run on Medium_Phone / emulator-5554 passed
(exit 0; runner +2 including teardown, PID 9294). Screenshot only at statistics, saved by adb and
inspected at 720px: `shots/followup-stats-preview.png`, original `followup-stats-raw.png`.
Log: `shots/followup-p6-write.log`; four structured assertions: `shots/followup-p6-write.json`.
The Android InteractionJankMonitor diagnostics are non-fatal; all Flutter assertions passed.

No accounts or tokens created. Four local action records are listed in
`shots/followup-identifiers.json`; cleanup removed the dedicated database after the store closed,
exit 0 (`shots/followup-cleanup.log`).
- `ba89da61-a2dd-4744-a115-9e446f9ad29c` (plan_actions, review): removed with the proof database.
- `06ef390b-6a77-4d41-8182-8092117e5b52` (plan_actions, hifz): removed with the proof database.
- `beebf957-cea8-41c9-826e-af2ff7088d4f` (day_log_actions, review): removed with the proof database.
- `c7f0fed6-e7c3-4d44-bf2a-be2258aa3e14` (day_log_actions, hifz): removed with the proof database.

No server or store changes. Python/PB and store integration gates are not applicable to this change;
no restart proof or external reviews were run. No push. This resolves the wrapped-extra open issue
recorded in the previous review report without changing the synced log format.
