# Open sign-up analysis (2026-12-11)

## Ask

Verbatim: "Remove in frombackend and make it not required, and remove it also from the app and deploy and release new version" (it = the invite code رمز الدعوة), then "Analyse this first ... then impelemnt with codex only".
Owner answer: "Open to anyone without need for my approval or anything, even if account was opened without email confirmation this is possible but it'll be not verified but could be verified in future".

Scope: remove invites end to end (server, app, tests, deploy tooling), let unverified accounts sign in/sync/read, deploy backend, release app 1.0.10 (APK + web). Excluded: account deletion, the private infra compose file (leave `MUSHAF_OWNER_USER_ID` in place; it becomes unused), rate limits other than the invites one.

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, base `7a409ed2edae79443eef1ede4476a3d543ba88cd`; ledger commit `6e68cb6` on top.
- Dirty, not ours, leave alone: `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`, `.claude/skills/quran-quick/references/analyse.md` (untracked), `pic/` (untracked), `docs/rulings.md` (uncommitted R186–R187 from another session, inserted before the committed R188–R189).

## Analysts

- Opus medium (this session): code trace.
- Pass 1: Astra medium, `analyst-astra` thread `01a25f8c-41f5-7192-8fc2-e4830af92509` (invite removal only; R189 scope traced by Claude).
- Pass 2 (owner: "Analyse this sol and astra"), both blind on full R188–R189 scope at HEAD 6caa9ba: Astra medium NEW `01a2663a-31cb-7441-9a7a-74f87676b450` (old thread at SOFT), Sol medium `analyst-sol` `01a25fae-4dde-7f42-90db-b5a3cad2d2ec`.
- Writer Step 1 (codex-only Sol high `01a260bb-4dc3-7d43-9b0a-0feba0f0d737`) ran before pass 2 and agrees with the plan.

## Verified findings

- Invite enforcement lives only in `server/pb_hooks/account.js:1-77` (code check, owner check, invites claim) and routes `account.pb.js:2-6` (capabilities, invites). Signup creates users internally; `users.createRule` stays null (`1796900000_invite_signup.js:4-5`).
- `1796900000_invite_signup.js` is applied in production and also sets templates, app name and six rate limits (`:6-44`); keep it, add a newer migration that deletes `invites` (refuse if it has records) and removes only the `POST /api/mushaf/invites` rate-limit rule.
- Verification gates (R189 removes all three): `1763650000_sync_collections.js:42` `users.authRule = "verified = true"`; `web.pb.js:25` private assets require `verified()`; `web.pb.js:35` session cookie requires `verified()`. App: `sync.dart:32-33,126` `NotVerified` on 403, `account_screen.dart:57` handles it.
- App invite UI: `account_screen.dart:28,36,90-91,164` (field), `:234-315` (capability, «دعوة صديق», code display, copy, WhatsApp); `sync.dart:133-174` (`canInvite`, `createInvite`, `register` code param), `:426-433` engine `register` (keeps R83 binding check).
- Old app 1.0.9: does not require a non-empty code locally (`account_screen.dart:86-95`); signed-in page calls `/api/mushaf/account-capabilities` and shows an error text on non-200 (`:294-295`).
- Tests/tooling touching invites: `tests/invite_support.py` (owner env, `invite()`, `signup(code)`, close() lists `invites`), `tests/test_invite_signup.py` (mixes invite tests with mail/reset/limit/password tests worth keeping), `tests/invite_live_proof.py` (assumes invites collection, builds `app/tool/invite_account_proof.dart`), `tests/tutorials_live_proof.py:10` imports support, `app/test/invite_account_test.dart`, `app/integration_test/invite_auth_proof_test.dart`, `scripts/deploy_invite_auth.sh` (checks only the old migration name).

## Pass 2 additions (both analysts agree unless noted)

