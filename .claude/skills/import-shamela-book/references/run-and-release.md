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

Start all long work with `launch_import.py CONFIG --stop-after scrape|pilot|batches`
(or omit `--stop-after` for build). It creates a new session with a durable supervisor,
`pid`, append-only `stdout.log`, and atomic `status.json` (`starting`, `running`,
`completed`, `failed`, `interrupted`, with child exit code). Duplicate launches are
refused by an inherited lock. A successful launcher exit means only that it started.
Inspect status without replaying the full log; read at most 50 new log lines per poll.
To stop deliberately, SIGTERM the supervisor PID; it terminates the child process
group and writes interrupted status. SIGKILL/power loss cannot write a terminal status:
inspect recorded supervisor/child PIDs and locks before resuming; never delete a lock
file to bypass an active process. Prior session statuses are archived on relaunch.

### Inspect without changing the snapshot

Every file under `snapshot/` is pinned, including newly created files. Run Python
inspection with `python3 -B` (or `PYTHONDONTWRITEBYTECODE=1`) **before** importing
anything from `snapshot/tools`; an ordinary import can create `__pycache__/*.pyc`
and correctly cause the next launch to fail its immutable-snapshot check. The runner
already disables bytecode for its subprocesses. Write inspection reports outside
`snapshot/`, and use fail-fast shell commands (`set -e`) so a failed pre-launch check
cannot fall through to a launch.

For a failed immutable-snapshot check, first confirm terminal status and acquire both
`.launch.lock` and `.lock` nonblockingly while diagnosing/recovering. Compare the
complete snapshot file hashes to `manifest.snapshot_hashes`, and separately compare
the regular-file contents of `snapshot.tar` to those pinned hashes. Confirm the
dataset remains clean at `dataset_base_sha`. Never change the manifest's expected
hashes or exclude caches from integrity checks to make the run pass.

If the only differences are extra inspection-created bytecode files and all pinned
files and archive contents match, preserve those extras and their metadata under
`recovery/` outside the snapshot, remove only the diagnosed extras from `snapshot/`,
and require an exact hash/file-set match before releasing the locks and relaunching
the identical config. Preserve existing checked batches. For changed/missing pinned
files, restore the exact pinned bytes from a verified archive or start a new run;
never continue from uncertain evidence. After launch, verify `status=running`, the
recorded child is alive, and the active batch attempt log grows across two bounded
observations. The launcher's success alone does not establish pipeline progress.

To resume after interruption, relaunch the identical config. A valid extraction is reused
when only its checker was interrupted. The checker always starts a new conversation.
Changing the reviewed profile, book bytes, prompts, runner, model/effort, external word table or extraction
bytes invalidates dependent checks. Altered checked bytes trigger a fresh check.
Changing the resolved book id requires a new run, before scraping or reusing raw pages.
Completed downstream stages are cleared before work starts; combine/merge/validate/
build run again only after every current batch is checked. A changed dataset HEAD
requires a **new run**, never transplant old checked files or edit manifest hashes.
Zero-exit malformed JSON, invalid schema/cells, incomplete coverage and candidate
checked rows count as failures too. Each fingerprint retains numbered attempt logs
and model JSON, including invalid bytes; `extract.log`/`check.log` point to the latest
copy. The pinned real validator checks cells/schema before marking each attempt
successful; overlap relationships are deferred to R212 consolidation.
Two failures of the same command/input stop retries: inspect the saved log and resolve
the cause before a new run. Do not launch concurrent writers into the same run.

Optional argv arrays `scrape_command`, `codex_command`, `dataset_command`, `preflight_command` support local
test transports; defaults use the real scraper, `codex`, and dataset CLI. They receive
arguments as arrays, never through a shell. Production configs should omit overrides.
`--stop-after scrape`, `--stop-after pilot` (first batch) and `--stop-after batches` allow intermediate inspection. A
model fragment uses `entries` plus per-page `coverage`; the checker adds `verdict` and
one `review` per surviving entry. A skipped item has its own locator and reason.
Owned discussions start inside the batch; read past its end to finish them. Generic
page counts alone do not prove semantic completeness: reviewers inspect coverage,
skips, citations, cross-boundary discussions and cell-word evidence.

## Recheck before publication

When review calls for another independent check of a completed extraction, create a
new run in the same book's `import/` directory. Copy its config, set a new `run` and
set `recheck_from` to the original run name. Keep the release version, book edition,
profile, evidence probe and batch boundaries. Set the current checker model and effort.
Optional `recheck_notes` maps Shamela page IDs to reviewer leads for those batches.

Use the original clean dataset base. If the dataset branch already has a local
candidate, create a clean detached dataset worktree at the source manifest's
`dataset_base_sha`, point the recheck config's `dataset_repo` at that worktree, and
keep the candidate branch in place. The v8 base, for example, supplies all earlier
books' highlights for a corrected release 9.

