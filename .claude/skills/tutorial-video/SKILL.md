---
name: tutorial-video
description: Record one Thabit Mushaf feature on the live signed-out web app, publish it to /tutorials, and post it as a Telegram video to @thabit_mushaf.
---

Read `docs/rulings.md` R218–R220. Take the feature name and a short line about it.
Write the Arabic caption cards, title and description yourself. If this run
changes the tutorial scripts, follow the caller's review route. In codex-only,
those changes require a closed gate before VPS writes or Telegram delivery.
A finished recording goes straight to both destinations.

1. Copy [templates/run.json](templates/run.json) to an ignored
   `docs/runs/shots/tutorial-video/` work directory. Write a compact walkthrough.
   Check the live signed-out UI, choose CSS coordinates and add screen checks.
   Follow [recording.md](references/recording.md).
2. Run `python3 .claude/skills/tutorial-video/scripts/run_tutorial.py record RUN.json OUTPUT`
   from the repo root. Check the media report and representative frames in
   `OUTPUT`. This command produces a local recording.
3. Run the same script with `publish OUTPUT --after-gate HEAD_SHA` using the full
   HEAD SHA. The script checks that the tutorial code is committed and unmodified.
   A code review and gate are required only if this run changed the tutorial scripts.
   The website publishes and verifies before Telegram delivery. See
   [publishing.md](references/publishing.md) for recovery and the no-send proof.
4. Report the captured release and both verified links. Keep recordings, frames,
   run files and logs in ignored storage.
