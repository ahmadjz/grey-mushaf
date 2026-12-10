#!/usr/bin/env bash
# Run on the VPS only after the closing gate.
set -euo pipefail
[ "${1:-}" = --after-gate ] || { echo 'usage: sudo bash provision_mutashabihat.sh --after-gate' >&2; exit 2; }
site=/srv/mushaf.ahmadjz.tech
for path in /srv "$site" "$site/web" "$site/web/mutashabihat"; do
  [ ! -L "$path" ] || { echo "refusing symlink: $path" >&2; exit 1; }
done
owner=$(stat -c '%U:%G' "$site/web/public")
install -d -m 755 -o "${owner%:*}" -g "${owner#*:}" "$site/web/mutashabihat"
printf 'Provisioned %s/web/mutashabihat; existing web mount covers it.\n' "$site"
