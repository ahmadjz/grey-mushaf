# Invite sign-up writer evidence

Implementation base: 50e4a99; run base: 82aab94.
Pre-existing docs/runs/2026-12-09-invite-signup-run-log.md was left untouched.

All ten pre-check items accepted; no disputed items.
Red first: missing signup UI failed; invite endpoint returned 404 before implementation.
The initial async environment setup later overwrote invite-server-red.log; the original 404 result is in the tool transcript.

- Python: 137 passed in 28.95s (2026-12-10; clean migrations)
- Flutter: 03:05 +355: All tests passed! (rerun 2026-12-10)
- Analyze: No issues found! (ran in 1.9s; 2026-12-10)
- Android: passed
- Chrome: passed signup, unverified message, resend/recovery, verify/reset and owner invite (2026-12-10).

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

Completion of Step 4 (2026-12-10; resumed from 6c44255):

- Diagnosis: proof issue. sync.dart:119 maps HTTP 403 to NotVerified; SyncEngine.signIn forwards it; account_screen.dart:57 catches it, sets _resend and the Arabic _message, and :167 paints the message with a live region. WebShell uses this same AccountScreen with popOnSignIn=false.
- The diagnostic Chrome screenshot shows the expected Arabic unverified message on the canvas, while the semantics-host text/accessibility snapshot omits it (invite-dec10-offline-diagnosis.log:8 and invite-dec10-unverified-preview.png). The old locator searched that subtree, so it timed out despite correct app behavior. No app fix was needed.
- tests/invite_live_proof.py:154 now asserts the exact live-announcement text and captures the canvas; resend/recovery use their live announcements too. The full fixed proof passed once, without retry.
- Renderer setup: two saved-build diagnostics stopped at Flutter startup; the instrumented run recorded an external CanvasKit load abort with ERR_NETWORK_CHANGED. Stopped those unchanged attempts. The proof now serves the exact renderer already shipped in the build for CDN requests, preserving real PB/SMTP requests. Both browser contexts use this local renderer.
- Browser screenshots now get automatic previews bounded to 720 px on both dimensions.
- invite-dec10-live.log:1-2: production web build and Android integration proof passed after restarting emulator-5554 with the SDK emulator. PB and SMTP capture were started by LocalPB.
- invite-dec10-live.log:3-4: verification/reset POST success, URL token stripped, no session cookies, no mushaf asset requests or CSP errors on the landing pages.
- invite-dec10-live.log:5-7: signup HTTP 201, correct unverified credentials submitted, login HTTP 403, exact Arabic live announcement and canvas screenshot passed.
- invite-dec10-live.log:8: Chrome resend/recovery controls and confirmation messages passed, zero mushaf requests and no session cookies.
- invite-dec10-live.log:9-11: owner account production widget build/stage passed; owner invite generation, code, seven-day/single-use text and share/copy actions visible.
- Live command exit: invite-dec10-live.exit = 0. Structured summary: invite-live-summary.json.
- Python gate: PB_BIN=docs/runs/shots/invite-tools/pocketbase python -m pytest -q tests/; 137 passed in 28.95s, invite-dec10-pytest.log / .exit = 0. No migration artifacts appeared.
- Flutter gates: analyze clean in 1.9s; heavy flutter test --concurrency=2 passed all 355 tests in 3:05. invite-dec10-analyze.log / .exit = 0 and invite-dec10-flutter.log / .exit = 0.
- Visual inspection: all seven Chrome previews (signup/unverified/resend/forgot/invite/verify/reset) and all four Android previews inspected, at most two images per check, maximum dimension 720 px; Arabic messages/code/actions readable and no clipping observed.
- Cleanup: invite-dec10-cleanup.json lists every created user, superuser, invite, plan/day-log record and token purpose by record ID, with four complete source ledgers (17 user IDs, 21 superuser IDs, 15 invite IDs, 1 plan-action ID and 1 day-log-action ID). All isolated PB data directories and SMTP captures removed in finally cleanup; no proof PB process remains. No token values retained.
- Full live proof IDs, also preserved in invite-dec10-live-identifiers.json: users owner0000000000, cpcslomqn3f62ej, ulgg1uvlt2w2cfv; superuser ywa4tm5dh5ji3l6; invites h4w7tyulrdxqbc9, ix2llglo5dzros8, qe7vm1iku87mbke. All removed with the isolated directory; auth/verification/reset tokens invalidated by that removal.
- Not run: production deployment, VPS checks or real SMTP delivery (closing gate). WhatsApp delivery and clipboard actions were visible but not activated. No VPS access/change or push. The restarted emulator is left running for further review. Claude's run log at 6c44255 remains unchanged.
- NEEDS_DECISION: none. Prior continuation's unresolved proof item is closed.
- Final checks: git diff --check passed; run log unchanged from 6c44255. Only tests/invite_live_proof.py and this writer report changed in this completion. Run base remains 82aab94.
