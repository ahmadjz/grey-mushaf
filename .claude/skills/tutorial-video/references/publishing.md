# Publish a tutorial

Use the full commit SHA supplied by the closed gate. The runner requires that
commit at HEAD and checks that the publisher and poster code match it. VPS
publication, poster staging and the no-send proof are pending until closure.

`publish OUTPUT --after-gate REVIEWED_SHA` compares the recorded version and
build number with live `version.json` before any website change. If the release
has changed, capture the current one. The runner reads the deployed manifest
over SSH and appends a single entry. It uploads only that MP4. Under the website lock the
publisher verifies the snapshot hash, preserves every existing entry in order,
checks existing files in place and switches the manifest last. Public listing
and video SHA-256 readback must pass before starting Telegram.

If the live manifest changed during an append, rerun with the same output to
take a fresh snapshot. If the identical entry is already live, the runner
verifies its public media and checks for a confirmed Telegram delivery. A
conflicting filename requires a fresh recording filename. Keep the same
artifact when recovering an uncertain publication.

The laptop streams the reviewed poster and its helper over SSH into a root-owned
private run directory below `/opt/pocketbase-mushaf/telegram/tutorial-video-runs/`.
The VPS checks both script hashes and starts a detached worker in its existing
Telethon venv. Credentials, session and downloads stay on the VPS. The worker
uses the shared posting lock and existing `tutorials.json`. Only the entry
appended by the current run is eligible for a new send. Every tutorial that
preceded the append needs a confirmed row. The worker also checks the video
and caption fingerprint against all ledger rows, including rows under other
filenames. It verifies an acknowledged video before marking it sent. If
Telegram returns an animation, the worker attempts deletion, verifies absence
and stops with the message ID.

If the laptop loses its connection after staging, use
`collect OUTPUT --after-gate REVIEWED_SHA` with the saved ticket. The collector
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
   and report the evidence and any known ID. An absent ledger row for an
   already-listed entry keeps delivery blocked until a confirmed row is
   recovered.
5. After reconciling an orphan, save any available result and archive the local
   ticket. Clean only the orphan's private run directory. Rerunning `publish`
   for that recording checks the confirmed message against the existing
   website entry. `collect` can retrieve a completed worker result after a
   release change.

After the gate, run `poster-dry-run OUTPUT --after-gate REVIEWED_SHA --file mushaf-flagged-pages.mp4`
in a fresh ignored directory to test staging and ledger compatibility on an
existing video. The worker validates the private runtime, dependency lock, media
hash and caption fingerprint without creating a Telegram client. Compare the
live manifest and ledger digests before and after, then report the worker result
and temporary directory cleanup. No test accounts or channel messages are needed.
