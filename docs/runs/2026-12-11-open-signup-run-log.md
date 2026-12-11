# Open sign-up run log (2026-12-11)

- Mode: codex-only. Analysis: `docs/runs/2026-12-11-open-signup-analysis.md`.
- Base: `94fd3d9`. Dirty, not ours: `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`, `.claude/skills/quran-quick/references/analyse.md`, `pic/`. `e3d37e2` in range is another session's commit.

## Step 1 block — done

- Problem: invite code blocks sign-up; verification blocks sign-in, web session and web assets.
- Rulings: R188–R191 (committed `6e68cb6`, `61417f1`). No open owner decisions.
- Surfaces: server hooks `account.js`, `account.pb.js`, `web.pb.js`; migration `1797000000_open_signup.js`; `scripts/deploy_open_signup.sh` (replaces `deploy_invite_auth.sh`); Python tests; `app/lib/{account_screen.dart,sync.dart}` and Flutter tests; pubspec 1.0.10+12; CHANGELOG.
- Proof: see Evidence.
- Sessions: route sensitive (PocketBase auth/access rules, production collection deletion, release). Writer Sol high `01a260bb` (Step 1) → `01a2665d` (SOFT rotation) → `01a2667e` (FULL rotation). Pre-check + reviewer Astra medium `01a2665b`. Reviewer Sol medium `01a26679`. Closing gate Opus medium (session).

## Steps

- Step 3 pre-check — done: Astra 4 items (coordinated activation HIGH, notice survives sign-in, confirm in Settings, no push by writer); all applied.
- Step 4 implement — done: `64513b6`, `54ad88d`, `86afdeb`, `e7115fb`, `b6ba42f`, `ee887ca`.
- Step 5 review r1 — done, cross-verified: A1 resend spinner stuck on token renewal (M), A2 no account-created notice when auto sign-in fails (M), A3 status/auth null-shape tests (M), A4 proof bypassed verify page and real sync (M), A5 no deploy fault injection (M), S3 broader null matrix (L). All kept by both.
- Step 7 fix — done: `ffffc0f`. Review r2: A1–A3 fixed (both). A4/A5 fixed per Sol; Astra: partial (disputed).
- Step 8 gate — `gate opus medium 94fd3d9..ffffc0f`, then fixed lines re-read at `fa3ef32`. Disputed outcomes: A4 residual (FakeLocal restart persistence, mocked web handoff, resend delivery) dropped: no persistence code changed, web handoff covered by widget tests, resend uses PocketBase's built-in endpoint. A5 residual (pending restart, post-journal failure) dropped: script stops the watcher `.service` and `.path`; post-journal trap prints forward-fix guidance. S3 dropped: refresh shares `_session` parsing. No gate findings in production code.
- VPS deploy (after gate): `scripts/deploy_open_signup.sh` exit 56 at startup readiness (curl reset), after all files were installed; writer completed forward recovery (no restore). Two script defects fixed in `fa3ef32` (retry-all-errors; authRule via `json_extract(options)`), verified against production.

## Evidence

- pytest: 206 passed, exit 0 (`docs/runs/shots/open-signup-deploy-fixes-*`, earlier `open-signup-pytest3.log` 204).
- flutter analyze: clean, exit 0 (`open-signup-analyze3-committed.log`).
- flutter test: 511 passed, exit 0 (`open-signup-flutter-test2.log` 500; final run 511 per writer).
- Android profile proof: exit 0; sign-up → signed in with notice, Settings «تأكيد البريد الإلكتروني», upload synced, confirmed after the real verify page (`docs/runs/shots/open-signup-android-signed-in-preview.png` + second screenshot; `docs/runs/2026-12-11-open-signup-review-r1.md`).
- Reviewers' independent reruns: Sol r1 103 PB + 70 Flutter; r2 109 Python + 81 Flutter, all exit 0.
- Production (Claude-verified): hooks hashes match repo (`account.js de1045291f51`, `account.pb.js 92b2a0d739a9`, `web.pb.js 35fb23b9156e`); `_migrations` has `1797000000_open_signup.js` once; invites collection gone; users `authRule ''`, create/delete null; watcher active; health 200.
- Production proofs (writer, `open-signup-production-proof.log` exit 0): no-code and legacy-code signup 201; unverified auth + session + private asset 200; anonymous 401; capabilities `{canInvite:false}`; invites route 404; words + wird isolation. Proof users `3kq5ow79mnoattx`, `wfpzumsswwk0yvd` and records `liu2gi7077yb377`, `sdvv2om8xtmch74`, `sutmfxav899bw6t`, `mavsia1fufzxpjs` deleted; user count 1 → 1.
- Backup: `/srv/mushaf.ahmadjz.tech/open-signup.6wXnue/backup` (hooks, migrations, pb_data, taken while stopped).
- Not observed: Boox device; installed 1.0.9 APK against the new backend (source-level compatibility + legacy-code production proof only); SMTP delivery to a real inbox in production.

## Next action

Push, then release 1.0.10 APK + web via `scripts/release_vps.sh`.
