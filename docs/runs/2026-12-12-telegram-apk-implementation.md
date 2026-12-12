# Telegram APK Phase A — implementation

Mode codex-only; sensitive (bot token and api_hash). Writer Sol high; later reviewers
Astra medium and Sol medium; closing gate Opus medium. Gate has not closed.

Start bases: grey-mushaf `3a80092c0a827c3f1e2b20f80b801b3ae16daf82` (clear-marks had
committed after the plan), vps-infra `6e103b7c9e59403714d50002c4cb8e313de91c7f`.
Existing dirty skill files, analysis/run files and `pic/` were left alone. Phase B
and all app files are outside this change. No push, VPS mutation or Telegram login/post.

## Behavior

After the website PATCH returns 200, both publisher branches call the same fixed
root-owned `/opt/pocketbase-mushaf/telegram/post_telegram.py`. Its SHA-256 must match
the release commit's staged poster. Requirements must match the release lock and
the installed dependency marker. No uploaded script is executed.

Private random per-invocation input directories live under
`/opt/pocketbase-mushaf/publish-staging/`; laptop website publications share the
publish lock. Any mirror failure retains the APK and changelog there and prints
the recovery path/command. A failed final config GET cannot turn a successful PATCH
into a failed release. Failed PATCH remains nonzero and never invokes the mirror.

The system-Python preparation phase durably saves `release.apk` and `record.json`
under `/opt/pocketbase-mushaf/telegram/releases/<version>/` before execing the venv.
The record includes the caption, payload digest, random_id, identity and delivery
state; no redundant caption/changelog archive. Retry requires no PATCH or rebuild.
The shared poster lock, atomic fsynced records, fixed bot/channel identities and
durable random_id prevent ordinary duplicate sends. Every retry reuploads the file
with the same random_id. Lost acknowledgement or RANDOM_ID_DUPLICATE without a
message mapping remains pending: check the channel, then retry; never invent a
confirmation or replace the random_id. Server deduplication is not an unlimited
exactly-once guarantee.

The complete poster process, including lock acquisition, preparation, worker exec
and RPCs, has a 15-minute timeout plus a 5-second kill grace. Session files/SQLite
sidecars and all parents are checked; exceptions and library logging expose no
credential values. Secrets are parsed as data, never exported or passed in argv.

## Local checks and evidence

Evidence is gitignored under `docs/runs/shots/telegram/`:

- `poster-red.log`: exit 1, missing poster and absent integration/readback behavior.
- `page-red.log`: exit 1, exact Telegram link absent; `page-green.log`: 1 passed.
- `record-red.log`: exit 1, edited caption reached transport before digest validation.
- `faults-green.log`: initial 32 passed; page skipped there because PB_BIN was not set.
- `all-tests.log`: first full run with PocketBase 0.40.4: 244 passed, 1 failed because
  that Python environment lacked Playwright. No test/analyzer rule was weakened.
- `all-tests-green.log:5`: final full run with PB_BIN and the existing browser-capable
  environment: **247 passed**, exit 0 (70.73 seconds). Includes isolation/rule tests.
- `shell-syntax.log`: bash syntax gate, exit 0.
- `python3144-venv.log`, `python3144-install.log:1`: exact Python 3.14.4 proof **not run**:
  managed Python download did not finish within the bounded wait (exit 124); cancelled.
  VPS installation/import remains pending gate. `python3145-install.log` records the
  separate local 3.14.5 hashed install/client/raw-constructor smoke result; no authentication.
- `capture.log`, `app-phone.png`: actual local PocketBase `/app`, phone 430×932;
  inspected one screenshot. Temporary server/data/web directory removed.
- `proof-identifiers.jsonl`, `capture-identifiers.jsonl`: local test account/record
  identifiers and cleanup descriptions. Tokens are never recorded. Local fixtures
  stop PocketBase and remove isolated data; no VPS/Telegram proof identities created.

No substantive blind pre-check item was rejected. Per the supplied scope direction,
there is no separate infra staging test, deployment framework, daemon or automatic
Bot API fallback. The raw random_id send helper is under 30 lines. The infra change
is only its Quran staging list. The /app test runs through actual PocketBase.

