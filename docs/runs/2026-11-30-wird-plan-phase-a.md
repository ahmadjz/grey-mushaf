# Wird plan — Phase A, 2026-11-30

Planner commit: c19d65d. Server commit: 9cd775c. Store/sync changes and this handoff share a commit.

- Pure Dart planner: actual review endpoints, gaps/wrap, all hifz units, today/extra portions, recent promotion, corrections and statistics (R96–R112).
- SQLite v5: immutable settings/day actions with latest-wins projections; upgrade/rollback/schema equality; sync kinds, change flags and nested-JSON upload retry comparison.
- Updated v3 fixture to omit v5 tables; extended server-time clamp assertions to all five sync kinds.

| Check | Exit | Result | Log under docs/runs/shots/ |
|---|---:|---|---|
| Retry red | 1 | Expected assertion failure: Refused (400) | phase-a-resume-retry-red.log |
| Planner/sync targeted | 0 | 11 passed | phase-a-resume-targeted.log |
| flutter analyze | 0 | No issues | phase-a-resume-analyze.log |
| heavy flutter test --concurrency=2 | 0 | 231 passed | phase-a-resume-flutter.log |
| Medium_Phone store/migration batch | 0 | 20 passed: wird 3, bookmarks 8, downgrade 1, sync_store 8 | phase-a-resume-integration.log |
| P5: two stores through local PocketBase | 0 | 2 passed; edits/replacements converge; other owner isolated | phase-a-resume-p5.log |
| P4/Python (prior writer, unchanged server commit) | 0 | 81 passed; PB_BIN set, no skips | phase-a-pytest-full.log |

P2 uses real pages 1, 2, 48 (long ayah 2:282) and 50. A scan of all 604 assets found no page-crossing ayah. Crossing support is tested using real 2:282 words split at a synthetic page boundary; actual asset crossing proof is unavailable. Counts: phase-a-resume-assets.json.

P5 cleanup verified: server stopped; temporary data and credential defines removed. Three account IDs, session-token identifiers and all 12 action-record IDs/UUIDs are listed in phase-a-resume-p5-identifiers.json (gitignored). Original SQLite proofs delete their temporary databases. Expected rollback/downgrade exceptions in the integration log are asserted successes.

No UI changes or VPS deployment. Reviews not run by this writer. Next: Sonnet high review, then Opus medium full check; subsequent phase implements the UI.
