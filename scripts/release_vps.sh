#!/usr/bin/env bash
# usage: scripts/release_vps.sh [web] [--min x.y.z] [--dry-run]
set -euo pipefail
cd "$(dirname "$0")/.."
target=quran
if [ "${1:-}" = web ]; then target=quran-web; shift; fi
python3 scripts/mutashabihat_assets.py check app/assets
dirty=$(git status --porcelain -- app scripts/bundle_index.py scripts/mutashabihat_assets.py scripts/publish_apk.sh scripts/changelog.py server/pb_hooks/web.pb.js CHANGELOG.md)
[ -z "$dirty" ] || { printf 'commit these first; the VPS builds the pushed commit:\n%s\n' "$dirty" >&2; exit 1; }
GH_TOKEN=$(gh auth token -u ahmadjz) git push -q origin "$(git branch --show-current)"
[ -z "${SYNC_URL:-}" ] || [ "$target" != quran-web ] || set -- --sync-url "$SYNC_URL" "$@"
exec ssh -o ServerAliveInterval=30 -o ServerAliveCountMax=6 vps build-release "$target" --ref "$(git rev-parse HEAD)" "$@"
