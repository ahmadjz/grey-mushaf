#!/usr/bin/env bash
# usage: scripts/publish_apk.sh <apk> [--min x.y.z] [--dry-run]
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
SIGNER=a30efd0a74e8b831206623c22a8bb4cf6725bca58c701d0f8fb53911cc897e4c
PACKAGE=tech.ahmadjz.greymushaf
BUILD_TOOLS=${ANDROID_HOME:-$HOME/Android/Sdk}/build-tools/37.0.0
UPLOAD_ATTEMPTS=30

apk=${1:?usage: scripts/publish_apk.sh <apk> [--min x.y.z] [--dry-run]}
shift
min=""
dry_run=false
while [ $# -gt 0 ]; do
  case $1 in
    --min) min=${2:?--min needs x.y.z}; shift 2 ;;
    --dry-run) dry_run=true; shift ;;
    *) echo "unknown argument $1" >&2; exit 2 ;;
  esac
done
[ -f "$apk" ] || { echo "$apk not found" >&2; exit 1; }
[ -z "$min" ] || [[ $min =~ ^[0-9]{1,4}\.[0-9]{1,4}\.[0-9]{1,4}$ ]] || { echo "--min must be x.y.z" >&2; exit 1; }

read -r version build < <(sed -nE 's/^version: ([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)$/\1 \2/p' "$ROOT/app/pubspec.yaml")
[ -n "${version:-}" ] || { echo "no x.y.z+N version in app/pubspec.yaml" >&2; exit 1; }

