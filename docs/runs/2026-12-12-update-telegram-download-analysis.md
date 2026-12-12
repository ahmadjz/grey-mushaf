# Analysis: Telegram download in the update prompts

## Ask (verbatim)

"on the dialog that appears on the app when offer download link — show the option to download with telegram and point to our channel"

Scope: Android optional-update dialog and required-update screen in `app/lib/update_screens.dart`, plus tests.
Excluded: web Settings download link, `AccountScreen` APK link, `/app` page (already links Telegram), server/config, release automation.

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, base `d857e2fc2a932486abc3e680ac70689d5a139fee` (ledger commit `21c3559` added after).
- Excluded dirty files (another session, web open mushaf): `app/lib/main.dart`, `app/lib/web_shell.dart`, `server/pb_hooks/web.pb.js`, `app/test/{open_signup,settings_page,web_shell}_test.dart`, `tests/test_pocketbase_rules.py`, `tests/test_mutashabihat.py`, `.claude/settings.json`, `.claude/skills/quran-quick/*`, untracked web-open-mushaf files. None overlap the planned edit files.

## Analysts

- Astra · gpt-6-astra medium · `01a2697c-2859-78b0-9b27-5c03d87c7ce1`
- Sol · gpt-6.1-sol medium · `01a2697e-8b89-7ca3-9167-9ea2dffccb6f`
- Claude session id: unknown

## Verified findings

- Optional dialog `showUpdateDialog` at `app/lib/update_screens.dart:184-209`: «لاحقًا» + «تحميل التحديث» (opens `config.downloadUrl` = `/app`).
- Required screen `UpdateRequiredScreen` at `update_screens.dart:129-181`: single «تحميل التحديث».
- `_download` (`:112-126`) always launches `config.downloadUrl`; snackbar «تعذر فتح صفحة التحميل» on false/throw.
- Dialog pops immediately after starting the launch (`:200-203`) while the offer is already remembered once per version (`:72-80`), so a failed launch leaves no retry.
- `OpenDownload` injected launcher (`:9-28`) suffices; tests inject a recording launcher (`app/test/app_updates_test.dart:59-76`, offers `:221-258`, required `:261-273`).
- Channel URL `https://t.me/thabit_mushaf` already used by `/app` (`server/pb_hooks/app_config.js:151`); feedback uses `?direct` (`main.dart:1060`), must not be reused.
- Web disables `AppUpdates` (`main.dart:85-86`).

Rejected/disputed: none (analysts agreed).

Uncertainties: device behaviour with Telegram absent (browser fallback); three-button wrap on narrow RTL / large text.

## Rulings

- R217 (docs/rulings.md): both dialog and required screen get «تحميل من تيليجرام» → `https://t.me/thabit_mushaf`; website button unchanged.

Claude defaults (in R217): URL fixed in app, no server change; optional dialog closes only after a successful launch, otherwise stays with «تعذر فتح الرابط»; required screen stays blocking; web unchanged.

## Plan sketch

1. Generalise `_download` to take the target `Uri`, return success.
2. Optional dialog: add Telegram action; pop only on success; failure shows feedback and keeps dialog.
3. Required screen: add Telegram button (outlined/secondary) under the website button.
4. Layout survives narrow width + large text (e.g. `OverflowBar`/stacked actions).
5. Tests in `app/test/app_updates_test.dart`.

Route: routine (public link UI only; no auth, sync, signing, secrets).
Size: 2 files (`app/lib/update_screens.dart`, `app/test/app_updates_test.dart`); no API/schema change; older APKs unchanged.

## Acceptance proofs

- Each button launches its exact URI in both surfaces.
- False/throwing launcher: feedback shown, dialog stays, both choices usable.
- Successful launch closes dialog; «لاحقًا» and once-per-version behaviour intact.
- Required screen still blocking after either launch / Back.
- Narrow RTL + large text renders without overflow.
- `flutter analyze` and the update tests pass (`heavy flutter test --concurrency=2`).

## Delivery

Mode: codex-only. Next: here, `/quran-quick --codex-only --from-analysis docs/runs/2026-12-12-update-telegram-download-analysis.md Telegram download in update prompts`.