Launch the new config through `launch_import.py` as usual. The runner pins the source
manifest and copies its book, extraction fragments and prior checked outputs into
`recheck-inputs/`. It verifies their file hashes and the exact dataset snapshot.
An external word table requires a pinned matching hash in the source manifest.
Only the checker is preflighted and run, in fresh sessions under the current prompt.
Each checked file audits every previous highlight cell and skip before the runner
will combine, merge, validate and build. Inspect `status.json` and the manifest's
`recheck` receipt. Resume with the identical recheck config after interruption.

Replace the unpublished candidate with one commit whose parent is the pinned
dataset base. First verify the local candidate's lineage and check that its data,
exports and report match the run that produced it. Install and stage the full
corrected authoring, export and report results and update the release metadata.
For a branch containing only the unpublished candidate commits after the pinned
base, record the staged tree with `git write-tree`, then use `git reset --soft <base>`
and commit the staged tree. Verify the new commit has that tree, its parent is the
pinned base, and the base-to-candidate log contains one commit. Scan that diff for
local paths and have the closing reviewer cover the replacement SHA.

### Replay specific review corrections locally

For findings already independently checked against the book, keep a corrections
JSON alongside the completed recheck in the ignored import directory. Pin
`source_manifest_sha256`. Record the finding, printed and Shamela pages, and
quoted evidence in the JSON, and update the affected entry, review and audit
rows through its `replacements` list. Each replacement names a string `batch`,
a `path` of JSON field names and zero-based array indexes, and the exact
`before` and `after` values. Record partial restorations with a distinct locator
for the remaining skip.

```bash
python3 -B .claude/skills/import-shamela-book/scripts/replay_review.py \
  "$SOURCE_RECHECK" "$CORRECTIONS" "$NEW_RUN_NAME"
```

The replay verifies the source manifest, checked batches, book inputs and
pinned dataset snapshot, then writes corrected checked files and the corrections
receipt into a new ignored sibling run. Legacy skip receipts get an explicit
restoration flag from their audited entry links. The current schema, cell and
recheck validators run before the usual combine, merge, validate and build.
Combine removes repeated Shamela page citations from imported locators before
assigning contribution IDs. The replay manifest pins the corrections, source
batches, corrected batches and output hashes. Keep the source run and the
replay together for inspection. Install the replay artifacts using the same
byte comparison and test proofs as any other recheck.

## Preflight and book profile

Before a real run, use `gh auth status` interactively (do not save token-bearing
output), `gh api user --jq .login`, and `git -C "$DATASET" remote -v` to confirm the
intended account/repository; inspect the Git transport's identity too if it differs
from gh. Do not fetch/print a token for preflight. Configure `github_account` and
`expected_base` (previous tag such as v8, or full SHA). The runner refuses a dirty
checkout or a different HEAD. It saves a fingerprinted receipt only after the actual
GitHub login matches and both configured CLI models answer `PREFLIGHT_OK` in fresh
read-only CLI processes. Transport overrides are for fixtures only. Two failed
preflights stop; never edit manifest counters to bypass this.

Scrape first, then fill `profile` in config. `author_start` is the first author-text
page id; `editor_ranges` are inclusive page-id pairs (empty means none).
`discussion` explains start markers, editor notes and continuations. `volumes` must
cover every page id exactly once in order, with `from`, `to`, `label`, `printed_pages`
(including resets), and `evidence` equal to the sorted unique first/last ids. A null
raw volume is unknown: resolve it using front matter/printed pages in this mapping,
not by changing old caches or defaulting to volume 1. Check the first and last page
of the whole book and each volume. Profile changes invalidate extraction and checks.

Set `evidence_probe.pages` to selected real raw page ids and `evidence_probe.cells`
to `{ayah, word}` requests. Launch `--stop-after pilot`; inspect both processes'
reported parsed metadata, SHA-256 of raw HTML and exact Tanzil cell token lists.
The runner computes expected answers independently; a missing/wrong report fails the
attempt. This is the Phase B sandbox-access proof, not fulfilled by fixture tests.
Relaunch without `--stop-after` only after inspecting the pilot coverage/probe.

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
Verify the dataset worktree is clean and its HEAD matches the pinned base or the
unpublished candidate as described under Recheck before publication.
Check staged data/dist/export hashes against the manifest before installing. Inspect
**every** changed authoring file, including existing baseline files and emptied files:
R212 can retire baseline ids and move their evidence into another surviving entry.
`import-id-map.json` maps fragment ids to stable contribution ids;
`merge-report.json.import_evidence` uses run-relative fragment paths and maps
original coverage/review ids to final ids
(including multiple targets for contained sets). Inspect `removed_to_final` and
`source_aliases`, longer ranges, unioned highlights, distinct notes and citations.
Install the **full** staged `data/` result (including empty files and any removals),
the full portable `export/` result, and `merge-report.json` to
`reports/merge-release-N.json`. Build normal local `dist/` from this installed data
with `python3 tools/dataset.py build --version "$N"`; require its bytes to match
`$RUN/dist/` and its rebuilt `export/` to match `$RUN/export/`. Rehash installed data
and exports against manifest.artifacts, including filenames; a partial copy fails. Run the dataset repository's tests with saved logs and real exit codes.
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
manifest. Inspect the live version/bytes and remote tag/release before any mutation. Apply the
recovery matrix below; version N-1 is the normal starting point, not the only safe
restart state. For a fresh publication use:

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

