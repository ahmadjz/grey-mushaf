# Invite sign-up writer evidence

Implementation base: 50e4a99; run base: 82aab94.
Pre-existing docs/runs/2026-12-09-invite-signup-run-log.md was left untouched.

All 14 pre-check items (5 HIGH + 9 MEDIUM) were accepted; none were rejected. The earlier count of ten was a reporting error. Step 7 disputed findings are recorded separately below.
Red first: missing signup UI failed; invite endpoint returned 404 before implementation.
The initial async environment setup later overwrote invite-server-red.log; the original 404 result is in the tool transcript.

- Python: 151 passed in 48.99s (closing gate G1; clean migrations)
- Flutter: 02:59 +396: All tests passed! (closing gate G1)
- Analyze: No issues found! (ran in 1.8s; closing gate G1)
- Android: passed
- Chrome: Step 4 passed; Step 7 passed public auth flows but production persisted-binding proof remains incomplete (see below).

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

Step 7 fixes (2026-12-10; resumed from 1dfbd5b):

- Pre-check correction: 14 items (5 HIGH + 9 MEDIUM) were accepted, not ten. The opening statement is reconciled with the run log; the run log itself is untouched.
- server/pb_hooks/account.js:14 formats the one-hour cutoff with a space instead of ISO T, matching PocketBase stored dates.
- Test first: tests/test_invite_signup.py:271 reproduced eleven 201 responses from eleven distinct IPs with limits enabled (invite-step7-server-red.log; exit 1). The regression now requires ten 201s followed by 429 and exactly ten stored invites.
- Added real enabled-limit boundary tests: reset request 10 allowed then 11th 429; verification and reset confirmations 30 invalid requests then 31st 429; both collection name/id aliases share limits and a different IP starts a fresh bucket. Existing verification-request threshold coverage remains.
- Verification tokens: ten-second expiry rejected without verifying the user; tokens for a changed email rejected; fresh token verifies the new email. Same-email verification replay retains PocketBase's existing idempotent 204, returns no auth payload and leaves the entire user record unchanged. Replaying after another email change is rejected and leaves verified=false. The initial draft's 400 expectation for same-email replay was corrected to this existing built-in contract; no auth behavior was changed.
- app/test/invite_account_test.dart:114 adds forty cases covering null/omitted capabilities, invite code/expiry, signup verificationSent, all new error-body/message fallbacks, successful empty email-request responses, and auth record.email. All 43 tests passed. The first draft mock needed a JSON UTF-8 header for Arabic responses (invite-step7-app-cases-red.log); no app implementation change was needed.
- Invite expiry is enforced server-side and not read by the app; null/omitted expiry with a valid code remains supported. Null/omitted code is refused. Missing/null verificationSent returns false, preserving the existing resend fallback.
- Python gate: 143 passed in 42.37s (invite-step7-pytest.log / .exit = 0).
- Flutter gates: analyze clean in 2.1s and heavy flutter test --concurrency=2 passed all 395 tests in 3:00 (invite-step7-analyze.log / .exit = 0; invite-step7-flutter.log / .exit = 0).
- Production whole-flow proof runs in Chrome through lib/main.dart, the real AccountScreen/WebShell, protected reader assets and SqliteRevealStore. It runs before staging the separate existing owner widget entry point; no FakeLocal or tool entry point is used for this flow.
- The first whole-flow locator waited for the reader menu while the production top bar was hidden. A diagnostic proved HTTP 200 protected page/font requests, the rendered reader and a real session cookie (invite-step7-production-diagnosis.log / .exit = 0). The proof now uses the normal blank-page tap to reveal the top bar.
- Disputed items unchanged: no private vps-infra compose edits; duplicate-email response remains the recorded 400 default. No VPS access/change or push.
- Step 7 live result: invite-step7-live-first.log and invite-step7-live.log both exited 1 waiting for the production reader menu. The first awaited a hidden top bar; the second first confirmed the real reader next-page button, tapped blank space, then still timed out on the menu. Per the two-attempt rule, stopped live retries. No claim of persisted binding/sign-out/signup refusal is made for this production flow.
- Proven in the real production diagnostic: newly invited friend verified via the real landing page, signed in on AccountScreen, entered the reader using protected assets (HTTP 200), and received the real session cookie. See invite-step7-production-diagnosis.log and invite-step7-production-diagnosis-preview.png. The downscaled screenshot was inspected (maximum dimension 720 px).
- Both full Step 7 attempts passed the fresh Android invite/signup/resend/recovery/R83 widget proof, public Chrome verification/reset, signup, unverified message, resend/recovery and signed-out no-private-request/no-cookie checks before reaching the new production-flow check. Those Android widgets still use FakeLocal and do not close the production binding finding. Owner-widget staging was not reached on these attempts; prior Step 4 evidence remains historical.
- Finding 3 remains open: production reload -> settings sign-out -> persisted owner binding -> disabled/refused signup is not yet verified. tests/invite_live_proof.py retains that intended sequence and fails before reaching it. The next proof investigation should use the reader's accessible toolbar controls rather than assuming a blank-page pointer tap exposes its menu under browser semantics.
- Cleanup: invite-step7-cleanup.json lists every created user, superuser, invite, plan/day-log record and token purpose by record ID, with four complete source ledgers including red tests, both live attempts and the production diagnostic. All isolated PB directories/SMTP captures removed in finally cleanup; no proof PB process remains. No token values retained. FakeLocal/MockClient cases created no external records.
- Not run to completion: production persisted-binding proof and the remainder of the Step 7 live script. Not run: production deployment, VPS checks, real SMTP delivery, clipboard or WhatsApp actions. Emulator remains available for review. No VPS access/change or push; run log untouched.
- Step 7 status: findings 1, 2, 4 and 5 addressed; finding 3 partially implemented and unverified after the retry limit. No app implementation changes were required by null/omitted response tests. NEEDS_DECISION: none; the remaining issue is proof automation, not an unsettled behavior choice.

