# Invite sign-up writer evidence

Implementation base: 50e4a99; run base: 82aab94.
Pre-existing docs/runs/2026-12-09-invite-signup-run-log.md was left untouched.

All ten pre-check items accepted; no disputed items.
Red first: missing signup UI failed; invite endpoint returned 404 before implementation.
The initial async environment setup later overwrote invite-server-red.log; the original 404 result is in the tool transcript.

- Python: 136 passed in 28.39s
- Flutter: 03:05 +355: All tests passed!
- Analyze: No issues found! (ran in 1.8s)
- Android: passed
- Chrome: incomplete; see invite-live.log

Evidence: docs/runs/shots/invite-{pytest-ledger,flutter-final,analyze-final,emulator,live}.log.
Android report: docs/runs/shots/invite-emulator.json. Screenshots: invite-android-*-{raw,preview}.png.
Chrome screenshots: invite-chrome-*.png. Browser assertions: invite-live-summary.json when present.
Proof IDs/cleanup: invite-final-identifiers.jsonl, invite-test-identifiers*.jsonl, invite-live-first-identifiers.json and invite-live-identifiers.json.
The initial expected-red fixture predated the identifier ledger: its fixed owner ID was owner0000000000; its temporary superuser ID was not retained. Its isolated directory was removed.
All later proof accounts, invites and tokens are identified by record ID/purpose in those ledgers and removed with isolated data directories.
Local vps-infra commit: 6e103b7; docker compose config --quiet exit 0. No push.
Deployment script: bash -n passed; not executed. VPS verification and SMTP delivery: pending gate.
PocketBase 0.40.4 minimum token lifetime is ten seconds; expiry proof waits beyond that minimum.
No VPS access or change during implementation. No production SMTP credentials used.
