#!/usr/bin/env bash
# usage: scripts/release_vps.sh [web] [--min x.y.z] [--dry-run]
set -euo pipefail
cd "$(dirname "$0")/.."
target=quran
if [ "${1:-}" = web ]; then target=quran-web; shift; fi
python3 scripts/mutashabihat_assets.py check app/assets
dirty=$(git status --porcelain -- app scripts/bundle_index.py scripts/mutashabihat_assets.py scripts/publish_apk.sh scripts/changelog.py server/pb_hooks/web.pb.js CHANGELOG.md)
[ -z "$dirty" ] || { printf 'commit these first; the VPS builds the pushed commit:\n%s\n' "$dirty" >&2; exit 1; }
# Explicit builder input directory: never guess another service's input tree.
: "${VPS_QURAN_INPUTS:?set VPS_QURAN_INPUTS to the builder inputs directory for this repo}"
[[ "$VPS_QURAN_INPUTS" =~ ^/[a-zA-Z0-9_./-]+$ ]] || { echo 'invalid VPS_QURAN_INPUTS path' >&2; exit 1; }
mapfile -t asset_hashes < <(python3 - <<'PYHASH'
from scripts.mutashabihat_assets import FILES, ROOT
import hashlib
for name in FILES:
    print(hashlib.sha256((ROOT / 'app/assets' / name).read_bytes()).hexdigest())
PYHASH
)
ssh vps python3 - check-inputs "$VPS_QURAN_INPUTS" --sha256 "${asset_hashes[@]}" < scripts/mutashabihat_assets.py
GH_TOKEN=$(gh auth token -u ahmadjz) git push -q origin "$(git branch --show-current)"
[ -z "${SYNC_URL:-}" ] || [ "$target" != quran-web ] || set -- --sync-url "$SYNC_URL" "$@"
exec ssh -o ServerAliveInterval=30 -o ServerAliveCountMax=6 vps build-release "$target" --ref "$(git rev-parse HEAD)" "$@"
