#!/usr/bin/env bash
# Run on the VPS as root, only after the closing gate.
set -euo pipefail
[ "${1:-}" = --after-gate ] || { echo 'usage: sudo bash provision_tutorials.sh --after-gate' >&2; exit 2; }
site=/srv/mushaf.ahmadjz.tech
owner=$(stat -c '%U:%G' "$site/web/public")
install -d -m 755 -o "${owner%:*}" -g "${owner#*:}" "$site/web/tutorials"
printf 'Provisioned %s/web/tutorials for %s; existing container mount covers it.\n' "$site" "$owner"
