# Invite account deployment

Do not run these steps until the closing gate has approved the reviewed commit.
Only `pocketbase-mushaf` and this project's directories are in scope.

1. Take a consistent backup of `/opt/pocketbase-mushaf/pb_data` and the existing hook/migration files,
   including the migrations journal and settings. This migration deliberately refuses automatic
   rollback: deleting consumed invites or restoring public user creation would be unsafe.
2. Apply the reviewed `pocketbase-mushaf/compose.yml` change from the local `vps-infra` repository
   to `/opt/vps-infra/pocketbase-mushaf/compose.yml`. Confirm `MUSHAF_OWNER_USER_ID` identifies the
   owner's verified ordinary `users` account. From that directory run
   `docker compose up -d pocketbase-mushaf`. This is a gate operator step, never a writer proof.
3. Run `scripts/deploy_invite_auth.sh --after-gate`. It copies both account hook files and the new
   migration to `/srv/mushaf.ahmadjz.tech/pb_{hooks,migrations}` using temporary file names. The
   existing path unit restarts the container; PB applies migrations on startup. The script checks
   `_migrations` read-only and fails if the new migration is not recorded or health fails.
4. Check through the SSH tunnel: user create/delete rules null, all invites CRUD rules null,
   appName Arabic, both Arabic templates and new links, unchanged SMTP/appURL, and all six new
   rate-limit rules enabled. Confirm the configured ordinary owner gets `canInvite: true` and a
   friend gets false. Test with dedicated accounts and record their IDs and cleanup.
5. Deploy the Flutter web build separately with `scripts/deploy_web.sh <stage> vps`, and publish
   the reviewed APK through the existing release process. The auth deployment script covers the
   new hooks/migration that `deploy_web.sh` does not copy.
6. Prove real mail delivery, verification/reset in external Chrome, owner invite and friend sign-up,
   R83 binding, anonymous private-asset denial, and forwarded-IP throttling. No SMTP credential or
   email token belongs in a log. Remove dedicated proof accounts through the tunnel as superuser;
   remove their invite records too. Keep production users/data.

The public PocketBase dashboard shell was reachable during investigation. Blocking `/_/` needs a
separately reviewed Caddy change; custom `/auth/*` pages do not require exposing the dashboard or
superuser API. No Caddy or VPS configuration is changed by the implementation's local proofs.
