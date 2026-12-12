# Telegram APK channel — analysis

## Ask (verbatim)

"I'm thinking of sending the apk also on telegram because I find the website download very slow. I'm
thinking of bot or channel so when we release an apk we send it to that channel. what do you think?
can we do it? is it achievable for free?" Follow-up: "1b 2b 3b, but how would we release automated?"

Scope: post each released APK to a public Telegram channel automatically, and link the channel from
`/app`. Excluded: changing the in-app updater target, CDN/VPS bandwidth work, GitHub APK mirror.

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, analysis base `5aced42f3a80e8cfe2f488fdf2cdf2e0faa612a4`;
  HEAD moved to `db16651` (clear-marks, another session), rulings commit `3403d14`. Release/updater files
  unchanged between them.
- Dirty files not ours: `.claude/skills/quran-quick/SKILL.md`, `references/modes.md`, `references/analyse.md`,
  `app/lib/main.dart`, `app/test/clear_marks_test.dart`, `docs/runs/2026-12-12-*` (other features), `pic/`.
- Second repo touched by delivery: `/home/ahmadjz/Documents/vps-infra` (`build-release/job.sh` staging list).

## Analysts

- Astra medium · `01a2697c-2859-78b0-9b27-5c03d87c7ce1` (developer-instructions sent a placeholder
  instead of the worker-rules text; ran read-only, scope unaffected).
- Sol medium · `01a2697e-8b89-7ca3-9167-9ea2dffccb6f`.
- Claude (Opus medium) verified only. Session id unknown.

## Verified findings

- Release flow: `scripts/release_vps.sh:7-22` pushes and runs `build-release quran --ref HEAD`; the VPS job
  (`vps-infra/build-release/job.sh:17,121`) stages `scripts/publish_apk.sh scripts/changelog.py CHANGELOG.md
  app/pubspec.yaml` and runs `publish_apk.sh` with `PUBLISH_ON_SERVER=1`.
- `scripts/publish_apk.sh:78-89` PATCHes `app_config/appconfig000001` with the APK; on non-200 exits 1, on
  success prints the config. This is the hook point: post to Telegram only after that 200.
- Updater: `server/pb_hooks/app_config.js:90-91,107-109` returns `/app`; `app/lib/app_updates.dart`,
  `app/lib/update_screens.dart:120` open it. Stays unchanged.
- Live APK 1.0.11 = 93,768,560 bytes (Sol HEAD request); local build 93.2 MB (Astra). Hosted Bot API upload
  cap is 50 MB, URL upload 20 MB → the plain HTTP `sendDocument` cannot carry it.
- Website download measured ~38 kB/s from Sol's vantage; cause unproved (no CDN in Caddy block).

## Disputed / added

- Both analysts proposed a self-hosted Bot API server for >50 MB. Claude prefers an MTProto upload with the
  bot token (Telethon/Pyrogram, needs free api_id/api_hash): one short script per release, no long-running
  service on the shared VPS. Unproved: first delivery step is a real 93.8 MB test upload to the channel.
  Fallback if it fails: local Bot API server.

## Rulings

R208 (public channel), R209 (automatic posting), R210 (`/app` links to the channel), with Claude defaults
in `docs/rulings.md` R208–R210.

## Plan sketch

1. Owner one-time setup (Claude guides): create public channel, create bot with @BotFather, add bot as
   channel admin, get api_id/api_hash from my.telegram.org. Secrets go into a root-only `0600` file on the
   VPS (e.g. `/opt/pocketbase-mushaf/telegram.env`), never the repo.
2. `scripts/post_telegram.py`: reads the env file, uploads the published APK with caption "version + Arabic
   notes" from `changelog.py`; records version/sha256/message id so a rerun does not double-post; supports
   `--dry-run` and a mirror-only retry for an existing version.
3. `publish_apk.sh`: after the 200, call the poster; Telegram failure prints "telegram mirror pending" and does
   not fail the website release.
4. `vps-infra/build-release/job.sh:17`: add the new script to the staged files; Python deps in a venv on VPS.
5. `/app` page (`server/pb_hooks/app_config.js`): a «تيليجرام» button with the channel link, deployed via
   the existing hooks deploy.

6. Added scope (R211): in-app link «اقتراحات وملاحظات» opening `https://t.me/thabit_mushaf?direct`
   (url_launcher, external app), Android and web; in Settings next to the version (R211).
   Secrets file: `/opt/pocketbase-mushaf/telegram.env`, root 0600 (same as `superuser.txt`), keys
   `TELEGRAM_BOT_TOKEN`, `TELEGRAM_API_ID`, `TELEGRAM_API_HASH`, `TELEGRAM_CHANNEL=@thabit_mushaf`.

## Route, size

Sensitive: new secrets/API keys in the release pipeline (SKILL.md Setup sensitive list). No signing,
PocketBase auth, schema or reveal change. Size: ~4-6 files across two repos plus VPS secret file; no
Flutter change.

## Acceptance proofs

- Dry run posts nothing; failed publish posts nothing.
- Real release posts once; downloaded channel APK sha256 equals the published one and installs over 1.0.11.
- Forced Telegram failure: website release still live; retry posts once.
- No token/api_hash in logs, repo or staged files.
- `/app` shows the channel link on web; updater still opens `/app`.

## Delivery

Mode: codex-only (owner's choice 2026-12-12): Sol high writes, Astra + Sol review, Opus medium closing gate
(sensitive).
Channel assets: photo `docs/runs/shots/telegram/channel-photo.png` (brand icon scaled 0.82 for the round
crop), suggested handle `@thabit_mushaf` (availability unchecked; owner creates it).
Next action: after owner creates channel + bot, `/quran-quick --codex-only --from-analysis
docs/runs/2026-12-12-telegram-apk-analysis.md Telegram APK channel` here (pending go).
