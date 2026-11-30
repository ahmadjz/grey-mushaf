# Wird plan — review round 1 fixes, 2026-11-30

Base a074de9, initially clean. R113 read; rulings unchanged. Core fix commit a2dbe2d.

- `scripts/bundle_index.py:57`, `app/lib/main.dart:380`: generate/load the compact planner index.
  The gitignored asset contains 83,668 words, 1,338,266 bytes. Exact word/page parity against all
  604 existing mushaf JSONs verified in `shots/r1-compact-parity.json`. Reader fixture injection
  remains supported. No glyph JSON scan is performed when opening the planner.
- `app/lib/wird_planner.dart:49`: page counts/bounds indexed once; completion is incremental over
  unique covered words instead of recalculating every historical prefix. The 1,200 half-page log
  benchmark fell from 9,150 ms to 48 ms targeted / 46 ms in the full suite (limit: 1,000 ms).
- `app/lib/wird_screen.dart:116`: cache planner results, labels, counts and weekly buckets per load;
  the extra-button rebuild test verifies that it performs no new word-index reads.
- `app/lib/reveal_store.dart:772`: local corrections sort after pulled same-key actions across
  devices, while retaining device monotonicity. Integration red reproduced the silent loss.
- `app/lib/wird_planner.dart:296`: Saturday weekly buckets use calendar arithmetic. Targeted
  tests ran with TZ=America/New_York across the March DST change.
- `app/lib/wird_screen.dart:455`: dashboard cards, labelled review/hifz weekly counts, progress
  percentage/bar and compact newest-first weekly bars. Uses stats.thisWeek and hifzThisWeek.
  All four light/dark × colour/monochrome cases assert dashboard content, bar value and theme.
- `app/lib/wird_planner.dart:185`: R113 scans forward, then wraps to pending words behind the
  pointer; complete only when all target words are covered. Covered words are skipped.
- `app/lib/wird_data.dart:37`, `server/pb_hooks/wird.pb.js:15`: provided hifz days must be integer
  1–7. Missing days remains valid for existing Phase A plans, with the existing UI default of 5.
- Review targets cap at available pages; the review dialog saves against its opening date.

| Check | Exit | Result | Log under docs/runs/shots/ |
|---|---:|---|---|
| Compact generator red | 1 | 2 expected failures, 6 passed | r1-index-red.log |
| Planner/validation red | 1 | cap, wrap, speed and days assertions fail; 11 passed | r1-planner-red.log |
| Compact/DST API red | 1 | expected missing APIs | r1-compact-dst-red.log |
| Store skew red, Medium_Phone | 1 | expected local correction lost to remote | r1-store-red.log |
| Server validation red | 1 | six invalid days accepted before fix | r1-server-red.log |
| UI red | 1 | dashboard/date tests fail, 3 passed | r1-ui-red.log |
| Rebuild cache red | 1 | expected extra rebuild recalculates word progress | r1-cache-red.log |
| Compact generator green | 0 | 8 passed | r1-index-green.log |
| Planner/sync under DST timezone | 0 | 17 passed; benchmark 48 ms | r1-planner-green.log |
| UI/reader/range | 0 | 14 passed | r1-ui-green-2.log |
| Final analyze | 0 | No issues | r1-analyze-final.log |
| heavy flutter test --concurrency=2 | 0 | 251 passed; benchmark 46 ms | r1-flutter.log |
| Python full, PB_BIN 0.40.4 | 0 | 89 passed, no skips; includes 45 PB cases and owner isolation | r1-pytest.log |
| Medium_Phone wird_store + sync_store batch | 0 | 12 passed | r1-store-sync-integration.log |
| P6 write | 0 | plan, review log, hifz tick, page-405 shade, dashboard | r1-p6-write.log |
| P6 separate-process read | 0 | logged state/dashboard survived 8727 → 8936 | r1-p6-read.log |
| P6 cleanup | 0 | proof database removed; databases directory empty | r1-p6-cleanup.log |

The initial UI green attempt caught an invalid localized numeric semantics value for progress
bars and a weekly-bar assertion before scrolling it into view. Corrected the numeric semantics
contract and scroll setup; tests were not weakened (`r1-ui-green.log`, then `r1-ui-green-2.log`).
The first system-python pytest command could not find pytest; all actual Python checks used
`/tmp/wird-phase-a-venv/bin/python`. The server red log has ephemeral token values redacted.
The integration rollback DatabaseException is expected and asserted. Android write proof contains
non-fatal InteractionJankMonitor diagnostics; Flutter assertions passed.

P6 used Medium_Phone / emulator-5554 / debug, foreground timeout-bounded flutter drive with
--keep-app-running. Review 1–404 + 515–537, 10/day, 5/week; hifz 405–514, half page, N=10, 5/week.
Logged pages 1–10, marked hifz, tapped its reference and asserted range 30:6:1–30:9:33 on page 405.
Exactly two adb captures, inspected at 720px:
- `shots/r1-p6-half-page-preview.png` (original `r1-p6-half-page-raw.png`).
- `shots/r1-p6-stats-preview.png` (original `r1-p6-stats-raw.png`).
Structured P6 assertions: `shots/r1-p6-write.json`, `shots/r1-p6-read.json`.
No P6 accounts or tokens. Its four local action identifiers, also in `shots/r1-p6-identifiers.json`:
- `edce7fab-bc24-4eea-a720-15da0ab46e8a` (plan_actions, review): proof database deleted.
- `3b666211-2234-453e-9a92-5d49b9b49c7d` (plan_actions, hifz): proof database deleted.
- `0b24892a-aea9-4db1-a644-b016da800e4c` (day_log_actions, review): proof database deleted.
- `9c40b3f6-655a-47bd-8166-f1b301132c5e` (day_log_actions, hifz): proof database deleted.

The full PB fixture recorded all 94 created/authenticated record identifiers in
`shots/r1-pytest-identifiers.jsonl`; tokens are represented by authentication record identifiers,
never values. Temporary PB data/web directories were removed and the server stopped by teardown.
The initial red PB run did not enable identifier recording; its six ephemeral account/action IDs
were not captured, and its temporary data was removed. Integration stores delete their fixtures.

Open follow-up discovered during final inspection: same-day زيادة crossing a backwards R113 wrap
cannot be represented by the current single start/end day-log interval. DayLog.extend would make
start > end and validation rejects that save. Forward/next-day R113 selection is fixed and tested;
no disjoint-log representation change was made in this round. This interaction needs a follow-up
implementation and tests before claiming every R112/R113 combination works.

Not run: a browser/web timing profile, separate live dark/B&W captures (widget coverage passes),
VPS deployment/P7, external review reruns. Next: resolve the wrapped-extra log representation and
run the next review. No push.
