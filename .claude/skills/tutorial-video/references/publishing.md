# Publish a tutorial

Pass the full HEAD SHA. The runner checks that the tutorial code is committed and
unmodified. If this run changed the tutorial scripts, wait for the review gate to
close before VPS publication, poster staging or the no-send proof.

`publish OUTPUT --after-gate HEAD_SHA` compares the recorded version and
build number with live `version.json` before any website change. If the release
has changed, capture the current one. The runner reads the deployed manifest
over SSH. A no-send VPS preflight checks the live manifest and the candidate
against the Telegram ledger before upload. The publisher then uploads the
candidate MP4. Under the website lock it verifies the snapshot hash, preserves
every existing entry in order, checks existing files in place and switches the
manifest last. Public listing and video SHA-256 readback must pass before
starting Telegram delivery.

If the live manifest changed during an append, rerun with the same output to
take a fresh snapshot. The runner saves `website-append.json` before the website
switch. Keep the original output directory. If its entry and video hash match
the publication, the runner can resume a first Telegram attempt after an
interruption during website readback or poster staging, even after an app
release change. Without the matching append record, an existing entry requires
a confirmed Telegram delivery. A conflicting filename requires a fresh filename.

The laptop streams the reviewed poster and its helper over SSH into a root-owned
private run directory below `/opt/pocketbase-mushaf/telegram/tutorial-video-runs/`.
The VPS checks both script hashes and starts a detached worker in its existing
Telethon venv. Credentials, session and downloads stay on the VPS. The worker
uses the shared posting lock and existing `tutorials.json`. A new send requires
the original output for that website append. Every tutorial that
preceded the append needs a confirmed row. The worker also checks the video
and caption fingerprint against all ledger rows, including rows under other
filenames. It verifies an acknowledged video before marking it sent. If
Telegram returns an animation, the worker attempts deletion, verifies absence
and stops with the message ID.

If the laptop loses its connection after staging, use
`collect OUTPUT --after-gate HEAD_SHA` with the saved ticket. The collector
saves the worker result locally and removes its VPS run directory after exit.
If the wrapper exited without a result, collection reports an orphan and keeps
the ticket and remote directory for recovery.

### Reconcile an uncertain delivery

1. Keep the original recording and ticket. Read the worker log and
   `tutorials.json` on the VPS. For an orphan, allow the detached command's
   900-second timeout and 5-second kill grace to pass from the worker start
   before touching its state. Check that the worker has exited and take the
   shared `post.lock` before backing up or editing the ledger.
2. Inspect `@thabit_mushaf` using the recorded message ID. If the ID is missing,
   search channel posts around the attempt by title and filename. Confirm the
   destination and compare the candidate's rendered Arabic caption, bold title,
   filename, streaming video attributes, duration and downloaded SHA-256 with
   the original recording. Keep any media verification downloads on the VPS.
3. If the verified video is present, restore or complete its ledger row as
   `sent` with that message ID, the verified bot and channel IDs,
   `nosound_video: true`, and the SHA-256 of the video bytes followed by the
   UTF-8 HTML caption. Preserve the other rows. Apply the update atomically
   under the lock and keep the ledger private (mode 0600).
4. If the matching post is an animation, delete that message by ID and verify
   its absence before recording `deleted-animation` with the same ID. If the
   post is missing, ambiguous or cannot be verified, preserve the pending row
   and report the evidence and any known ID. After a worker result has been
   collected, recover any missing ledger row before resuming the delivery.
5. After reconciling an orphan, save any available result and archive the local
   ticket. Clean only the orphan's private run directory. Rerun `publish` with
   the original output. It verifies a confirmed message or resends the same
   entry after a verified `deleted-animation` row. A deletion row for another
   required tutorial blocks delivery until that tutorial is reconciled.

Run `poster-dry-run OUTPUT --after-gate HEAD_SHA --file mushaf-flagged-pages.mp4`
in a fresh ignored directory to test staging and ledger compatibility on an
existing video. The worker validates the private runtime, dependency lock, media
hash, caption fingerprint and confirmed ledger rows without creating a Telegram
client. Compare the live manifest and ledger digests before and after, then
report the worker result and temporary directory cleanup. No test accounts or
channel messages are needed.
