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
