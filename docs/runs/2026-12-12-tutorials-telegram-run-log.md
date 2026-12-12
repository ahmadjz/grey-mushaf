# Tutorials Telegram publication — 2026-12-12

- Owner-authorized publication to `@thabit_mushaf`, one video per message in the live manifest order.
- Ran `/tmp/post_tutorials_telegram_20261212.py` on the VPS using the existing Telethon bot credentials, session and venv, holding `/opt/pocketbase-mushaf/telegram/post.lock`. Video uploads and verification downloads stayed on the VPS.
- Captions use the escaped manifest title in bold, description, and `كل الشروحات: https://mushaf.ahmadjz.tech/tutorials`, separated by blank lines; parsed as HTML. All videos have `supports_streaming=True`.
- Atomic, fsynced state: `/opt/pocketbase-mushaf/telegram/tutorials.json`, verified root-owned `0600`. Stores each filename and message ID; persists pending sends before submission and refuses uncertain retries to prevent duplicates. The worker survives SSH disconnection.

| File | Message ID | Link |
| --- | --- | --- |
| mushaf-reveal.mp4 | 7 | https://t.me/thabit_mushaf/7 |
| mushaf-marks.mp4 | 8 | https://t.me/thabit_mushaf/8 |
| mushaf-remove.mp4 | 9 | https://t.me/thabit_mushaf/9 |
| mushaf-mutashabihat.mp4 | 10 | https://t.me/thabit_mushaf/10 |
| mushaf-flagged-pages.mp4 | 11 | https://t.me/thabit_mushaf/11 |

- Verification: fetched all five messages; checked exact caption text, bold title, filename, MIME type, size, dimensions and streaming flag. Downloaded each video on the VPS and matched its SHA-256 to the live source. Worker exited 0.
- Idempotency: reran the script; all five files were skipped with the same IDs and verified again; exit 0, no new sends.
- Repository scope: this run log only. The one-off script remains in VPS `/tmp`; `scripts/post_telegram.py`, APK release state and unrelated uncommitted files were untouched. No push.

## Repost as video

- Owner reported that messages 7–11 appeared as GIFs and deleted them. The original verification did not check for `DocumentAttributeAnimated`. Before reposting, Telethon confirmed all five old IDs were absent; no further deletion was needed.
- Under the same posting lock, backed up the original state to `/opt/pocketbase-mushaf/telegram/tutorials.before-video-repost-20261212.json`, then reset the entries. Backup and current state are root-owned `0600`.
- Ran `/tmp/repost_tutorials_telegram_20261212.py` on the VPS with `send_file(nosound_video=True, supports_streaming=True)` and explicit `DocumentAttributeVideo`. `ffprobe` was unavailable, so duration and dimensions came directly from MP4 metadata. No re-encoding or website file changes.

| File | New message ID | Link |
| --- | --- | --- |
| mushaf-reveal.mp4 | 12 | https://t.me/thabit_mushaf/12 |
| mushaf-marks.mp4 | 13 | https://t.me/thabit_mushaf/13 |
| mushaf-remove.mp4 | 14 | https://t.me/thabit_mushaf/14 |
| mushaf-mutashabihat.mp4 | 15 | https://t.me/thabit_mushaf/15 |
| mushaf-flagged-pages.mp4 | 16 | https://t.me/thabit_mushaf/16 |

- Fetched each new message via Telethon before sending the next: all are video documents with `DocumentAttributeVideo` present and `DocumentAttributeAnimated` absent. Captions, streaming flags, filenames, sizes, dimensions and downloaded SHA-256 hashes also passed. The script deletes any returned animation and stops; none occurred.
- Worker exited 0. Idempotency rerun skipped all five new IDs and repeated verification successfully, exit 0. Only this run log was committed with the requested co-author trailer; no push.
