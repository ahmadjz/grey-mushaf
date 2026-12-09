# Invite sign-up writer evidence

Implementation base: 50e4a99; run base: 82aab94.
Pre-existing docs/runs/2026-12-09-invite-signup-run-log.md was left untouched.

All ten pre-check items accepted; no disputed items.
Red first: missing signup UI failed; invite endpoint returned 404 before implementation.
The initial async environment setup later overwrote invite-server-red.log; the original 404 result is in the tool transcript.

- Python: 137 passed in 28.60s (continuation; clean migrations)
- Flutter: 03:05 +355: All tests passed!
- Analyze: No issues found! (ran in 1.8s)
- Android: passed
- Chrome: signup and success message passed; later unverified-message locator unresolved. See continuation evidence below.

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

Continuation (Step 4, 2026-12-09):

- tests/invite_support.py:101 disables serve-time migration generation with --automigrate=false.
- tests/test_invite_signup.py:29 checks that a collection update leaves migration filenames and contents unchanged.
- Red proof: invite-fixture-red.log / .exit = 1, an unwanted migration was generated in the disposable copy.
- Green gate: invite-continuation-pytest.log / .exit = 0, 137 passed in 28.60s.
- Removed the four untracked 1796845474/1796845484/1796845535/1796845546_updated_users.js test artifacts. No migrations reappeared.
- tests/invite_live_proof.py:103 uses focused keyboard entry and checks values; :130 scopes status assertions to Flutter semantics, excluding duplicate live announcements; :123 and :132 check actual API requests/responses.
- Original Chrome signup timeout was a proof-input issue: fill() lost new field values during Flutter focus setup. invite-input-diagnostic.log shows fill leaving an empty value and focused keyboard entry retaining it. The original signup screenshot had empty code/name fields.
- A subsequent proof locator matched both the visible signup success text and its accessibility announcement; scoping fixed that assertion.
- invite-final-live.log:1-5 proves production web build, fresh emulator run, Chrome verify/reset, and signup HTTP 201. The signup success-message assertion passed (execution reached the later login assertion).
- invite-chrome-final.log:3-4 independently confirms signup HTTP 201 and unverified login HTTP 403, with exact posted identity/password asserted. It reused the production shell and a fresh isolated server.
- Unresolved: the unverified-account message locator timed out in both runs. Per the two-attempt rule, stopped retrying. HTTP 403 is proven; whether the remaining message failure is rendering or locator behavior is not established.
- Not run to completion: Chrome resend, forgot-password controls, owner invite UI and final zero-private-request/no-cookie assertions. No passing Chrome summary was produced.
- Fresh Android integration proof: passed (invite-emulator.log; invite-emulator.json), including invite/signup/resend/forgot and R83 guard.
- Screenshot inspection: Android invite/signup/resend/forgot and Chrome signup/verify/reset inspected in checks of at most two images, using previews bounded to 720 px on both dimensions; readable Arabic, no clipping observed. Chrome resend/forgot/owner screenshots were not produced.
- Syntax check: py_compile passed; git diff --check passed.
- Flutter analyze and 355-test gate are carried from the previous writer; not rerun because this continuation changes only Python tests/proof support and this report.
- Every continuation user, superuser, invite and token purpose is listed by record ID in docs/runs/shots/invite-continuation-cleanup.json, with its six source ledgers. All isolated server processes/data directories were shut down/removed by finally cleanup; token values were not retained. The final Chrome attempt account IDs were owner0000000000, dle0q6hapgmno20, 6mgwun7y9eg2kqp; superuser 6xk87ezemqeqyw6; invites e3f4xp5rsdyrg0k and umiqo4flkjqyvhi, all removed.
- No VPS access/change, push, production SMTP use, or change to Claude's run log. VPS verification and real SMTP delivery remain not run, pending closing gate.
- Code/test continuation commit: 5206bf5. Earlier implementation commits: efd31cc and 2f31d1a. Run base: 82aab94.
- NEEDS_DECISION: none; behavior is settled by R159–R165 and defaults. The open item is proof diagnosis.
