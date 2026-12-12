# Run over SSH with sudo and a tar stream of the two reviewed Python files on stdin.
set -euo pipefail
umask 077
stage=$1 poster_sha=$2 helper_sha=$3 lock_sha=$4 mode=$5 file=$6 video_sha=$7 duration=$8
parent=/opt/pocketbase-mushaf/telegram
runs=$parent/tutorial-video-runs
[[ ! -L $parent && $(stat -c '%u %a' "$parent") == '0 700' ]]
[[ ! -L $runs ]]
mkdir -p -m 700 "$runs"
[[ $(stat -c '%u %a' "$runs") == '0 700' ]]
[[ $stage =~ ^/opt/pocketbase-mushaf/telegram/tutorial-video-runs/[a-f0-9]{24}$ ]]
mkdir -m 700 "$stage"
trap 'rm -rf -- "$stage"' EXIT
tar --extract --file=- --no-same-owner --no-same-permissions -C "$stage" -- post_tutorial_telegram.py post_telegram.py
cd "$stage"
for script in post_tutorial_telegram.py post_telegram.py; do
  [[ ! -L $script && -f $script && $(stat -c %u "$script") == 0 ]]
  chmod 600 "$script"
done
printf '%s  %s\n' "$poster_sha" post_tutorial_telegram.py "$helper_sha" post_telegram.py | sha256sum --strict -c -
worker=(/opt/pocketbase-mushaf/telegram-venv/bin/python -I -B -u "$stage/post_tutorial_telegram.py"
  --expected-lock "$lock_sha" --file "$file" --sha256 "$video_sha" --duration "$duration")
flags=()
case $mode in
  preflight) timeout 45 "${worker[@]}" --preflight "$9"; exit ;;
  dry) flags=(--dry-run) ;;
  new) flags=(--new-entry) ;;
  retry) flags=(--retry-entry) ;;
  post) ;;
  *) exit 2 ;;
esac
nohup bash -c '
  set -eu
  stage=$1
  shift
  pid=$BASHPID
  started=$(LC_ALL=C ps -p "$pid" -o lstart=)
  printf "%s %s\n" "$pid" "$started" > "$stage/pid.tmp"
  mv -f "$stage/pid.tmp" "$stage/pid"
  status=0
  timeout --signal=TERM --kill-after=5s 900 "$@" > "$stage/worker.log" 2>&1 || status=$?
  printf "%s\n" "$status" > "$stage/exit.tmp"
  mv -f "$stage/exit.tmp" "$stage/exit"
' -- "$stage" "${worker[@]}" "${flags[@]}" \
  </dev/null >/dev/null 2>&1 &
trap - EXIT
