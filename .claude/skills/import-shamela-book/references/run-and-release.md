# Durable runs and release

## Run contract

The runner serializes one run with a filesystem lock. `manifest.json` pins the resolved
book id, dataset base SHA and a complete tracked-file snapshot, input config, runner/book/raw hashes,
batch page ranges, rendered prompt hashes, model/effort, independent process PIDs,
checked-output hashes, and completed stages. Snapshots remain under the run, never
`/tmp`. It hashes the optional absolute `words` path too; this is the private QUL
`imlaei[-simple].db` for a full corpus cross-check. Without it, pinned Tanzil cells
are the authoritative app-cell mapping. Python must supply the dataset's jsonschema
dependency; Codex CLI must already be installed/authenticated.

To resume after interruption, rerun the identical config. A valid extraction is reused
when only its checker was interrupted. The checker always starts a new conversation.
Changing book bytes, prompts, runner, model/effort, external word table or extraction
bytes invalidates dependent checks. Altered checked bytes trigger a fresh check.
Changing the resolved book id requires a new run, before scraping or reusing raw pages.
Completed downstream stages are cleared before work starts; combine/merge/validate/
build run again only after every current batch is checked. A changed dataset HEAD
requires a **new run**, never transplant old checked files or edit manifest hashes.
Two failures of the same command/input stop retries: inspect the saved log and resolve
the cause before a new run. Do not launch concurrent writers into the same run.

Optional argv arrays `scrape_command`, `codex_command`, `dataset_command` support local
test transports; defaults use the real scraper, `codex`, and dataset CLI. They receive
arguments as arrays, never through a shell. Production configs should omit overrides.
`--stop-after scrape` and `--stop-after batches` allow intermediate inspection. A
model fragment uses `entries` plus per-page `coverage`; the checker adds `verdict` and
one `review` per surviving entry. A skipped item has its own locator and reason.
Owned discussions start inside the batch; read past its end to finish them. Generic
page counts alone do not prove semantic completeness: reviewers inspect coverage,
skips, citations, cross-boundary discussions and cell-word evidence.

## Inspect and install locally

Set `RUN` to the absolute ignored run directory, `DATASET` to the clean dataset repo,
and `N` to the chosen next release version. Inspect `manifest.json`, batch coverage,
`merge-report.json` (both partial-overlap lists, retired ids, aliases, incompatible
status/kind skips), `validate.log` and `build.log`. Baseline rows in `combined.json`
must be unchanged; only shared merging changes the staged `data/`. The command
sequence is exactly:

```bash
python3 tools/dataset.py merge --data "$RUN/data" --report "$RUN/merge-report.json"
python3 tools/dataset.py validate --data "$RUN/data"
python3 tools/dataset.py build --data "$RUN/data" --version "$N" --output "$RUN/dist" --export-output "$RUN/export"
```

The runner already performed these. Do not rerun them manually to hide a failed stage.
Append `--words /absolute/path/to/imlaei-simple.db` to all three when configured.
The strict validator has no `--strict` flag: its default enforces all relationships.
Verify current dataset HEAD equals `dataset_base_sha` and its worktree is still clean.
Check staged data/dist/export hashes against the manifest before installing. Copy
only staged `data/NNN.json`, portable `export/` files, and `merge-report.json` to
`reports/merge-release-N.json`. Build normal local `dist/` from this installed data
with `python3 tools/dataset.py build --version "$N"`; require its bytes to match
`$RUN/dist/`. Run the dataset repository's tests with saved logs and real exit codes.
Update README's entry/member counts, per-book source table and download version,
and CITATION.cff's release version (and counts if present) to match the staged release.
Keep MAINTAINING.md's build/release commands and descriptions generic; historical
proof instructions must identify their frozen releases explicitly. Keep release-pinned
count/hash/migration tests bound to that release's frozen fixture or tagged state;
do not make a new import rewrite v8's historical expectations. Current-data tests
must still validate every current entry, indexes and export coverage. Check these
metadata/test changes before the review gate, and include them in its reviewed SHA.
Stage only explicit filenames, inspect the diff, and commit locally. Do not overwrite
dirty data or copy prompts/book text into the dataset. Report before/after counts,
partial overlaps, uncertain skips and the dataset base..candidate SHA.

## Review gate and publication

Have the route's independent reviewers inspect the exact candidate SHA, affected
entries/callers and evidence. In codex-only, record the closing reviewer's model/effort
and base..reviewed SHA and wait for its explicit pass. Any revision to data, tooling,
export bytes or version invalidates the closing gate. Do not mark the gate closed
from a runner exit code or successful build. Honor the caller's no-push instruction;
remote publication stays pending when that prevents the tag/release workflow.

After the closing gate and within the caller's publication authorization, operate in
`$DATASET`. Verify clean HEAD is the reviewed SHA and release bytes still match the
manifest. Confirm version N-1 is the current live release before publishing. Use:

```bash
python3 tools/publish.py dist --after-gate
python3 tools/check_live.py --base https://mushaf.ahmadjz.tech/datasets/mutashabihat/ --artifacts dist --old-version "$((N-1))"
git tag "v$N" <reviewed-sha>
gh release create "v$N" export/mutashabihat.json export/schema.json export/LICENSE-TANZIL.txt --verify-tag --title "v$N" --notes-file "$RUN/release-notes.md"
```

The remote tag must point to the reviewed SHA before `--verify-tag`; push branch/tag
only when the invoking task authorizes it. The skill is not standing push permission.
If the release/tag already exists, inspect it and its assets first. Never move a tag
or create a duplicate release. A failed live check stops subsequent release steps.
The export files retain the pinned Tanzil notices; `export/schema.json` is the
portable schema, not the authoring schema at repository root.

Upload **export/mutashabihat.csv** with `curl` to `uploads.github.com`: `gh` times out
for CSV over this connection. The following Python snippet obtains the token without
printing it or exposing it in process arguments. It sends it to curl over stdin.
The invoking shell must export `N`; run it from the dataset repo:

```python
import json, os, subprocess
from pathlib import Path
n = int(os.environ['N'])
repo = 'ahmadjz/quran-mutashabihat'
release = json.loads(subprocess.check_output(['gh', 'api', f'repos/{repo}/releases/tags/v{n}']))
assets = [a for a in release['assets'] if a['name'] == 'mutashabihat.csv']
if assets:
    raise SystemExit('CSV asset exists: download and compare its bytes; do not overwrite automatically')
token = subprocess.check_output(['gh', 'auth', 'token'], text=True).strip()
config = 'header = ' + json.dumps('Authorization: Bearer ' + token) + '\n'
url = f'https://uploads.github.com/repos/{repo}/releases/{release["id"]}/assets?name=mutashabihat.csv'
with Path(os.environ['RUN'], 'csv-upload.json').open('wb') as response:
    subprocess.run(['curl', '--fail-with-body', '--silent', '--show-error', '--config', '-',
                    '-H', 'Content-Type: text/csv', '--data-binary', '@export/mutashabihat.csv', url],
                   input=config.encode(), stdout=response, check=True)
```

Keep `RUN` exported too. Confirm all four release assets by name/size and download
and hash each against local exports; do not call publication complete before this.
Save release id, tag SHA, live check results and asset hashes under the durable run.
Record publication/release stages in the manifest only after proofs pass, binding
them to the reviewed SHA and existing artifact hashes. No tokens in logs or commits.
