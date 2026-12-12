---
name: tutorial-video
description: Record one Thabit Mushaf feature on the live signed-out web app, publish it to /tutorials, and post it as a Telegram video to @thabit_mushaf.
---

Read `docs/rulings.md` R218–R220. Take the feature name and a short line about it.
Write the Arabic caption cards, title and description yourself. Use the caller's
review route and closing gate. In codex-only, VPS writes and Telegram delivery
wait for a closed gate. A finished recording goes straight to both destinations.

1. Copy [templates/run.json](templates/run.json) to an ignored
   `docs/runs/shots/tutorial-video/` work directory. Write a compact walkthrough.
   Check the live signed-out UI, choose CSS coordinates and add screen checks.
   Follow [recording.md](references/recording.md).
2. Run `python3 .claude/skills/tutorial-video/scripts/run_tutorial.py record RUN.json OUTPUT`
   from the repo root. Check the media report and representative frames in
   `OUTPUT`. This command produces a local recording.
3. After the closing gate, run the same script with
   `publish OUTPUT --after-gate REVIEWED_SHA`. The website publishes and verifies
   first, then the VPS worker verifies the Telegram video. See
   [publishing.md](references/publishing.md) for recovery and the no-send proof.
4. Report the captured release and both verified links. Keep recordings, frames,
   run files and logs in ignored storage.