## Deployment procedure — PENDING CLOSING GATE, do not run yet

Use the exact two reviewed commit SHAs supplied by the closing gate. Never deploy
working-tree files or rerun the broad vps-infra setup. Scope: venv + dependency lock,
fixed poster, app_config.js + restart **only pocketbase-mushaf**, and job.sh.
Never copy, restore, remove or recreate pb_data, releases, bot.session or its sidecars.

1. Extract the reviewed files using `git show SHA:path` into a local temporary
   directory: poster, telegram-requirements.txt, app_config.js, and the infra job.sh.
   Generate SHA256SUMS. On `ssh vps`, reject symlink or writable/non-root parents
   for `/opt/pocketbase-mushaf`, `/srv/mushaf.ahmadjz.tech/pb_hooks` and
   `/usr/local/lib/build-release`; create a root 0700 temporary incoming directory
   under `/opt/pocketbase-mushaf`. Copy only those files and checksum them remotely.
2. With umask 077, create/verify the root 0700 telegram directory (do not chmod an
   untrusted existing directory). Acquire `/opt/pocketbase-mushaf/publish.lock`
   then `telegram/post.lock`, rejecting symlinks. Wait for in-flight release work.
   Back up only existing code, requirements, dependency marker, app_config.js and
   job.sh into the private incoming directory; record which did not exist.
3. If missing, install **python3.14-venv** (not system pip). Create the fixed runtime:

   ```sh
   umask 077
   python3 -m venv /opt/pocketbase-mushaf/telegram-venv
   /opt/pocketbase-mushaf/telegram-venv/bin/python -m pip install --require-hashes -r "$incoming/telegram-requirements.txt"
   /opt/pocketbase-mushaf/telegram-venv/bin/python -c 'import sys,telethon; print(sys.version.split()[0], telethon.__version__)'
   ```

   Require Python 3.14.4 on this VPS and the pinned Telethon version. No Telegram
   authentication occurs during this smoke check. Install poster/requirements as
   root 0600 at `telegram/post_telegram.py` and `telegram/requirements.txt`;
   atomically write its SHA-256 to root 0600 `telegram/requirements.sha256` only
   after pip/import succeed. Do not copy or print telegram.env.
4. Install the verified app_config.js atomically at
   `/srv/mushaf.ahmadjz.tech/pb_hooks/app_config.js` (0644). Install only the reviewed
   job.sh at `/usr/local/lib/build-release/job.sh` (0755). Restart pocketbase-mushaf,
   then bounded health/config and `/app`, `/app/` checks; verify exact Telegram link,
   normal APK/browser links and updater download_url. Compare deployed file hashes.
5. On deployment failure, restore **code/dependencies only**: restore saved hook/job/
   poster/requirements/marker, reinstall the previous hashed dependency lock if it
   existed, restart pocketbase-mushaf and check health. On a first-install rollback,
   remove only newly introduced runtime code/dependency files. Preserve every release
   record/APK and session/sidecar, including ones created since deployment. No full
   directory rollback of telegram and no restore of pb_data. Keep the backup path
   in the post-gate run record. Release locks before calling the poster.

## Post-gate proof/retry

Post the same signed published APK once with its Arabic changelog. Retry and prove
no second post; download the channel document and compare source/site/channel SHA-256.
Verify signer and installation over 1.0.11 on an available Android target. Report
these as pending gate until actually run. No throwaway public post is needed.

For prepared releases, bounded mirror-only retry:

```sh
timeout --signal=TERM --kill-after=5s 15m python3 -I /opt/pocketbase-mushaf/telegram/post_telegram.py --retry VERSION
```

If preparation failed, use the exact retained-input command printed by the publisher
after repairing the runtime/storage problem. It does not PATCH PocketBase. Delete
only that specific input directory after confirmation; remove its auth-header on
every exit. For uncertain delivery check the channel before retrying; do not edit
the random_id or mark an unverified message confirmed.

