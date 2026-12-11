#!/usr/bin/env bash
# Closing-gate operator only. Never called by local writer proofs.
set -euo pipefail
[ "${1:-}" = --after-gate ] || { echo 'usage: scripts/deploy_open_signup.sh --after-gate' >&2; exit 2; }
root=$(realpath "$(dirname "$0")/..")
# Read-only preflight BEFORE staging or replacing anything. Migration repeats it atomically.
ssh vps python3 - <<'PY'
import sqlite3
with sqlite3.connect('file:/opt/pocketbase-mushaf/pb_data/data.db?mode=ro', uri=True) as db:
    count = db.execute('SELECT count(*) FROM invites').fetchone()[0]
    if count: raise SystemExit('REFUSED: invite records exist (including used/expired); obtain owner ruling')
print('Preflight: zero invite records; live files unchanged')
PY
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
for file in account.js account.pb.js web.pb.js; do cp "$root/server/pb_hooks/$file" "$work/$file"; done
cp "$root/server/pb_migrations/1797000000_open_signup.js" "$work/"
(cd "$work" && sha256sum account.js account.pb.js web.pb.js 1797000000_open_signup.js > SHA256SUMS)
stage=$(ssh vps 'mktemp -d /srv/mushaf.ahmadjz.tech/open-signup.XXXXXX')
[[ "$stage" =~ ^/srv/mushaf\.ahmadjz\.tech/open-signup\.[a-zA-Z0-9]+$ ]]
scp "$work/account.js" "$work/account.pb.js" "$work/web.pb.js" "$work/1797000000_open_signup.js" "$work/SHA256SUMS" "vps:$stage/"
ssh vps bash -s -- "$stage" <<'REMOTE'
set -euo pipefail
stage=$1
site=/srv/mushaf.ahmadjz.tech
watch=pocketbase-mushaf-migrations
cd "$stage"
sha256sum --strict -c SHA256SUMS
systemctl is-active --quiet "$watch.path"
[ "$(docker inspect --format '{{.State.Running}}' pocketbase-mushaf)" = true ]
# Disable both pending restarts and the watcher, then stop only this project's PB.
systemctl stop "$watch.path" "$watch.service"
needs_recovery=1
trap 'if [ "$needs_recovery" = 1 ]; then docker stop pocketbase-mushaf >/dev/null || true; echo "STOPPED. Keep watcher off. Evidence/backup: $stage. Check _migrations before recovery. Before journal: restore saved hooks/migrations only and restart old service. After journal: forward fix only; NEVER restore old pb_data over new accounts." >&2; fi' EXIT
docker stop pocketbase-mushaf >/dev/null
# Close the preflight race: no new invitation can appear once the sole writer has stopped.
python3 - <<'PY'
import sqlite3
with sqlite3.connect('file:/opt/pocketbase-mushaf/pb_data/data.db?mode=ro', uri=True) as db:
    if db.execute('SELECT count(*) FROM invites').fetchone()[0]:
        raise SystemExit('REFUSED after stop: invites changed; live files unchanged. Restart old container/watcher after inspection')
PY
mkdir backup
cp -a "$site/pb_hooks" "$site/pb_migrations" /opt/pocketbase-mushaf/pb_data backup/
echo "Stopped backup complete: $stage/backup. Recovery before activation: restore saved hook/migration files; do not restore the database."
for file in account.js account.pb.js web.pb.js; do
  install -m 644 "$file" "$site/pb_hooks/$file.new"
  mv "$site/pb_hooks/$file.new" "$site/pb_hooks/$file"
done
# All hooks are installed while stopped; migration is installed last, with the watcher off.
install -m 644 1797000000_open_signup.js "$site/pb_migrations/1797000000_open_signup.js.new"
mv "$site/pb_migrations/1797000000_open_signup.js.new" "$site/pb_migrations/1797000000_open_signup.js"
echo 'All files installed. Starting coordinated activation. On migration refusal keep stopped and inspect backup/journal.'
docker start pocketbase-mushaf >/dev/null
curl --fail --silent --show-error --retry 10 --retry-all-errors --retry-max-time 30 --max-time 3 --retry-connrefused --retry-delay 1 http://127.0.0.1:8093/api/health
python3 - <<'PY'
import sqlite3
with sqlite3.connect('file:/opt/pocketbase-mushaf/pb_data/data.db?mode=ro', uri=True) as db:
    assert db.execute('SELECT count(*) FROM _migrations WHERE file=?', ('1797000000_open_signup.js',)).fetchone()[0] == 1
    assert db.execute("SELECT count(*) FROM _collections WHERE name='invites'").fetchone()[0] == 0
    assert db.execute("SELECT json_extract(options, '$.authRule'), createRule, deleteRule FROM _collections WHERE name='users'").fetchone() == ('', None, None)
print('Journal/schema confirmed. Recovery is forward-fix only; preserve all new accounts.')
PY
for file in account.js account.pb.js web.pb.js; do cmp "$file" "$site/pb_hooks/$file"; done
cmp 1797000000_open_signup.js "$site/pb_migrations/1797000000_open_signup.js"
systemctl start "$watch.path"
needs_recovery=0
echo "Activation complete; backup retained at $stage/backup. Run authenticated/isolation/mail proofs before release."
REMOTE
