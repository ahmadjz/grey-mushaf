# Tutorial video skill plan

R218–R220 govern this workflow. The agent records one feature on the live released
reader, writes Arabic captions from the feature name and short line, then
publishes the finished video to /tutorials and @thabit_mushaf without an owner preview.

## Files

- `.claude/skills/tutorial-video/SKILL.md` follows the short import-shamela-book entry
  point. `references/recording.md` and `references/publishing.md` contain the commands,
  evidence and recovery details. `templates/run.json` holds captions, actions and checks.
- Skill `scripts/record_tutorial.mjs`, `package.json` and `package-lock.json` provide
  live-only capture with pinned Playwright and its matching Chromium. The runner installs
  dependencies under ignored storage. The recorder tests cover release input restrictions
  and scene timing.
- Skill `scripts/run_tutorial.py` records, encodes, checks media and coordinates website
  publication followed by Telegram. `scripts/stage_poster.sh` inside the skill stages the
  reviewed VPS poster and starts the worker. The separate `record` command is local.
- Repo-level `scripts/publish_tutorials.sh` enforces append-only preservation, accepts an
  expected live SHA-256, verifies old files in place and uploads only the new video for
  skill runs. `server/tutorials/manifest.json` matches the five live titles in order,
  including `mushaf-flagged-pages.mp4`. Its README links to the guarded workflow.
- Repo-level `scripts/post_tutorial_telegram.py` reuses the APK poster's private-file,
  dependency, credential and locking helpers. It keeps the existing tutorials ledger
  format, isolated from the APK data.
- `tests/test_tutorials.py`, `tests/test_tutorial_video.py` and
  `tests/test_tutorial_telegram.py` cover publisher, runner and poster behavior. No app,
  PocketBase hook or migration edits are planned.

## Flow

1. Write the Arabic captions and select live reader gestures and screen checks. Use a
   fresh signed-out Chromium context at 430 × 932 CSS pixels and scale factor 2.
   Only `https://mushaf.ahmadjz.tech/` is supported. Record `version.json` before and
   after capture. A supplied URL, local build or commit is rejected.
2. Capture timed frames with distinct tap and long-press markers. Check the expected
   screen state, then encode 860 × 1864 H.264, yuv420p, 30 fps, silent, MP4 faststart.
   Save release provenance, media probe, SHA-256 and representative frames locally.
3. After the closing gate, read the deployed manifest as raw bytes over SSH and append
   one entry, preserving the original order and metadata. Stage only the new MP4 in
   the normal skill workflow. Under the publish lock, check the raw live hash when
   supplied, require the live entries as the prefix even for legacy calls without a
   hash, and verify historical files in place. Match the hook's UTF-16 limits before
   promotion. Verify SHA-256 and immutable names, switch the manifest last, and check
   the public listing and served video bytes before staging the poster.
4. Stream the reviewed poster and its reviewed helper over SSH into a fresh
   root-owned private run directory under `/opt/pocketbase-mushaf/telegram/tutorial-video-runs/`.
   Verify both code hashes and run a bounded detached worker with the existing VPS
   venv. Pass the filename, recording SHA-256 and probed duration. The worker reads
   the deployed entry and video. Credentials, session and Telegram downloads stay
   on the VPS and errors omit sensitive exception text.
5. Under the shared `post.lock`, require a valid existing `tutorials.json` and matching
   bot and channel. Preserve the existing fingerprint of video bytes followed by the
   HTML caption. Fsync a pending entry before sending. Use a bold escaped title,
   escaped description and «كل الشروحات: https://mushaf.ahmadjz.tech/tutorials».
   Send with explicit video attributes, `nosound_video=True`, `supports_streaming=True`
   and `parse_mode='html'`. Verify rendered text and bold entity, video metadata,
   streaming and downloaded bytes before marking the message sent.
6. If Telegram returns an animation, delete that new message and verify it is absent.
   Keep the reconciliation state and stop even if deletion succeeds. A failed
   removal, incomplete acknowledgement or changed fingerprint never causes a resend.
7. Save website and Telegram results. Resume from matching website readback without
   re-appending. A known worker ticket can be collected after an SSH disconnect.
   Remove its temporary VPS directory after collection and preserve the ledger.

## Red-first tests and proofs

- Record failing publisher cases before implementing the guard. Test omission with
  both matching and absent hashes, concurrent stale snapshots under the lock,
  a successful new-file-only append, unsafe historical files and the UTF-16 boundary.
- Test live-only input, CSS viewport and timeline, media-profile and faststart
  failures, website-first ordering, append-only candidates and recording isolation.
- Fake Telethon transport covers legacy ledger rows, missing or malformed state,
  destination mismatch, durable pending state, lost acknowledgement, escaped HTML,
  wrong bold entity, secret-bearing auth failures, removal success and failure,
  and a dry run with no client or state change.
- Run the recorder checks and `python3 -m pytest -q tests/` from the repo root with
  PocketBase 0.40.4 available. Save logs under ignored `docs/runs/shots/`.
- Record a local sample of an existing feature such as reveal from the live site.
  Keep the MP4, probes, provenance and up to two representative downscaled previews
  under ignored storage. Exercise website publication in a temporary local directory
  and Telegram against the fake transport. The sample never goes to either destination.
- VPS website publication, poster staging and no-send dry run are pending gate.
  After closure, dry-run the staged poster with an existing live video. Compare the
  live manifest and ledger digests before and after, verify dependency and script
  hashes, media and caption fingerprint, then collect and clean the temporary run.
