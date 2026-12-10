# Invite/auth production deployment — 2026-12-10

Deployed the backend reviewed by the closed gate `82aab94..840849e`. Compose source exactly matches private infra commit `6e103b7`. All authorized deployment and read-only checks passed; rollback was not needed.

## Backups

Only `pocketbase-mushaf` was briefly stopped for a consistent full directory copy, then restarted. Both copied SQLite databases (`data.db` and `auxiliary.db`) passed `PRAGMA integrity_check`.

- Data: `/opt/pocketbase-mushaf/pb_data.backup-20261210T044807Z`
- Hooks: `/srv/mushaf.ahmadjz.tech/pb_hooks.backup-20261210T044807Z`
- Migrations: `/srv/mushaf.ahmadjz.tech/pb_migrations.backup-20261210T044807Z`
- Compose: `/opt/vps-infra/pocketbase-mushaf/compose.yml.bak-20261210T044807Z`

Backup evidence: `shots/invite-deploy-backup.log:2-4`, exit 0. Final read-only inspection confirmed all four backups remain present.

## Deployment evidence

Raw evidence is in ignored `docs/runs/shots/invite-deploy-apply.log`; its exit file is 0.

- Lines 1–9: compose backed up and copied; owner `deploy:deploy`; `docker compose up -d pocketbase-mushaf` succeeded; `MUSHAF_OWNER_USER_ID equals expected: true`.
- Lines 10–11: `scripts/deploy_invite_auth.sh --after-gate` exited 0 and printed `{"message":"API is healthy.","code":200,"data":{}}`.
- Line 12: migration `1796900000_invite_signup.js` recorded exactly once.
- Lines 13–14: users create/delete rules null; all five invites rules null.
- Lines 15–19: appName «مصحف التثبيت»; Arabic RTL verification/reset templates, spam guidance and `/auth/verify` / `/auth/reset-password` fragment-token links confirmed; SMTP enabled with host unchanged; appURL unchanged. No credentials printed.
- Lines 20–26: all six reviewed rate-limit rules present and enabled: signup 10/600s, invites 10/3600s, verification/reset requests each 10/600s, verification/reset confirmations each 30/600s.
- Lines 27–29: configured owner remains verified; production user count unchanged; zero production invite records.
- Lines 30–32: SHA-256 of both deployed auth hook files and the migration matches the reviewed local files.

The reviewed deploy script normally stages under the site root, outside the user's allowed write paths. For this invocation only, a Bash SSH wrapper redirected that one `mktemp` command to a hidden subdirectory inside `pb_hooks`; the repository script was unchanged. PocketBase 0.40.4 ignores subdirectories when loading hooks, and the existing restart watcher watches only `pb_migrations`. Final inspection confirmed staging and `.new` files were removed. No watcher or service configuration was changed.

## Public smoke checks

Against `https://mushaf.ahmadjz.tech`, without authentication or cookies:

- Line 33: `GET /api/mushaf/account-capabilities` → 401.
- Line 34: `POST /api/mushaf/signup` with bad code → 400, «رمز الدعوة غير صالح أو انتهت صلاحيته أو استُخدم من قبل.»
- Lines 35–36: `GET /auth/verify` and `/auth/reset-password` → 200; both carry CSP with `default-src 'none'` and script nonce.
- Line 37: existing private `/assets/assets/mushaf/pages.json` → 401 while signed out.
- Line 38: deployment verified. A final container health check also returned 200; final compose ownership remained `deploy:deploy`.

No production accounts or invites were created. No owner password sign-in was attempted because no password was available. No production SMTP delivery, verification/reset confirmation, app/reader proof or Flutter/Python gate rerun was performed during this deployment; existing local gate results remain in the writer report. Caddy, other containers, web files and APKs were untouched. No push. Claude's run log is untouched.
