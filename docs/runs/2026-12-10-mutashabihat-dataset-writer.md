# Mutashabihat dataset implementation — 2026-12-10

Base: grey-mushaf `9f36e066d0d1350d795ac8e8f3c125171113e626`. New sibling checkout:
`/home/ahmadjz/Documents/quran-mutashabihat`, current commit
`e5c54212046ebb17ca73e4705a9c8b003ee676f5`. Both use the existing author.
No remote was added to the new repository. No GitHub operation or VPS access was run.
All pre-existing dirty/untracked files, including both analysis/run-log files and
the page analysis, remain untouched. App integration is outside this change.

## Implementation

- New repository: CC0 legal code, README with Waqar144/QUL/book references, strict
  entry schema, four surah files containing seven verified owner-sourced entries.
  Cross-surah entries are stored once under their lowest surah. The exact R183
  family has ten members; Anfal has the two separate R182 groups.
- `quran-mutashabihat/tools/dataset.py:19`: explicit private Imlaei SQLite/ZIP input,
  read-only SQLite access, temporary ZIP extraction, no word table in Git. Original
  cell indices are preserved after excluding ayah-number rows; multi-token cells
  count once. Missing DB is an error. Schema, bounds, sources, duplicate members,
  cross-file IDs, and diff provenance/containment are checked.
- `quran-mutashabihat/tools/dataset.py:130`: deterministic verified-only build,
  word/surah indexes, schema/release versions, immutable URL, SHA-256 and byte count.
- `quran-mutashabihat/tools/publish.py:62`: the destination host revalidates the
  transferred bytes/version while holding a file lock. Versions are immutable,
  regressions fail, retries are idempotent and old releases remain. Install the
  release before replacing the pointer atomically. Staging is never routed.
- `server/pb_hooks/mutashabihat.js:16` and `mutashabihat.pb.js:2`: public explicit
  GET/HEAD allowlist for `/datasets/mutashabihat/version.json` and
  `/datasets/mutashabihat/releases/<positive-integer>/mutashabihat.json`; reject
  traversal, invalid/oversized versions and symlink components. JSON MIME,
  `nosniff`, fresh pointer and immutable release caching.
- `scripts/provision_mutashabihat.sh:1` and
  `scripts/deploy_mutashabihat_hooks.sh:1`: gated directory creation and separate
  hooks-only staged deployment, full hooks backup, hash verification and restart
  of only `pocketbase-mushaf`. No data/migration/compose/Caddy operations.

## Pre-check disposition

1. HIGH integrity — fixed: remote SHA-256/byte/version verification, immutable
   versions, flock serialization and regression rejection; interrupted, conflicting
   concurrent, corrupted-transfer and crash/retry tests pass.
2. HIGH confinement — fixed: strict allowlist and every path component checked;
   real PocketBase tests fail visibly if the binary is absent, rather than skip.
3. MED semantics — fixed: short hand-reviewed phrase fixtures cover all 27 member
   ranges; exact ten-member family and both Anfal groups asserted. All ten `diff`
   spans cite R183 explicitly; the other entries carry no unsupported `diff`.
4. MED validator — fixed: malformed/noninteger endpoints, numbers, duplicate
   members, sources/status/kind and cross-file IDs are rejected; original indices,
   combined cells and missing DB are tested.
5. MED deployment — fixed locally: hook deployment is separate from data publishing;
   real HTTP GET/HEAD, MIME, fresh version, payload/hash/bytes agreement and retained
   old release pass. Production equivalents remain pending gate.

Disputed/rejected items: none.

## Checks and evidence

All raw logs below are under ignored `docs/runs/shots/`.

- `mutashabihat-dataset-red.log`: exit 2, implementation modules absent (expected).
- `mutashabihat-http-red.log`: exit 1, all 17 new HTTP assertions fail against the
  old Flutter-shell fallback (expected).
- `mutashabihat-transport-red.log`: exit 1, SSH shell argument transport rejected;
  fixed with a stdin script and tested without contacting SSH.
- `mutashabihat-endpoint-red.log`: exit 1, integral float endpoint reached Python
  range; explicit integer type rejection added.
- `mutashabihat-live-tool-red.log`: exit 1, HTTP proof CLI absent (expected).
- `mutashabihat-style-dataset.log:2`: **28 passed**, exit 0. Command, from sibling:
  `uv run --no-project --with pytest --with jsonschema python3 -m pytest -q tests/`.
