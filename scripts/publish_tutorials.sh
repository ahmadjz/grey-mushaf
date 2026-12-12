#!/usr/bin/env bash
# VPS publishing is authorized only after the closing gate. --local never uses SSH.
set -euo pipefail
manifest=${1:?manifest.json required}
source_dir=$(realpath "${2:?video directory required}")
shift 2
destination=/srv/mushaf.ahmadjz.tech/web/tutorials
local_only=false
expected=-
while (( $# )); do
  case $1 in
    --local) destination=$(realpath "${2:?local directory required}"); local_only=true ;;
    --expected-live-sha256)
      expected=${2:?expected SHA-256 required}
      [[ $expected =~ ^[0-9a-f]{64}$ ]] || { echo 'invalid expected SHA-256' >&2; exit 2; }
      ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift 2
done
[[ $destination =~ ^/[A-Za-z0-9_./-]+$ ]] || { echo 'unsafe destination' >&2; exit 2; }
work=$(mktemp -d)
stage=
remote() {
  if $local_only; then bash -s -- "$@"; else ssh vps bash -s -- "$@"; fi
}
cleanup() {
  rm -rf -- "$work"
  if [[ $stage == "$destination"/.upload-* ]]; then
    remote "$stage" <<'REMOTE' || echo 'could not clean tutorial upload stage' >&2
rm -rf -- "$1"
REMOTE
  fi
}
trap cleanup EXIT
python3 - "$manifest" "$source_dir" "$work" <<'PY'
import hashlib, json, math, pathlib, re, sys

manifest, source, work = map(pathlib.Path, sys.argv[1:])

def finite_number(text, convert):
    if not math.isfinite(float(text)):
        raise ValueError('non-finite number')
    return convert(text)

try:
    entries = json.loads(manifest.read_bytes(),
                         parse_constant=lambda text: finite_number(text, float),
                         parse_float=lambda text: finite_number(text, float),
                         parse_int=lambda text: finite_number(text, int))
except ValueError:
    sys.exit('invalid manifest JSON')
if not isinstance(entries, list):
    sys.exit('manifest must be a list')
seen = set()
checksums = {}
# Match JavaScript trim() and String.length in server/pb_hooks/tutorials.js.
whitespace = '\t\n\v\f\r \xa0\u1680\u2000\u2001\u2002\u2003\u2004\u2005\u2006\u2007\u2008\u2009\u200a\u2028\u2029\u202f\u205f\u3000\ufeff'
for entry in entries:
    name = entry.get('file') if isinstance(entry, dict) else None
    if not isinstance(name, str) or not re.fullmatch(r'[a-z0-9][a-z0-9-]{0,99}\.mp4', name) or name in seen:
        sys.exit('invalid or duplicate tutorial filename')
    seen.add(name)
    for field, limit in [('title', 160), ('description', 600)]:
        value = entry.get(field)
        if (not isinstance(value, str) or not value.strip(whitespace)
                or len(value.encode('utf-16-le', errors='surrogatepass')) // 2 > limit
                or re.search('[٠-٩۰-۹]', value)):
            sys.exit('invalid tutorial text; use Latin digits')
    path = source / name
    if path.is_symlink() or (path.exists() and not path.is_file()):
        sys.exit(f'not a regular video: {name}')
    if path.is_file():
        with path.open('rb') as video:
            checksums[name] = hashlib.file_digest(video, 'sha256').hexdigest()
try:
    (work / 'manifest.json').write_text(json.dumps(entries, ensure_ascii=False, allow_nan=False, indent=2) + '\n',
                                        encoding='utf-8')
except ValueError:
    sys.exit('invalid manifest JSON')
(work / 'files.list').write_text(''.join(f'{name}\n' for name in sorted(checksums)))
(work / 'checksums.json').write_text(json.dumps(checksums))
PY

stage=$(remote "$destination" <<'REMOTE'
set -euo pipefail
[ -d "$1" ] && [ ! -L "$1" ] || { echo 'provision the tutorials directory first' >&2; exit 1; }
umask 022
mktemp -d "$1/.upload-XXXXXXXX"
REMOTE
)
[[ $stage == "$destination"/.upload-* && $stage =~ ^/[A-Za-z0-9_./-]+$ ]] || exit 1
target=$stage
$local_only || target=vps:$stage
rsync -a --timeout=60 --chmod=F644,D755 --files-from="$work/files.list" "$source_dir/" "$target/"
rsync -a --chmod=F644,D755 "$work/checksums.json" "$work/manifest.json" "$target/"
remote "$destination" "$stage" "$expected" <<'REMOTE'
set -euo pipefail
exec 9>"$1/.publish.lock"
flock 9
python3 - "$@" <<'PY'
import hashlib, json, pathlib, sys

destination, stage = map(pathlib.Path, sys.argv[1:3])
expected = sys.argv[3]
live = destination / 'manifest.json'
if live.is_symlink() or (live.exists() and not live.is_file()):
    sys.exit('live manifest is not a regular file')
raw_live = live.read_bytes() if live.exists() else None
if expected != '-' and (raw_live is None or hashlib.sha256(raw_live).hexdigest() != expected):
    sys.exit('live manifest changed; refresh the candidate')
existing = [] if raw_live is None else json.loads(raw_live)
manifest = stage / 'manifest.json'
entries = json.loads(manifest.read_bytes())
if not isinstance(existing, list) or entries[:len(existing)] != existing:
    sys.exit('candidate must preserve existing entries and their order')
checksums = json.loads((stage / 'checksums.json').read_bytes())

def verify(path, checksum=None):
    if path.is_symlink() or not path.is_file():
        sys.exit(f'not a regular video: {path.name}')
    if checksum is not None:
        with path.open('rb') as video:
            if hashlib.file_digest(video, 'sha256').hexdigest() != checksum:
                sys.exit(f'video checksum differs: {path.name}')

for name, checksum in checksums.items():
    verify(stage / name, checksum)
for entry in existing:
    name = entry['file']
    verify(destination / name, checksums.get(name))

install = []
for entry in entries[len(existing):]:
    name = entry['file']
    if name not in checksums:
        sys.exit(f'missing new video: {name}')
    target = destination / name
    if target.exists() or target.is_symlink():
        verify(target, checksums[name])
    else:
        install.append(name)
# Keep the old list live until all entries have been verified and installed.
for name in install:
    (stage / name).replace(destination / name)
manifest.replace(live)
PY
echo 'Published verified videos and atomically replaced manifest.json'
REMOTE
