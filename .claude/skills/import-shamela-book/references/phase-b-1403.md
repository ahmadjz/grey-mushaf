# Book 1403: Phase B command sequence (not executed in Phase A)

R216 fixes this first real proof to book 1403 through release 9. Execute only when
Phase B is tasked. Sequential batches; extraction gpt-6-astra/medium and independent
checking gpt-5.6-sol/medium, as saved in release 9's own config. Keep the same config/run when resuming.
New runs initialised from the template use gpt-6.3-astra and gpt-6.2-sol, both medium (2026-12-12).

## Initialize and scrape

```bash
cd /home/ahmadjz/Documents/Quran
export DATASET=/home/ahmadjz/Documents/quran-mutashabihat
export RUN="$PWD/assets-src/books/kashf-al-maani/import/release-9"
export CONFIG="$RUN/config.json"
export N=9
test -z "$(git -C "$DATASET" status --porcelain)"
test "$(git -C "$DATASET" rev-parse HEAD)" = 1e8fa9ebc29a75e3c382333ab2fb62de48cbaa29
gh api user --jq .login
git -C "$DATASET" remote -v
mkdir -p "$RUN"
python3 - <<'PY'
import json, os
from pathlib import Path
config = Path(os.environ['CONFIG'])
if config.exists():
    raise SystemExit('Existing config: inspect/resume it; never overwrite evidence')
cfg = json.loads(Path('.claude/skills/import-shamela-book/templates/run.json').read_text())
cfg.update(input='https://shamela.ws/book/1403', slug='kashf-al-maani', run='release-9',
           expected_base='1e8fa9ebc29a75e3c382333ab2fb62de48cbaa29', version=9,
           dataset_repo=os.environ['DATASET'], github_account='ahmadjz')
config.write_text(json.dumps(cfg, ensure_ascii=False, indent=2) + '\n')
PY
import_python() { ~/.local/bin/uv run --no-project --with jsonschema python "$@"; }
import_python .claude/skills/import-shamela-book/scripts/launch_import.py "$CONFIG" --stop-after scrape
```

After each launch, inspect the durable status and at most 50 new stdout lines.
Do not issue the next launch until state is completed with exit_code 0. Failed or
interrupted stages use the recovery instructions in run-and-release.md; two failures
with unchanged inputs stop, rather than starting an automatic retry loop.

```bash
python3 - <<'PY'
import json, os
from pathlib import Path
status = json.loads(Path(os.environ['RUN'], 'status.json').read_text())
print({k: status.get(k) for k in ('state', 'pid', 'child_pid', 'exit_code')})
PY
tail -50 "$RUN/stdout.log"
```

Inspect `$RUN/book/report.json`, the raw front matter and page metadata. Fill the
actual edition `ref` and reviewed `profile` in `$CONFIG` using the contract in
run-and-release.md. Inspect first/last pages and each volume boundary, not just the
book's title. This is a required evidence step: exact edition, author start and
volume pagination are intentionally not guessed in a generic script. Set probe
page ids to the first author page and a volume/end boundary; retain actual requested
cell coordinates in evidence_probe.cells. All placeholders must be replaced before
model work. Record these observations in the ignored run, not the public dataset.

## Pilot, then the remaining sequential batches

```bash
import_python .claude/skills/import-shamela-book/scripts/launch_import.py "$CONFIG" --stop-after pilot
```

After successful status, inspect both batches/1/fragment.json and checked.json:
probe metadata/raw hashes/cell token lists must match real paths; inspect coverage,
skips, citations, discussion boundaries and the checker's corrections. Preflight
receipts must show the expected account and both CLI answers. The runner validates
these before completing the pilot. Resume without changing config:

```bash
import_python .claude/skills/import-shamela-book/scripts/launch_import.py "$CONFIG"
```

After completed status, inspect manifest artifact hashes, all coverage/skips and
merge-report.json, especially removed_to_final, source_aliases and import_evidence.
Follow run-and-release.md to install the full staged data/export result, rebuild
installed dist/export and compare hashes, update counts/citation metadata, run the
dataset's required tests, and commit explicit files. Have both independent reviewers
and the closing reviewer cover the exact dataset base..candidate SHA. Do not copy
book text, prompts, snapshot, logs or credentials to the public dataset.

## After the closing gate and publication authorization

No push is authorized by this writer task. The remote branch/tag must be supplied by
an authorized publisher if later instructions still prohibit push. Do not bypass
that boundary. From the dataset repo, use the recovery matrix before these steps:

```bash
cd "$DATASET"
import_python tools/publish.py dist --after-gate
import_python tools/check_live.py --base https://mushaf.ahmadjz.tech/datasets/mutashabihat/ --artifacts dist --old-version 8
```

Skip publish if live 9 already matches reviewed bytes; still check live and v8.
Inspect/reuse v9 only if it resolves to the reviewed SHA; if absent, create the local
tag only after the reviewed SHA is known, and leave remote publication pending its
authority. Once the remote tag exists at that SHA, create a missing release:

```bash
gh release create v9 export/mutashabihat.json export/schema.json export/LICENSE-TANZIL.txt --verify-tag --title v9 --notes-file "$RUN/release-notes.md"
```

For an existing release, compare all existing assets and upload only missing ones.
Run the exact token-safe CSV upload snippet in run-and-release.md (RUN and N are
already exported). Download/hash all four assets against committed export files,
verify remote tag SHA and live version 9, and prove v8 still downloads. Only then
record the release proof as complete. Never move a tag or clobber mismatching bytes.