- `mutashabihat-style-http.log:2`: **17 passed**, exit 0, real PB binary set explicitly.
- `mutashabihat-style-grey.log:4`: **182 passed**, exit 0. From grey-mushaf:
  `PB_BIN="$PWD/docs/runs/shots/invite-tools/pocketbase" PROOF_IDENTIFIERS="$PWD/docs/runs/shots/mutashabihat-style-identifiers.jsonl" uv run --no-project --with pytest --with pikepdf --with jsonschema python3 -m pytest -q tests/ --basetemp="$PWD/docs/runs/shots/mutashabihat-style-pytest"`.
  The system Python has no pytest; uv supplies isolated test dependencies.
- `mutashabihat-local-live.log:1`: v1 build is 8829 bytes, SHA-256
  `a0f2b307ad59baee4adffb76e648467b56af4665be235de0a136c431093cc68a`.
- `mutashabihat-local-live.log:3`: actual seven-entry build served anonymously by
  real local PocketBase with fresh JSON GET/HEAD, byte/hash/version agreement.
- `mutashabihat-local-live.log:9`: after a temporary v2 publication, v1 still serves
  unchanged. Isolated PB/web/build directories removed; no accounts/tokens/records
  were created by this additional proof.
- Both new shell scripts pass `bash -n` and return 2 without `--after-gate`, before
  any SSH operation. Staged new-repo audit: 16 authored files, no DB/archive/source
  dataset/generated dist. New repo has no remote.

Full gate local accounts/records: identifiers and token purposes, never token
values, are listed in `shots/mutashabihat-style-identifiers.jsonl` (383 ledger rows,
184 unique record/account IDs). Cleanup is by isolated PocketBase/pytest fixture
directory removal after process shutdown, recorded per identifier. No production
accounts, tokens or records were created.

Not run: Flutter/device proofs (no app changes); production proof or previous
production release retention (first publication has no earlier version).
Pending gate: GitHub repository creation/push; VPS provisioning, hooks backup and
deployment/restart, dataset upload and live smoke checks. No VPS backup made yet.

## Closing gate fixes

- `b7a4e7197cb919c4aac45531c0c8d9a6b95d5f0d` makes publisher contention
  deterministic with events and a nonblocking real lock request, without sleeps.
  `shots/mutashabihat-lock-red.log:38` shows the expected missing
  `BlockingIOError` with locking temporarily disabled (three cases failed, exit 1).
  The publisher was restored byte-for-byte before the 28-test green run.
- `e5c54212046ebb17ca73e4705a9c8b003ee676f5` removes dataset comments and
  docstrings. The matching grey-mushaf change removes the scoped hook/script
  comments and HTTP test module docstring. Shebangs remain. All three CLI help
  outputs are byte-identical; normalized Python ASTs are equivalent.
- Final dataset and HTTP reruns are recorded above. GitHub and VPS remain pending
  the closing gate; no publishing or deployment command has run.

## Exact post-gate commands (not executed)

Only run once the closing gate covers both committed repositories. First confirm
their HEADs match the reviewed SHAs. GitHub account is explicitly `ahmadjz`.

```sh
set -euo pipefail
cd /home/ahmadjz/Documents/quran-mutashabihat
test "$(git rev-parse HEAD)" = e5c54212046ebb17ca73e4705a9c8b003ee676f5
gh auth switch --hostname github.com --user ahmadjz
gh repo create ahmadjz/quran-mutashabihat --public --source=. --remote=origin
git push -u origin main
uv run --no-project --with jsonschema python3 tools/dataset.py build --words ../Quran/assets-src/qul-v4/words/imlaei-simple.db --version 1
cd /home/ahmadjz/Documents/Quran
ssh vps sudo bash -s -- --after-gate < scripts/provision_mutashabihat.sh
bash scripts/deploy_mutashabihat_hooks.sh --after-gate
cd /home/ahmadjz/Documents/quran-mutashabihat
python3 tools/publish.py dist --after-gate
python3 tools/check_live.py --base https://mushaf.ahmadjz.tech/datasets/mutashabihat/ --artifacts dist --smoke-vps
```

For subsequent releases, pass `--old-version <previous-version>` to the last
command; v1 retention after v2 is already proven locally. Record backup path and
deployed hook hashes from the deployment script output; inspect that only the
project container restarted and that no staged files remain. No release script,
app deployment, pb_data copy/change, Caddy change or other-container operation.
