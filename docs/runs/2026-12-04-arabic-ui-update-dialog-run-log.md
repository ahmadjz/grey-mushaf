# 2026-12-04 Arabic UI + update dialog — run log

mode balanced · base b051998
dirty at start (not ours): .claude/codex-worker-rules.md, .claude/skills/quran-quick/SKILL.md, .claude/skills/quran-quick/references/modes.md

## Step 1 — investigate (done)

Problem
- A: ~40 English UI strings (main.dart menu/settings/toolbar/retry, account_screen.dart, search_screen.dart:148, navigation_screen.dart:40,112, web_shell.dart:140, settings_about.dart:25,83). MaterialApp (app/lib/main.dart:76,87) sets no locale, so Material built-ins (tooltips, dialogs) are English and layout is LTR.
- B: no update mechanism. Reference: tariq_lib — PB collection app_config (pocketbase/pb_migrations/1790100021_app_config.js), hook route /api/tariq/config?version= (pb_hooks/app-config.js: none/optional/required + changelog newer than caller), client AppUpdates (mobile/lib/update/app_updates.dart), UpdateRequiredScreen + showUpdateDialog (mobile/lib/ui/update_screens.dart), version via platform channel, publish script scripts/publish-apk.mjs. App version now 0.1.0+1 (app/pubspec.yaml:4).

Rulings needed: RTL flip, English brand line, optional+required, download target, version start.
Surfaces: app/lib/*.dart, MainActivity.kt (appVersion), server/pb_migrations + pb_hooks, scripts/publish script, CHANGELOG.md.
Proof: no English left (rg), widget tests for dialog/required screen, hook tests, emulator: menu Arabic + dialog seen.
Sessions: route A routine → Sol medium writer; route B sensitive (new PB access rules + APK publishing) → Opus session writes, Sol medium pre-check fresh thread; reviewers Fable medium + fresh Sol medium.


## Step 2 — rulings (done)
R126–R130 owner + Claude's defaults (no web popup, check on open/resume, Arabic note per release), committed f3b7fb7.

## Step 3 — pre-check (done)
Sol medium thread 01a240a1 (B plan): kept pin signer + check package/versionCode (split-ABI), keep apk-deletion guard, offer in-flight guard, live PB fixture tests. Verified: /app beats /{path...}, local_metadata needs no migration, VPS 127.0.0.1:8093 up (PB 0.40.4).

## Step 4 — implement (done)
A writer Sol medium thread 01a24099 (rotated from 01a23066 at SOFT): ad1fdf3, 417e3ca. analyze ok; flutter test 265 passed; emulator Medium_Phone: Arabic menu opens on right (docs/runs/shots/arabic-menu-check-preview.png); arrow/swipe directions asserted.
B writer Opus session: bc0eb6b server, b05826e app, a04cb00 changelog + publish script.
- pytest tests/ (PB_BIN=tariq .pb-bin) 98 passed
- flutter analyze ok; flutter test 276 passed
- emulator, debug build vs local PB :8099 with fake 1.1.0: popup seen (docs/runs/shots/update-dialog-preview.png); after «لاحقًا» + force-stop + relaunch: config fetched (PB log 10:48:35) and no popup; min raised → required screen text read via uiautomator; «تحميل التحديث» → Chrome VIEW https://mushaf.ahmadjz.tech/app.

## Step 5 — review r1 (done)
Fable medium (code-reviewer) + Sol medium thread 01a240ad.
Kept:
- M offline check after required clears the block (both) → keep last config on failure
- M sync keeps running behind required screen (Fable) → SyncEngine.halt(), sync starts after first check unless required
- M/L mid-offer newer version dropped; dialog teardown leaves _offering stuck (both) → don't await dialog, retry in finally
- H publish_apk.sh SIGPIPE under pipefail (Sol, seen live exit 141) → sed -n 1p / captured output
- H ssh drops empty --min arg (Sol) → arg order, min last
- L auth header left on curl failure → remote trap
- L server allowed new APK without its changelog entry → validation + test
Dropped:
- persisting required state for offline launch: offline the app can't sync, so the block has nothing to protect; online launch re-checks
- tests build their own MaterialApp instead of main.dart's (refactor, not a defect); no SQLite round-trip unit test: covered live (restart proof above)
- floating toolbar row order now RTL: consistent with R126; reported to owner

## Step 7 — fix (done)
15a61a4 round-1 fixes; flutter test 280 passed, pytest 98 passed.
Review r2 (same reviewers; needed: fix touched sync). Kept and fixed in 8204114:
- sync could run before the first check via Reader resume / Sync now (both) → engine halted at startup, resumed after a non-required first check
- unreadable app version cleared a required block (Sol) → treated as a failed check
- dialogs could stack (both) → one open offer; newer version offered after it closes
- unsigned APK exited silently in publish script (Fable) → explicit message
Accepted, not fixed:
- an HTTP request already in flight (incl. its 429 retry) finishes after halt; server dedupes by uuid
- on resume, one sync can run before that resume's check learns of a newly raised minimum
- halt is permanent until restart if the minimum is lowered again
Gates after 8204114: analyze ok, flutter test 283 passed, release dry-run ok.

## Step 8 — deploy
VPS: pb_data backup /opt/pocketbase-mushaf/pb_data.backup-20261204T110820Z; app_config.js, app_config.pb.js, 1796200000_app_config.js copied to /srv/mushaf.ahmadjz.tech. Live: /api/mushaf/config 200 (update none, apk null), /app 200 text/html, anon list app_config 403, health 200.
Owner ask mid-run: upload in chunks that survive network drops → 1ddea9e: rsync --partial --append-verify --timeout=60, 30 automatic retries. Proven: cut at 98,304 B, rerun sent 1,901,696 literal bytes of 2,000,000, checksum match.
APK publish 1.0.0 (code 2002, signer a30efd0a…): upload started at ~35 kB/s, in progress at push time (log docs/runs/shots/publish-1.0.0.log).

## Exit check
- no English UI left: Fable confirmed (only ahmadjz.tech + debug text)
- Arabic menu on the right: emulator screenshot
- popup / once per version across restart / required screen / download opens /app: emulator vs local PB
- live server: config + /app + 403 for anon list
- not observed: owner phone and Boox; /app with the real APK until the upload finishes

next action: when the upload finishes, check /app shows the 1.0.0 download; owner installs 1.0.0 from https://mushaf.ahmadjz.tech/app
