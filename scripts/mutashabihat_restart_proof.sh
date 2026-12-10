#!/usr/bin/env bash
# Isolates both databases under mutashabihat-startup-proof; no account or normal data.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="${1:?absolute output directory required}"
DEVICE="${2:-emulator-5554}"
export PATH="$HOME/development/flutter/bin:$PATH"
mkdir -p "$OUT"
cd app
for PHASE in write read; do
  PROOF_OUT="$OUT/$PHASE.json" heavy env GRADLE_OPTS=-Dorg.gradle.daemon=false flutter drive --profile --no-dds --keep-app-running --dart-define="MUTASHABIHAT_PHASE=$PHASE" --driver=test_driver/proof_driver.dart --target=integration_test/mutashabihat_restart_proof_test.dart -d "$DEVICE" > "$OUT/$PHASE.log" 2>&1
  "$HOME/Android/Sdk/platform-tools/adb" -s "$DEVICE" shell am force-stop tech.ahmadjz.greymushaf
done
python3 - "$OUT" <<'PY'
import json, sys
from pathlib import Path
root = Path(sys.argv[1])
a, b = [json.loads((root / f'{phase}.json').read_text()) for phase in ('write', 'read')]
assert a['pid'] != b['pid'], 'Restart must use distinct Android processes'
assert a['assertions'] == b['assertions'] and len(b['assertions']) == 3
assert b['cleanup'] == 'isolated directory removed'
for proof in (a, b):
    print(proof['phase'], 'pid', proof['pid'], 'assertions', proof['assertions'], 'cleanup', proof['cleanup'])
print('Removed identifiers:', ', '.join(b['identifiers']))
PY