## Final handoff

Full Python and shell gates passed; exact 3.14.4/VPS, real Telegram upload/download
and Android installation proof remain pending gate. Phone screenshot is local only.
The requested starting a803392 had advanced through clear-marks commits to 3a80092
before implementation; review the writer-only range starting at 3a80092. No substantive
pre-check findings rejected. Phase B is deferred and no app file was touched.

## Step 7 — agreed review fixes

The publisher now compares an existing Telegram version's APK digest and caption
before authentication/PATCH, under the publication lock. It invokes only the
verified fixed poster, with a bounded `--check-publication` command that needs
neither credentials nor the venv. The poster shares the existing-record validation
between this check and preparation, including saved APK and payload integrity.
An incompatible or unreadable record refuses publication with a nonzero exit;
transport/runtime failures after a successful PATCH still leave the website valid.

The whole-flow tests run both publisher branches through the real preparation,
venv exec and worker with an offline Telethon substitute. Only copied deployment
paths/ownership constants and the test worker launcher differ; production has no
fake-transport switch. Tests prove success, send failure with APK/changelog retained
and auth-header removed, then `--retry` from durable inputs after deleting the
original build artifact, without another PATCH/build. Pending and confirmed
versions reject changed bytes/notes, while unchanged publication remains allowed.

Concurrent retries use a barrier and events, including observed lock contention
before releasing the first send. The acknowledgement-loss fake records server
acceptance by random_id before raising; retry returns the same message mapping,
and the ledger contains exactly one accepted message.

Local evidence under `docs/runs/shots/telegram/`:

- `step7-red.log`: exit 1, **2 failed, 42 passed**; both changed-payload tests
  observed website publication and exit 0 before the fix.
- `step7-targeted-green.log`: exit 0, **44 passed** after implementation.
- `step7-all-tests.log`: exit 0, **257 passed**, PocketBase enabled, no skips.
- `step7-final-all-tests.log`: exit 0, **257 passed in 75.46s**, no skips,
  after tightening the concurrency assertion to require actual lock contention.
- `step7-bash.log`: exit 0, `bash -n scripts/publish_apk.sh scripts/release_vps.sh`.

`step7-proof-identifiers.jsonl` and `step7-final-proof-identifiers.jsonl` list
local PocketBase account/record identifiers and fixture cleanup, with token purposes
identified by account and no values retained. Fixtures stopped their local servers
and removed isolated data. `step7-offline-identifiers.jsonl` lists every simulated
release random_id/message ID from these four runs and its removal; those release
folders/APKs and offline acceptance ledgers were removed. The fake bot ID is 123,
fake channel ID 456, and fake message ID 42; no real Telegram identity/token was
created or used.

No app, infra repository, VPS or real Telegram changes. Existing dirty app/skill/run
files were left alone. Exact Python 3.14.4, VPS deployment, real channel upload/
download comparison and Android installation remain pending gate.

## Closing isolation fix

Publisher Python calls and the printed retry use `-I`, including changelog helpers
so dry-run is isolated too. Worker exec uses `-I` and drops every `PYTHON*`
environment variable. Removed the requested two-line publication comment. Neither
the missing-record rerun nor concurrent manual recovery behavior was changed.

Evidence under `docs/runs/shots/telegram/`: `closing-isolation-red.log` records
3 intended failures (hostile sitecustomize executed in dry-run/check; worker argv
was not isolated). `closing-isolation-targeted.log`: 53 passed, exit 0.
`closing-isolation-all-tests.log`: 260 passed in 78.28s, exit 0, PocketBase enabled,
no skips. `closing-isolation-bash.log`: bash syntax passed, exit 0. Scoped diff
check passed. `closing-proof-identifiers.jsonl` lists local PocketBase identifiers,
token purposes and fixture cleanup; `closing-offline-identifiers.jsonl` lists
simulated release/message identifiers and cleanup. All three isolated pytest base
directories were removed. VPS/real Telegram and exact Python 3.14.4 remain not run,
pending gate; existing dirty files were left alone.
