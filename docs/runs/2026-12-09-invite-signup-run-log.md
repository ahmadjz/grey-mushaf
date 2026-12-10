# invite-signup run log

mode codex-only · route sensitive (PocketBase accounts/auth, access rules, migration on settings) · dual exploration: no (codex-only)

base 82aab94 · dirty files at start: none · rulings commit 50e4a99

## Step 1 block
Problem: friends can only get accounts the owner creates by hand in admin (R82); no sign-up, no reset.
Rulings: R159–R165 owner (chat 2026-12-09), Claude defaults under them. No owner questions left open.
Design (writer): owner id via server env `MUSHAF_OWNER_USER_ID` (owner record yn6pgfqcnu7d8wf); `invites`
collection (code_hash, created_by, expires_at, used_at, used_by; all rules null); endpoints
GET /api/mushaf/account-capabilities, POST /api/mushaf/invites, POST /api/mushaf/signup (transaction:
claim invite + create unverified user; verification mail after commit); public pages /auth/verify and
/auth/reset-password (token in fragment, no-store, CSP); migration for appName + Arabic templates; rate limits.
Surfaces: account_screen.dart:59/169, sync.dart:367 (R83 binding), web_shell.dart:130, web.pb.js:4/19,
owner_creates_accounts.js:5 (createRule null), sync_collections.js:42/56, trust_caddy_ip.js:5,
deploy_web.sh:14, tests/test_pocketbase_rules.py (PB_BIN fixture).
Checked by Claude: /_/ returns 200 publicly but Caddy 404s superuser API (Caddyfile:136), so admin login is
not reachable; out of scope. APK bundles assets publicly (R18/R129) — known, not changed by this run.
Risks: invite forwarding; SMTP failure after commit (resend); reset verifies; rate limits keyed by real IP.
Proof: local PB 0.40.4 server tests (owner/non-owner/anon, expired/reused/concurrent, field injection,
rollback, resend, rate limits); local SMTP capture for Arabic mail + links; flutter analyze/test; emulator
+ Chrome screens; VPS pending gate: deploy, env owner id, migration, real Gmail verify/reset journey.
Sessions: writer gpt-6.1-sol high 01a25c42-917d-7581-a5d7-6889ca3c100c (old 01a25bbe at FULL) ·
pre-check Astra medium (fresh) · reviewers Astra medium + Sol medium (fresh) · gate Opus medium (session)

## Steps
0 done · 1 done · 2 done (no questions; defaults recorded)
3 done: Astra 01a25c47-abd6-7fa2-b806-4da71ac06159, 5 HIGH + 9 MEDIUM relayed; writer rejected none. Claude's
  default for duplicate email: generic «تعذّر إنشاء الحساب بهذا البريد…» message, invite not consumed.
4 in progress (paused by owner 2026-12-09 at a safe checkpoint): commits efd31cc, 2f31d1a, 5206bf5, e1ce5f6
  (range 82aab94..e1ce5f6, all local, not pushed); vps-infra 6e103b7 (owner env in compose, local).
  Writer rotated 01a25c42 → 01a25c5a-ee43-7010-a857-0c0d9f2fedb8 (FULL). Writer evidence:
  docs/runs/2026-12-09-invite-signup-writer.md.

## Evidence (writer-reported, not yet reviewed)
- flutter analyze ok · flutter test 355 passed · pytest 137 passed (fixture no longer writes migrations)
- emulator: invite, signup, resend, forgot password, R83 guard passed
- Chrome: verify/reset pages pass (token stripped, no session); signup 201 + success message pass
- not run: Chrome unverified-account message (locator timed out twice despite HTTP 403; bug or proof
  issue undecided), Chrome resend/recovery/owner invite; VPS deploy + real Gmail journey (pending gate)

4 done 2026-12-10: Chrome timeout was a proof issue (1dfbd5b). flutter test 355 · pytest 137 · analyze ok.
5 done: Astra 01a25c47 + Sol reviewer 01a25e2a-eca4-7b42-8834-aef3b89ec7be, cross-verified.
  Agreed: M owner 10/h quota dead (ISO T vs PB space dates), M nullable-response tests, M whole-flow proof,
  M throttle/verification-token tests, L report count. Disputed: H owner id in vps-infra compose (Astra),
  L duplicate-email 400 vs 201 (Sol).
7 done: 6ef25dd fixed all agreed except whole-flow proof partial (persisted binding → disabled signup not
  proven end to end). r2 both reviewers: fixes closed, nothing new broken.
8 gate opus medium 82aab94..840849e:
  G1 M (kept, fixed 840849e): any users validation failure said "duplicate email"; now specific Arabic
    email/password errors, invite stays unused, app hint «8 أحرف على الأقل». pytest 151 · flutter 396 · analyze ok.
  Disputed outcomes: owner id in compose — dropped (private infra repo, record id is not a credential; the
    default meant the public app repo). Duplicate-email distinguishable — dropped (recorded default; needs a
    valid unused code, rate limited). Whole-flow partial — accepted: guard reads the persisted 'owner' that
    signIn already uses (sync.dart:432/438) and sign-out keeps; unit test app/test/invite_account_test.dart:13.
  VPS after gate (writer): backups pb_data.backup-20261210T044807Z (+hooks, migrations, compose .bak);
  compose env MUSHAF_OWNER_USER_ID live; migration 1796900000 recorded; rules, Arabic templates, appName,
  6 limits, SMTP/appURL unchanged; public: capabilities 401, bad code 400 Arabic, /auth pages 200+CSP,
  private asset 401 (docs/runs/2026-12-10-invite-auth-deployment.md). Claude re-checked /auth/verify 200 and
  bad-code 400 live.

## Not observed
- real Gmail verify/reset journey and owner invite → friend sign-up on a phone: needs the app release
  (APK + web) that carries the new screens; owner to try after release.
- vps-infra 6e103b7 is applied on the VPS but not pushed (same as earlier infra commits).

## Next action
Owner asks for a release (pubspec bump + CHANGELOG, scripts/release_vps.sh APK + web), then tries:
«دعوة صديق» → friend signs up → verification email → sign in; and «نسيت كلمة المرور» on own account.
