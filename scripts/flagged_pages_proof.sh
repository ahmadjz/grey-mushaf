#!/usr/bin/env bash
# Keep the installation between phases: default flutter drive uninstalls it.
# Only flagged-pages-proof.db is seeded/deleted; never clear normal reader data.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="${1:?absolute output directory required}"
DEVICE="${2:-emulator-5554}"
export PATH="$HOME/development/flutter/bin:$PATH"
mkdir -p "$OUT"
cd app
for PHASE in write read; do
  set +e
  PROOF_OUT="$OUT/$PHASE.json" heavy flutter drive --keep-app-running \
    --dart-define="FLAGGED_PHASE=$PHASE" --driver=test_driver/proof_driver.dart \
    --target=integration_test/flagged_pages_proof_test.dart -d "$DEVICE" \
    > "$OUT/$PHASE.log" 2>&1
  RESULT=$?
  set -e
  tail -50 "$OUT/$PHASE.log"
  rg -n -m 10 'FAIL|FAILED|Exception|Error|error:' "$OUT/$PHASE.log" || true
  echo "$PHASE exit: $RESULT"
  "$HOME/Android/Sdk/platform-tools/adb" -s "$DEVICE" shell am force-stop tech.ahmadjz.greymushaf
  if [ "$RESULT" -ne 0 ]; then exit "$RESULT"; fi
done
python3 - "$OUT" <<'PY'
import json
import sys
from pathlib import Path

root = Path(sys.argv[1])
write = json.loads((root / 'write.json').read_text())
read = json.loads((root / 'read.json').read_text())
assert write['pid'] != read['pid'], 'Restart must use distinct Android processes'
assert write['device_id'] == read['device_id'], 'Installation data must survive'
for key in ('word_actions', 'mark_actions'):
    assert write[key] == read[key], f'{key} must survive'
assert write['last_page'] == read['last_page'] == 22
assert read['cleanup'] == 'database deleted at teardown'
for proof in (write, read):
    print(f"{proof['phase']} PID={proof['pid']}: " + '; '.join(proof['assertions']))
print('PASS: separate-process normal resume at page 22; isolated proof database removed.')
PY
