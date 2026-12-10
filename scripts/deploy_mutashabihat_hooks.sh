#!/usr/bin/env bash
# Hooks only: no data, migrations, compose, web build or Caddy operations.
set -euo pipefail
[ "${1:-}" = --after-gate ] || { echo 'usage: bash deploy_mutashabihat_hooks.sh --after-gate' >&2; exit 2; }
root=$(realpath "$(dirname "$0")/..")
site=/srv/mushaf.ahmadjz.tech
stamp=$(date -u +%Y%m%dT%H%M%SZ)
stage=$site/pb_hooks/.mutashabihat-deploy-$stamp
backup=$site/pb_hooks.backup-mutashabihat-$stamp
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
for file in mutashabihat.js mutashabihat.pb.js; do cp "$root/server/pb_hooks/$file" "$work/$file"; done
(cd "$work" && sha256sum mutashabihat.js mutashabihat.pb.js > SHA256SUMS)
ssh vps bash -s -- "$stage" "$backup" <<'REMOTE'
set -euo pipefail
site=/srv/mushaf.ahmadjz.tech
for path in /srv "$site" "$site/pb_hooks" "$1" "$2"; do
  [ ! -L "$path" ] || { echo "refusing symlink: $path" >&2; exit 1; }
done
[ ! -e "$1" ] && [ ! -e "$2" ]
cp -a "$site/pb_hooks" "$2"
mkdir -m 755 "$1"
printf 'HOOKS_BACKUP=%s\n' "$2"
REMOTE
scp "$work/mutashabihat.js" "$work/mutashabihat.pb.js" "$work/SHA256SUMS" "vps:$stage/"
ssh vps bash -s -- "$stage" <<'REMOTE'
set -euo pipefail
cd "$1"
sha256sum --strict -c SHA256SUMS
chmod 644 mutashabihat.js mutashabihat.pb.js
mv mutashabihat.js ../mutashabihat.js
mv mutashabihat.pb.js ../mutashabihat.pb.js
rm SHA256SUMS
cd ..
rmdir "$1"
docker restart pocketbase-mushaf
curl --fail --silent --show-error --retry 5 --retry-connrefused --retry-delay 1 http://127.0.0.1:8093/api/health
REMOTE
