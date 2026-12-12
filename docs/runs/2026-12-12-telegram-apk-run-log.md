# Telegram APK channel — run log

- Analysis: `docs/runs/2026-12-12-telegram-apk-analysis.md` (analysis base 5aced42; no release/updater/hook
  file changed in 5aced42..a803392).
- Mode: codex-only. Route: sensitive (bot token + api_hash in the release pipeline).
- base: a803392 (grey-mushaf); vps-infra base 6e103b7.
- Dirty at start, not ours (clear-marks session live): `.claude/skills/quran-quick/{SKILL.md,references/modes.md,references/analyse.md}`,
  `app/lib/main.dart`, `app/lib/reveal_store.dart`, `app/test/*clear_marks*`, `app/test/memory_reveal_store.dart`,
  `app/test/menu_settings_test.dart`, `app/integration_test/clear_marks_*`, other `docs/runs/2026-12-12-*`, `pic/`.

## Step 1 block

- Problem: post every released APK to the public channel @thabit_mushaf automatically after the website
  publish; `/app` links to the channel; Settings links to `t.me/thabit_mushaf?direct` for feedback.
- Rulings: R208–R211 (settled).
- Surfaces: `scripts/publish_apk.sh`, new `scripts/post_telegram.py` (+ tests), `vps-infra/build-release/job.sh`
  staging list, `server/pb_hooks/app_config.js` (/app page), `app/lib/main.dart` Settings (phase B).
- Phase split: A = release poster + /app button now. B = Settings link, deferred until the clear-marks
  session commits `app/lib/main.dart` (its uncommitted work is in that file).
- Proof: dry-run posts nothing; failed publish posts nothing; real post of 1.0.11 APK (>50 MB) via MTProto,
  downloaded sha256 = served sha256; rerun does not double-post; forced Telegram failure keeps website
  release; no secret in logs/repo; /app shows channel link; Settings link opens Telegram (B).
- Sessions: writer Sol high (fresh, writer-sol-high; 01a26976 FULL) · pre-check Astra medium fresh ·
  reviewers Astra medium + Sol medium fresh, cross-verified · gate Opus medium full check (sensitive).

## Steps

- 0 baseline: done.
- 1 writer plan (Sol high 01a269a7): done; integration points verified at publish_apk.sh:44-58, app_config.js:150, job.sh:17, release_vps.sh:8.
- 3 pre-check Astra medium 01a269ae: 3 HIGH + 6 MEDIUM relayed; writer rejected none.
- 4 implement: grey-mushaf f8f131d, vps-infra 7c19047. pytest (PB_BIN) 247 passed; bash -n ok; hashed deps import on Py 3.14.5 (3.14.4 not run).
- 5 review r1 Astra 01a269cc + Sol 01a269ce: same 3 findings found independently (1 HIGH pre-PATCH immutability, 2 MEDIUM test gaps) → agreed.
- 7 fix (writer rotated at SOFT → 01a269d2): 601ddef; pytest 257 passed. r2: Astra HIGH missing-record rerun, Sol P1 recovery-vs-publish race, both MEDIUM import isolation.
- 8 gate (Opus medium, f8f131d^..6a4c509 + vps-infra 6e103b7..7c19047): kept import isolation → 55f93e1 (260 passed); comment cleanup → in f7fafde (another session's commit swept the edit in) + 6a4c509 (Claude, docstrings; telegram tests 53 passed).
  Disputed outcomes: Astra r2 HIGH dropped (website and channel still end up with the same bytes); Sol r2 P1 race dropped (solo owner, needs two simultaneous manual commands).
- 8 VPS (after gate, writer): python3.14-venv + Telethon 1.45.0 hashed venv; poster to /opt/pocketbase-mushaf/telegram/; app_config.js + restart pocketbase-mushaf only; job.sh 7c19047 to /usr/local/lib/build-release/. Backups /opt/pocketbase-mushaf/telegram-deploy.keyoeht5/backup/.
  Proofs: 1.0.11 posted, message 5 (t.me/thabit_mushaf/5); rerun + --retry no second message (counter 6→6); channel doc sha256 4148c403…faa = served APK (93,768,560 B); caption version + Arabic notes + /app; secret scan token 0 / api_hash 0; dry-run 2 passed; /app shows «تحميل من تيليجرام» (Claude curl). First attempt ended pending (cause unknown, exception suppressed; session unauthorized); a diagnostic sign-in authorized bot.session, retry confirmed. Not observed: Android install of channel APK (same bytes as served).
- Phase B (R211): b14c98a Settings «اقتراحات وملاحظات» → t.me/thabit_mushaf?direct; red 2 → green; flutter analyze clean; flutter test 547 passed; emulator screenshot docs/runs/shots/telegram/phase-b-settings.png (Claude viewed). Review Astra + Sol: none. Gate re-read b14c98a: closed.
- gate Opus medium f8f131d^..b14c98a (feature commits) · vps-infra 6e103b7..7c19047.
- Next action: done. Settings link reaches users with the next APK release / web deploy. vps-infra not pushed (also carries 6e103b7 from before this run).
