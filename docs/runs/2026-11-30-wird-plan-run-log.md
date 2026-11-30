# Wird plan run log (2026-11-30)

mode low-claude · route sensitive (SQLite v5 schema, new synced PocketBase collections) · writer Sol medium ·
reviewers Sonnet high, then Opus medium full check · dual exploration: yes (sync + migration triggers)

base 13d0a02 (rulings R96–R105 committed). No dirty files at start.

## Step 1 (done)

Problem: a daily مراجعة / حفظ جديد / مراجعة المحفوظ الجديد planner with logging, sync and a stats page (R96–R105).

Rulings needed: see Step 2.

Surfaces: `app/lib/reveal_store.dart` (v5), `app/lib/sync_local.dart`, `app/lib/sync.dart`, test fakes,
`server/pb_migrations` (new migration), `server/pb_hooks/sync.pb.js`, `app/lib/main.dart` (⋮ menu, range highlight,
`AyahShadePainter`), new planner/stats screens, `tests/test_pocketbase_rules.py`.

Proof:
- P1 planner logic unit tests: skipping, wrap, short/extra/missed days, window growth and promotion (R96–R102).
- P2 half/quarter split against real page JSON ends at ayah ends (R100).
- P3 v5 upgrade preserves v4 rows, rollback, fresh == upgraded schema; downgrade test moved to 5.
- P4 PocketBase rules tests for the new collections non-skipped (PB_BIN).
- P5 two stores converge through PocketBase on plan edits and day logs (R103).
- P6 emulator: open planner, log a day, tap portion → reader shaded; stats page; light/dark/B&W.
- P7 VPS: migration deployed, collections present, owner-only access probe.

Sessions: exploration writer Sol thread 01a22b73 (now SOFT, rotated for implementation); Sonnet explorer
(Explore agent). Reports: `2026-11-30-wird-plan-{writer,sonnet}-exploration.md`, `…-reconciliation.md`.

Next action: ask the owner R106+, commit rulings, open new Sol writer thread with handoff.

## Phase B UI (completed 2026-11-30)

UI/test commit ccbec95. Arabic RTL tabs, logging, plan validation, remote refresh and inclusive
reader range shading implemented. Full gate: analyze exit 0; heavy flutter test --concurrency=2
exit 0, 243 passed. P6 Medium_Phone write/read exit 0 with different processes (7628 → 7789),
state survived and dedicated database cleaned. Two 720px screenshot previews saved.
Evidence, initial failures, corrected drive flags and all local action identifiers:
`2026-11-30-wird-plan-phase-b.md`. P7 and the two external reviews remain pending.

## Review round 1 fixes (2026-11-30)

Core commit a2dbe2d. Compact index, linear completion, cached view results, cross-device skew
ordering, R113 selection, days validation, calendar weeks, bounded review targets and dashboard.
Gates: analyze exit 0; heavy Flutter 251 passed; Python/PB 89 passed; Medium_Phone store/sync
12 passed; P6 write/read exit 0 (8727 → 8936), cleanup verified. Two captures only.
Evidence: `2026-11-30-wird-plan-review-1.md`. Open follow-up: same-day wrapped زيادة requires a
log representation that can cover disjoint portions. External reviews and P7 not run.

## Small follow-ups (2026-11-30)

Hide زيادة when the next hifz portion is not adjacent to today's log, including backward wraps
and forward gaps; keep today's done reference and offer the pending portion tomorrow. Simplify
the reviewed-pages card label to صفحات المراجعة, with its value shown once.
Test-first evidence: UI red exit 1, planner API red exit 1; targeted green exit 0 (25 passed).
Analyze exit 0; heavy flutter test --concurrency=2 exit 0 (254 passed). Mandatory worker-rule
foreground device proof exit 0, one screenshot, dedicated database cleaned. Report and logs:
`2026-11-30-wird-plan-followup.md`. Wrapped-extra issue from review round 1 is resolved.

## Review, deploy, close (2026-11-30)

Review r1 (Sonnet high): 0 C / 2 H / 1 M-H / 4 M, all verified by Claude at the cited lines and fixed
(a2dbe2d, 600b03a, c370622); R113 added as Claude's default for ranges behind the position.
Review r2 (same reviewer, 1abc3bc..c370622): all r1 findings fixed, nothing new at MEDIUM or above.
Accepted LOWs: planner.json decode still on the UI isolate (1.3 MB, Boox unmeasured); زيادة hidden
across a gap between plan ranges without a hint; future-dated logs ignored until their date.
Opus full check: migration (owner-only, update/delete null, unique uuid/seq, rate limits), wird.pb.js
validation, sync.pb.js seq/clamp list, saveWird skew floor and the cross-user pytest. No findings.

Evidence:
- P1/P2 planner + split: heavy flutter test 254 passed (final); P2 uses real page words, no real
  crossing ayah exists so crossing uses a split real-word fixture.
- P3 v5 upgrade/rollback/fresh==upgraded: Medium_Phone integration passed (phase A, r1).
- P4 PocketBase rules: 89 passed with PB_BIN.
- P5 two stores through local PocketBase: 2 passed (phase A).
- P6 Medium_Phone: plan set, review logged, حفظته, half-page shading in reader, stats; restart kept
  state (PID 8727 → 8936). Not observed: dark/B&W live (widget tests only), Boox, owner's phone.
- P7 VPS: backup /opt/pocketbase-mushaf/pb_data.backup-20261130T103723Z, migration applied, both
  collections owner-only, anonymous list empty, no log errors (docs/runs/shots/p7-report.md).
  Not observed: authenticated production sync between two real devices.

Release arm64 APK built (exit 0, 92.7 MB) and copied to grey-mushaf.apk; not installed (phone not
attached). Web not redeployed, so the web build has no الورد yet.

Next action: owner installs the APK on phone/Boox and tries a real plan; redeploy web when wanted
(scripts/deploy_web.sh, ~15 min upload).