badging=$("$BUILD_TOOLS/aapt" dump badging "$apk" | sed -n 1p)
[[ $badging =~ name=\'([^\']*)\'\ versionCode=\'([0-9]+)\'\ versionName=\'([^\']*)\' ]] || { echo "cannot read $apk" >&2; exit 1; }
[ "${BASH_REMATCH[1]}" = "$PACKAGE" ] || { echo "package is ${BASH_REMATCH[1]}, not $PACKAGE" >&2; exit 1; }
[ "${BASH_REMATCH[3]}" = "$version" ] || { echo "apk is ${BASH_REMATCH[3]}, pubspec says $version" >&2; exit 1; }
# Split-per-ABI builds add 1000 × ABI to the pubspec build number.
[ $(( BASH_REMATCH[2] % 1000 )) -eq "$build" ] || { echo "versionCode ${BASH_REMATCH[2]} does not carry build $build" >&2; exit 1; }
certs=$("$BUILD_TOOLS/apksigner" verify --print-certs "$apk" 2>&1 || true)
[[ $certs == *"SHA-256 digest: $SIGNER"* ]] \
  || { echo "$apk is not signed with the key the installed app uses; phones would refuse it" >&2; exit 1; }

changelog=$(mktemp)
trap 'rm -f "$changelog"' EXIT
python3 "$ROOT/scripts/changelog.py" "$ROOT/CHANGELOG.md" > "$changelog"
python3 -c 'import json,sys; v=sys.argv[2]; sys.exit(0 if any(r["version"]==v for r in json.load(open(sys.argv[1]))) else 1)' "$changelog" "$version" \
  || { echo "CHANGELOG.md has no \"## $version — date\" section" >&2; exit 1; }

echo "apk      $(basename "$apk") · $version (code ${BASH_REMATCH[2]}) · $(( $(stat -c %s "$apk") / 1048576 )) MB · signer ok"
if $dry_run; then echo "dry run  checks passed, nothing uploaded"; exit 0; fi

poster_hash=$(sha256sum "$ROOT/scripts/post_telegram.py" | cut -d ' ' -f 1)
lock_hash=$(sha256sum "$ROOT/scripts/telegram-requirements.txt" | cut -d ' ' -f 1)
if [ -n "${PUBLISH_ON_SERVER:-}" ]; then
  on_server() { bash -s -- "$@"; }
else
  on_server() { ssh vps bash -s -- "$@"; }
fi
work=$(on_server <<'STAGE'
set -euo pipefail
umask 077
root=/opt/pocketbase-mushaf
for path in / /opt "$root"; do
  [ ! -L "$path" ] && [ -d "$path" ] && [ "$(stat -c %u "$path")" = 0 ]
  [ $((8#$(stat -c %a "$path") & 0022)) -eq 0 ]
done
stage=$root/publish-staging
if [ ! -e "$stage" ] && [ ! -L "$stage" ]; then mkdir -m 700 "$stage"; fi
[ ! -L "$stage" ] && [ -d "$stage" ] && [ "$(stat -c %u "$stage")" = 0 ] && [ "$(stat -c %a "$stage")" = 700 ]
mktemp -d "$stage/release.XXXXXXXX"
STAGE
)
echo "recovery $work (retained until Telegram confirms)"
if [ -n "${PUBLISH_ON_SERVER:-}" ]; then
  cp "$apk" "$work/mushaf-$version.apk"
  cp "$changelog" "$work/changelog.json"
else
  for attempt in $(seq 1 "$UPLOAD_ATTEMPTS"); do
    rsync --partial --append-verify --timeout=60 --progress "$apk" "vps:$work/mushaf-$version.apk" && break
    [ "$attempt" -lt "$UPLOAD_ATTEMPTS" ] || { echo "upload failed $UPLOAD_ATTEMPTS times; rerun to resume from the bytes already sent" >&2; exit 1; }
    echo "upload interrupted (attempt $attempt), resuming in 10 s" >&2
    sleep 10
  done
  rsync "$changelog" "vps:$work/changelog.json"
fi
on_server "$version" "$work" "$min" "$poster_hash" "$lock_hash" <<'REMOTE'
set -euo pipefail
umask 077
version=$1 dir=$2 min=${3:-} poster_hash=$4 lock_hash=$5
root=/opt/pocketbase-mushaf
[ ! -L "$root/publish.lock" ]
exec 9>"$root/publish.lock"
chmod 600 "$root/publish.lock"
flock -w 60 9
trap 'rm -f "$dir/auth-header"' EXIT
poster=$root/telegram/post_telegram.py
trusted_poster() {
  for path in "$root/telegram" "$poster"; do
    [ ! -L "$path" ] && [ "$(stat -c %u "$path")" = 0 ] || return 1
    [ $((8#$(stat -c %a "$path") & 0022)) -eq 0 ] || return 1
  done
  [ "$(sha256sum "$poster" | cut -d ' ' -f 1)" = "$poster_hash" ]
}
# An existing Telegram payload is immutable, including its caption. Refuse before
# PATCH, while holding the same publication lock as the website update.
record=$root/telegram/releases/$version/record.json
if [ -e "$record" ] || [ -L "$record" ]; then
  if ! trusted_poster || ! timeout --signal=TERM --kill-after=5s 15m python3 "$poster" \
      --check-publication --version "$version" --apk "$dir/mushaf-$version.apk" --changelog "$dir/changelog.json"; then
    echo 'publication refused: existing Telegram payload could not be matched; website unchanged' >&2
    exit 1
  fi
fi
base=http://127.0.0.1:8093
creds=/opt/pocketbase-mushaf/superuser.txt
email=$(sed -n 's/^email=//p' "$creds")
password=$(sed -n 's/^password=//p' "$creds")
printf '%s\n%s\n' "$email" "$password" | jq -Rn '{identity: input, password: input}' \
  | curl -fsS -H 'Content-Type: application/json' --data @- "$base/api/collections/_superusers/auth-with-password" \
  | jq -r '"Authorization: " + .token' > "$dir/auth-header"
fields=(-F "latest_apk_version=$version" -F "changelog=<$dir/changelog.json" -F "apk=@$dir/mushaf-$version.apk;type=application/vnd.android.package-archive")
[ -z "$min" ] || fields+=(-F "min_supported_apk_version=$min")
curl -sS -o "$dir/result.json" -w '%{http_code}' -X PATCH -H @"$dir/auth-header" "${fields[@]}" \
  "$base/api/collections/app_config/records/appconfig000001" > "$dir/status"
status=$(cat "$dir/status")
if [ "$status" != 200 ]; then echo "publish failed ($status): $(cat "$dir/result.json")" >&2; exit 1; fi
echo "website published $version"
mirror() {
  trusted_poster || return 1
  timeout --signal=TERM --kill-after=5s 15m python3 "$poster" --version "$version" \
    --apk "$dir/mushaf-$version.apk" --changelog "$dir/changelog.json" --expected-lock "$lock_hash"
}
if mirror; then
  rm -rf "$dir"
else
  echo "telegram mirror pending; recovery $dir (APK + changelog retained)"
  echo "retry: timeout --signal=TERM --kill-after=5s 15m python3 $poster --version $version --apk $dir/mushaf-$version.apk --changelog $dir/changelog.json --expected-lock $lock_hash"
fi
if ! curl --max-time 15 -fsS "$base/api/mushaf/config" | jq -ec '{latest_apk_version, min_supported_apk_version, apk_url}'; then
  echo 'website published; config readback unavailable (do not rebuild)'
fi
REMOTE
