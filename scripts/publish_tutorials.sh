#!/usr/bin/env bash
# usage: scripts/publish_tutorials.sh <manifest.json> <video-dir> [--local <existing-dir>]
# VPS publishing is authorized only after the closing gate. --local never uses SSH.
set -euo pipefail
manifest=${1:?manifest.json required}
source_dir=$(realpath "${2:?video directory required}")
destination=/srv/mushaf.ahmadjz.tech/web/tutorials
local_only=false
if [ "${3:-}" = --local ] && [ $# -eq 4 ]; then
  local_only=true
  destination=$(realpath "$4")
elif [ $# -ne 2 ]; then
  echo 'usage: scripts/publish_tutorials.sh <manifest.json> <video-dir> [--local <existing-dir>]' >&2; exit 2
fi
[[ $destination =~ ^/[A-Za-z0-9_./-]+$ ]] || { echo 'unsafe destination' >&2; exit 2; }
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
python3 - "$manifest" "$source_dir" "$work" <<'PY'
import hashlib, json, pathlib, re, sys
manifest, source, work = map(pathlib.Path, sys.argv[1:])
entries = json.loads(manifest.read_text())
if not isinstance(entries, list): raise ValueError('manifest must be a list')
seen = set()
checksums = []
for entry in entries:
    name = entry.get('file') if isinstance(entry, dict) else None
    if not isinstance(name, str) or not re.fullmatch(r'[a-z0-9][a-z0-9-]{0,99}\.mp4', name) or name in seen:
        raise ValueError('invalid or duplicate filename')
    seen.add(name)
    for field, limit in [('title', 160), ('description', 600)]:
        text = entry.get(field)
        if not isinstance(text, str) or not text.strip() or len(text) > limit or re.search('[٠-٩۰-۹]', text):
            raise ValueError('invalid text; use Latin digits')
    path = source / name
    if path.is_symlink() or not path.is_file(): raise ValueError(f'not a regular video: {name}')
    with path.open('rb') as video:
        checksums.append(f'{hashlib.file_digest(video, "sha256").hexdigest()}  {name}\n')
(work / 'manifest.json').write_text(json.dumps(entries, ensure_ascii=False, indent=2) + '\n')
(work / 'files.list').write_text(''.join(name + '\n' for name in sorted(seen)))
(work / 'SHA256SUMS').write_text(''.join(checksums))
PY
revision=$(sha256sum "$work/manifest.json" | cut -d ' ' -f 1)
stage=$destination/.upload-$revision
remote() {
  if $local_only; then bash -s -- "$@"; else ssh vps bash -s -- "$@"; fi
}
remote "$destination" "$stage" <<'REMOTE'
set -euo pipefail
[ -d "$1" ] && [ ! -L "$1" ] || { echo 'provision the tutorials directory first' >&2; exit 1; }
umask 022
mkdir -p "$2"
REMOTE
target=$stage
$local_only || target=vps:$stage
# Only listed video files are transferred. An interrupted upload can be rerun/resumed.
rsync -a --partial --append-verify --timeout=60 --chmod=F644,D755 --files-from="$work/files.list" "$source_dir/" "$target/"
rsync -a --chmod=F644,D755 "$work/SHA256SUMS" "$work/manifest.json" "$target/"
remote "$destination" "$stage" <<'REMOTE'
set -euo pipefail
destination=$1 stage=$2
exec 9>"$destination/.publish.lock"
flock 9
cd "$stage"
if [ -s SHA256SUMS ]; then sha256sum --strict -c SHA256SUMS; fi
# Existing names are immutable: use a new filename for a replacement recording.
while read -r checksum name; do
  if [ -e "$destination/$name" ] || [ -L "$destination/$name" ]; then
    [ ! -L "$destination/$name" ] && [ -f "$destination/$name" ] &&
      [ "$(sha256sum "$destination/$name" | cut -d ' ' -f 1)" = "$checksum" ] || {
        echo "existing file differs: $name; choose a new filename" >&2; exit 1;
      }
  fi
done < SHA256SUMS
while read -r checksum name; do mv -f -- "$name" "$destination/$name"; done < SHA256SUMS
# Same filesystem: the old list remains live until every video is verified/in place.
mv -f manifest.json "$destination/manifest.json"
rm SHA256SUMS
cd "$destination"
rmdir "$stage"
echo 'Published verified videos and atomically replaced manifest.json'
REMOTE
