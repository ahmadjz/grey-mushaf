# Publish a tutorial

Use the full commit SHA supplied by the closed gate. The runner requires that
commit at HEAD and checks that the publisher and poster code match it. VPS
publication, poster staging and the no-send proof are pending until closure.

`publish OUTPUT --after-gate REVIEWED_SHA` reads the deployed manifest over SSH
and appends a single entry. It uploads only that MP4. Under the website lock the
publisher verifies the snapshot hash, preserves every existing entry in order,
checks existing files in place and switches the manifest last. Public listing
and video SHA-256 readback must pass before starting Telegram.

If the live manifest changed, rerun with the same output to take a fresh
snapshot. If the identical entry is already live, the runner verifies its
public media and continues with Telegram. A conflicting filename requires a
fresh recording filename. Keep the same artifact when recovering an uncertain
publication.

The laptop streams the reviewed poster and its helper over SSH into a root-owned
private run directory below `/opt/pocketbase-mushaf/telegram/tutorial-video-runs/`.
The VPS checks both script hashes and starts a detached worker in its existing
Telethon venv. Credentials, session and downloads stay on the VPS. The worker
uses the shared posting lock and existing `tutorials.json`. An acknowledged
video is verified before marking it sent. If Telegram returns an animation, the
worker attempts deletion, verifies absence and stops with the message ID.
Pending or removed-animation entries require reconciliation before a resend.

If the laptop loses its connection after staging, use
`collect OUTPUT --after-gate REVIEWED_SHA` with the saved ticket. The collector
saves the worker result locally and removes its VPS run directory after exit.
A pending ledger entry can only be resolved using the actual channel and ledger
evidence. Report any known message ID and stop automatic retries.

After the gate, run `poster-dry-run OUTPUT --after-gate REVIEWED_SHA --file mushaf-flagged-pages.mp4`
in a fresh ignored directory to test staging and ledger compatibility on an
existing video. The worker validates the private runtime, dependency lock, media
hash and caption fingerprint without creating a Telegram client. Compare the
live manifest and ledger digests before and after, then report the worker result
and temporary directory cleanup. No test accounts or channel messages are needed.
