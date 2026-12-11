# Cross-links run log (2026-12-11)

- Mode: started default (Opus wrote 6916e25), owner switched to codex-only after the code: "continue with codex only when possible". Reviews, cross-verify and VPS hook deploy go to Codex; Claude keeps the gate and release.
- Base: `3fbf8b2`. Dirty, not ours: `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`, `.claude/skills/quran-quick/references/analyse.md`, `pic/`.

## Step 1 block — done

- Problem: the download page, the web version and the Android app don't point to each other.
- Rulings: R192 (`3fbf8b2`), placement as Claude's defaults inside it.
- Surfaces: `server/pb_hooks/app_config.js` downloadPage; `app/lib/main.dart` Reader `web` flag + ⋮ item; `app/lib/account_screen.dart` `appDownload` + launcher; `app/lib/web_shell.dart:131`; tests `tests/test_pocketbase_rules.py`, `app/test/cross_links_test.dart`; pubspec 1.0.11+13; CHANGELOG.
- Proof: pytest /app page, Flutter menu + sign-in tests, hook deployed and live /app shows the button, APK + web released.
- Sessions: route routine (links, static page text). Pre-check Sol medium `01a266af` (3 items: version bump, explicit web flags + immediate-dispatch tests, run with PB_BIN; all applied). Writer Opus medium (session). Reviewers Astra medium `01a266b7`, Sol medium (task kc6yb7m5y). Fable stopped at the owner's switch.

## Evidence

- pytest `test_pocketbase_rules.py` + `test_tutorials.py` with PB_BIN: red on missing button, then 84 passed (`docs/runs/shots/links-red.log`, `links-green.log`).
- Flutter: red (missing params) then 12 passed (`links-flutter-red.log`, `links-flutter-green.log`); analyze exit 0; full suite 520 passed (`links-flutter-full.log`).
- Astra review: no defects; LOW gap: no real-browser click proof. Reran 42 focused tests; rendered /app at 320/375/480 px light/dark, no overflow.
- Device proof: not run (menu item; widget tests + post-release check instead).
- Sol review: no defects; LOW gap: tests pass `web`/`appDownload` explicitly, production wiring checked from code only. Both lows dropped at the gate (wiring read at `web_shell.dart:131`, `main.dart:206`; cross-verify skipped, nothing above LOW).
- Gate: `gate opus medium 3fbf8b2..6916e25`.
- Hook deploy (Sol high `01a266c8`): backup `/srv/mushaf.ahmadjz.tech/app_config.js.backup-20261211T202818Z`; sha256 match; health 200; live /app shows the browser button and the 1.0.10 button; /tutorials 200 (`docs/runs/shots/r192-deploy.log`). Claude re-checked the live /app.

## Next action

Push, release 1.0.11 APK + web.
