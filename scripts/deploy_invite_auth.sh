#!/usr/bin/env bash
# Run only after the closing gate and after the documented backup/configuration steps.
set -euo pipefail
[ "${1:-}" = --after-gate ] || { echo 'usage: scripts/deploy_invite_auth.sh --after-gate'; exit 2; }
root=$(realpath "$(dirname "$0")/..")
# Upload outside watched directories so a partial upload never becomes a live hook.
stage=$(ssh vps 'mktemp -d /srv/mushaf.ahmadjz.tech/invite-deploy.XXXXXX')
trap 'ssh vps "rm -rf -- $stage"' EXIT
scp "$root/server/pb_hooks/account.js" "$root/server/pb_hooks/account.pb.js" \
  "$root/server/pb_migrations/1796900000_invite_signup.js" "vps:$stage/"
ssh vps "set -eu
  cp '$stage/account.js' /srv/mushaf.ahmadjz.tech/pb_hooks/account.js.new
  cp '$stage/account.pb.js' /srv/mushaf.ahmadjz.tech/pb_hooks/account.pb.js.new
  mv /srv/mushaf.ahmadjz.tech/pb_hooks/account.js.new /srv/mushaf.ahmadjz.tech/pb_hooks/account.js
  mv /srv/mushaf.ahmadjz.tech/pb_hooks/account.pb.js.new /srv/mushaf.ahmadjz.tech/pb_hooks/account.pb.js
  cp '$stage/1796900000_invite_signup.js' /srv/mushaf.ahmadjz.tech/pb_migrations/1796900000_invite_signup.js.new
  mv /srv/mushaf.ahmadjz.tech/pb_migrations/1796900000_invite_signup.js.new /srv/mushaf.ahmadjz.tech/pb_migrations/1796900000_invite_signup.js"
# Existing path unit restarts PocketBase. Fail unless the migration really appeared in its journal.
for attempt in $(seq 1 15); do
  applied=$(ssh vps 'python3 -c '\''import sqlite3; c=sqlite3.connect("file:/opt/pocketbase-mushaf/pb_data/data.db?mode=ro",uri=True); print(c.execute("SELECT count(*) FROM _migrations WHERE file=?",("1796900000_invite_signup.js",)).fetchone()[0])'\''')
  if [ "$applied" = 1 ]; then
    ssh vps 'curl --fail --silent --show-error http://127.0.0.1:8093/api/health'
    exit 0
  fi
  sleep 2
done
echo 'Invite migration was not confirmed; inspect pocketbase-mushaf logs before proceeding.' >&2
exit 1