Closing gate G1 (2026-12-10; resumed from 6ef25dd):

- Test first: invite-g1-server-red.log / .exit = 1 (six original cases showed the duplicate message for invalid email/short passwords and custom bounds); invite-g1-widget-red.log / .exit = 1 (missing short-password message/client rejection).
- server/pb_hooks/account.js:46 validates the email with PocketBase's users email field validator and checks password bounds before the duplicate lookup. Min/max come from the users password field; max=0 follows PocketBase's built-in 71-character fallback. Unicode code points match PasswordField.ValidateValue in the pinned 0.40.4 source. Duplicate and last-resort save fallback messages remain unchanged.
- tests/test_invite_signup.py:338 adds eight regressions: short ASCII and Unicode passwords, default maximum, duplicate-email plus short-password precedence, three malformed-email cases, and a collection min/max changed to 10/12. Each rejection returns its specific Arabic 400, leaves users and invite usage unchanged, and the same invite then accepts corrected input. The first green attempt exposed PocketBase's automatic trailing period; exact wire-message expectations were corrected (invite-g1-pytest-first.log).
- app/lib/account_screen.dart:87 rejects passwords shorter than eight Unicode characters before register/request; :132 adds the signup-only helper text «8 أحرف على الأقل». The widget regression checks zero requests/local mutations for seven characters, one request after correction to eight, and hint absence in sign-in mode.
- invite-g1-widget-green.log / .exit = 0: focused widget regression passed.
- invite-g1-pytest.log / .exit = 0: 151 passed in 48.99s; duplicate/rate-limit/invite redemption regressions also remain green.
- Flutter gates: invite-g1-analyze.log / .exit = 0: no issues in 1.8s; invite-g1-flutter.log / .exit = 0: heavy flutter test --concurrency=2 passed all 396 tests in 2:59.
- Live Chrome proof uses the release lib/main.dart build, real AccountScreen/SQLite and isolated PB/SMTP capture, with local copies of the shipped renderer. invite-g1-live-final.log:1: signup hint visible and seven-character password blocked with zero signup requests. :2: malformed email gives the specific Arabic 400 and leaves invite unused. :3: correcting email with an eight-character password creates the account with the same invite (201) and no session cookie.
- invite-g1-web-build.exit = 0; invite-g1-live-final.exit = 0. The final browser run reused that exact compiled release build with a fresh isolated server. The first live assertion differed only in PocketBase's trailing period (invite-g1-live.log); no app behavior changed for that correction.
- Visual proof: invite-g1-short-password-preview.png and invite-g1-bad-email-preview.png inspected together (two images, each maximum dimension 720 px); hint and specific errors are readable, with no clipping.
- Cleanup: invite-g1-cleanup.json lists every created user, superuser, invite, plan/day-log record and token purpose by record ID, with four complete source ledgers including schema inspections, red tests, both Python gate attempts and both browser runs. All isolated PB directories/SMTP captures removed by finally cleanup; no proof PB server remains. MockClient widget tests created no external records. No token values retained.
- No VPS access/change, production SMTP, deployment or push. Run log untouched. The earlier Step 7 production persisted-binding proof remains unverified and was not rerun for this scoped G1 fix. NEEDS_DECISION: none.
- Final G1 checks: git diff --check passed; run log unchanged from 6ef25dd. G1 complete; only the two implementation files, their server/widget tests and this report changed.