### Publication recovery matrix

| Observed state | Required action |
| --- | --- |
| Live N−1, no vN | After gate/authorization, publish N; check live bytes and old N−1 still downloadable before tag/release. |
| Live N with matching manifest/reviewed bytes | Skip publish; run check_live against local dist with `--old-version N−1`, then continue missing tag/assets. |
| Live N with differing bytes, or another version | Stop; preserve evidence and obtain a ruling. Never overwrite or roll back automatically. |
| vN exists at reviewed SHA | Reuse it; verify remote peeled commit SHA. Never move/recreate the tag. |
| vN exists at a different SHA | Stop; no tag movement or force. |
| Release exists, some assets missing | Download/hash every existing named asset. If all match, upload **only missing** files; use the CSV fallback below for CSV. |
| Existing asset differs or duplicate names exist | Stop; do not clobber, delete or hide the mismatch. |
| All four assets and live N match | Save proofs and record completion; do not republish or create another release. |

Use `git ls-remote --tags origin "refs/tags/v$N" "refs/tags/v$N^{}"` for the remote
tag commit (peeled SHA for annotated tags), and `gh api
repos/ahmadjz/quran-mutashabihat/releases/tags/v$N` for release inventory. Save bounded
non-secret metadata; download existing assets to the ignored run and compare SHA-256
with all four committed `export/` files. For an existing release use `gh release upload
"v$N" <explicit-missing-non-CSV-file>` only after that comparison; no `--clobber`.
The branch/tag must be authorized and present remotely before `gh release create
--verify-tag`. A local commit/gate never supplies push permission. If no push is
allowed, stop with publication pending; do not attempt a workaround.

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

## Explanation backfill

Set mode to `explanations-backfill` and pin a clean dataset commit containing the
new tooling and original authoring rows. Set `backfill_base` to the release tag to
check that its authoring tree is identical. Record `explanation_edition` with
`allow_author_quotes`, `rights_basis`, `edition_evidence` and `author_boundaries` per edition. Populate the
new run's `book/raw/` from the local cache before scrape. Reparse and verify terminal
evidence. Set `pilot_page` to a page in a batch owning pinned citations and run the
normal launcher with `--stop-after pilot`. The two independent processes must
produce at least one checked explanation for the pilot to complete.

Quote evidence uses two inclusive Shamela page IDs. Repeat the page for a
single-page quote, for example `[223, 223]`. Keep that instruction in the reviewed
profile when adapting the example config.

Ownership is by the citation's earliest Shamela page. Check continuation pages
even across the batch boundary. Each exact (entry ID, citation ID) appears once
with checked explanations or a specific located exclusion. One discussion can
supply independently scoped evidence to several entry/citation pairs.
Both backfill and regular imports require this reconciliation. A quote that extends
past the pinned span needs checked evidence linking it to the same discussion.
It must start on the citation's last page or the immediately following page,
finish on that following page, and end before the next numbered item or مسألة.
An obvious OCR fix needs the original text, corrected text and page evidence in
the checked result. Token counts must match and each token may change by at most
two characters. For a Qur'an quotation, name the precise ayah reference in the
evidence and match the pinned Tanzil spelling of the corrected word. The
independent checker alone judges the summary's semantic fidelity, including
whether it preserves the author's uncertainty. The runner requires the
checker's affirmative qualifier attestation for every accepted explanation.
Run `python3 .claude/skills/import-shamela-book/scripts/run_import.py /path/to/dataset --scan-quotes`
to review spelling differences in aligned verse fragments across the authoring
data. The JSON reports the entry, citation, zero-based explanation index, ayah
and word spellings. Read each lead against the pinned book before changing a
quotation. Alignment also surfaces historical spellings, alternate readings,
and prose that resembles verse wording.
`backfill.json` contains only checked public additions after full reconciliation.
A completed book stage builds from the immutable baseline and asserts every other
entry field is identical. Consult the edition profile and retained checker reviews
when assessing inline editorial inserts and the faithfulness of Arabic summaries.

To assemble the release locally after all books complete, put an assembly config in
a separate ignored run directory. It contains `dataset_repo`, the full
`expected_base` SHA, `version` and `backfill_runs` (Shamela book IDs mapped to absolute
completed run directories). Run `python3 scripts/run_import.py CONFIG --assemble-backfills`
using the skill's script path. It verifies run identity and checked overlay hashes,
applies all books to the common data snapshot, validates and builds the single release
candidate. Use a new assembly directory when any pinned input changes.