- `sync.dart:126` maps every login 403 to `NotVerified`; remove that mapping, show a generic refusal.
- Session keeps only token/user/email (`sync.dart:49,109-116`); the signed-in page needs the server `verified` flag to show status.
- Verification email template (`1796900000_invite_signup.js:8`), verify page (`account.js:89-103`) and signup success text (`account_screen.dart:97-102`) say "verify then sign in"; reword as optional.
- Extra tests asserting unverified login is blocked: `tests/test_pocketbase_rules.py:119`, `app/test/account_test.dart:59`, `app/test/sync_test.dart:397`, `app/test/sync_fakes.dart:108`.
- Deploy must also ship `web.pb.js`; the old script only ships account hooks and checks the old migration name.
- Isolation proof must use two **unverified** accounts across all five action collections; raw `users` create/delete stays locked; `verified` cannot be self-set.
- Rollback is forward-fix only; never restore an old whole database over new sign-ups.

## Rejected / disputed

- Astra: the upgrade test (`test_invite_signup.py:175-190`) never applies the new migration because `LocalPB.start()` passes `--automigrate=false`. Rejected: that flag only controls auto-generating migration files from admin changes; `serve` still applies pending migrations, and the test asserts the invite migration's `appName`, which would fail otherwise. The writer re-confirms with the new migration's upgrade test.
- Disputed, goes to the owner: both analysts keep "signing up never signs in by itself" (2026-12-09 default) and return to the sign-in screen with "account created, you can sign in now". Claude's default was to sign in straight away.

## Uncertainties

- Current production invite count (report said 0 on 2026-12-10); migration must refuse if non-zero.
- Remote build/release implementation not re-inspected; follow `scripts/release_vps.sh`.

## Rulings

- R188 (no invite code, open to anyone), R189 (email confirmation optional) — `docs/rulings.md`, commit `6e68cb6`.
- R190 (signed in straight after sign-up), R191 (settings shows «تأكيد البريد الإلكتروني» while unconfirmed) — settles the disputed sign-in default.

## Claude defaults

- Old 1.0.9 compatibility: server ignores a sent `code`; keep authenticated `GET /api/mushaf/account-capabilities` returning `200 {"canInvite": false}` so old account pages show no error; remove `POST /api/mushaf/invites`. Release without `--min`.
- After «إنشاء الحساب» succeeds, the app signs the new user in straight away (R189 makes the extra step pointless). Replaces the 2026-12-09 default "Signing up never signs in by itself".
- The verification email is still sent on sign-up. The signed-in account page shows «البريد غير مفعّل» with «إرسال رسالة التفعيل» while the account is unverified.
- Password reset keeps verifying the email; reset still needs a reachable mailbox.
- Update docs that describe invite deploy (`docs/invite-auth-deployment.md`) and write a new deployment report.

## Plan sketch

1. Server: strip invites from `account.js` (signup = name/email/password, verified=false, send verification mail, same validation/duplicate/SMTP handling); `account.pb.js` keeps capabilities stub, drops invites route; new migration `1797xxxxxx_open_signup.js`: set `users.authRule` to allow unverified (empty string), delete empty `invites`, drop its rate limit; down throws. `web.pb.js:25,35` drop `verified()` requirement (keep users-collection check).
2. App: remove field, invite UI, `canInvite`/`createInvite`, `code` param; sign in after signup; unverified notice + resend on signed-in page; drop dead `NotVerified` handling only if nothing else uses it.
3. Tests: rename/adapt `test_invite_signup.py` → open-signup tests (no code, legacy code ignored, unverified can auth + read assets + own sync only, generic user create still denied, invites route 404, capabilities stub, migration upgrade from old DB with/without invite rows); adapt `invite_support.py`; replace/remove invite live proof and the Flutter invite tests.
4. Deploy script for the new hooks + migration with hash and journal checks; backup first; then `scripts/release_vps.sh` APK and web for 1.0.10+12 with CHANGELOG.

## Route, size, proofs

- Route: sensitive (PocketBase auth/access rules, production collection deletion, release).
- Size: ~15 files (server hooks + migration, app 2 libs + tests, Python tests/support, deploy script, pubspec, CHANGELOG, docs).
- Acceptance proofs: pytest open-signup suite incl. migration upgrade; flutter analyze + test; emulator proof of sign-up → straight in, no invite UI, unverified notice; production: migration journaled once, invites collection gone, signup without code 201, unverified user can fetch private asset, other user's records refused, health 200; APK + web 1.0.10 published.

## Delivery

- Mode: `--codex-only` (owner's choice). Next action: run `/quran-quick --codex-only --from-analysis docs/runs/2026-12-11-open-signup-analysis.md` here (owner asked to proceed).
