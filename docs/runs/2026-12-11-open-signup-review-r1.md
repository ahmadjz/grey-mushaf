# Open sign-up: review round 1 fixes

Starting HEAD: ee887ca. Feature run base: 94fd3d9. Local-only work; no VPS access or push.

## Changes

- A1: `app/lib/account_screen.dart:314` clears confirmation-send state after a same-owner token renewal. `app/test/open_signup_test.dart:141` holds both successful and failing responses while a real engine sync refreshes the token; the spinner clears and another send works.
- A2: `app/lib/account_screen.dart:86,99` shows the account-created/optional-confirmation notice alongside a failed automatic-login error. The existing retry test now asserts both messages and proves one registration followed by two login attempts.
- A3/S3: `app/test/signup_api_test.dart:204` covers null/omitted own-user verification state and null/omitted auth error bodies/messages. Existing API handling passes without a production API change.
- A4: `tests/open_signup_live_proof.py:25` opens the captured mail link in headless Chrome, submits the actual page, asserts HTTP 204 and its success message, and verifies that the page clears the token from the address. `app/integration_test/open_signup_proof_test.dart:102` uploads an action while unverified and reads it back through the real API. The runner independently checks the record through its isolated administrator session. Settings confirms the email after resume.
- A5: `tests/test_open_signup_deploy.py:70` runs the actual deployment script with fake SSH/service commands and temporary local SQLite/files. Five cases cover success, a late invite, install failure, startup failure and journal failure. All failure cases stop the container and watcher, retain recovery guidance, and never activate mixed hook files. Saved files/database remain available for recovery. No deployment-script change was needed.
- Removed only the untracked root `Quran` self-symlink. The inspected feature scripts do not create it, and it remained absent after the proof.

## Checks

All logs below are under `docs/runs/shots/` and are gitignored.

- Red: `open-signup-r1-red.log`, exit 1: the notice assertion and both held-response tests failed for the intended missing notice/stuck-spinner reasons.
- Focused Flutter: `open-signup-r1-focused.log`, exit 0: 42 passed.
- Browser proof red: `open-signup-r1-page-red.log`, exit 1: missing new browser helper. Implemented helper then passed (`open-signup-r1-page.log`, exit 0).
- Deployment harness: `open-signup-r1-deploy.log`, exit 0: 5 passed.
- `python3 -m pytest -q tests/`, PB_BIN set, exit 0: 204 passed in 65.61s (`open-signup-r1-pytest.log`). Used the existing `invite-tools/venv/bin` on PATH, which supplies pytest and Playwright; system Python has no pytest.
- `flutter analyze`, exit 0: no issues (`open-signup-r1-analyze.log`).
- `heavy flutter test --concurrency=2`, exit 0: 511 passed (`open-signup-r1-flutter.log`).
- Android: `flutter devices`, exit 0 (`open-signup-live-devices.log`); profile `flutter drive`, exit 0 (`open-signup-emulator.log`, `.exit`). Runner exit 0 (`open-signup-r1-live.log`, `.exit`), emulator-5554, process PID 3715, phase `open-signup-local`, ten assertions. JSON retained in `open-signup-emulator.json`; no token values retained.
- Two new Android captures, inspected at 720px wide: `open-signup-android-signed-in-preview.png`, `open-signup-android-confirmed-preview.png`. Original pixels are beside them in `*-raw.png`.
- `git diff --check`, exit 0.

## Isolated proof identifiers and cleanup

Android: signup user `mqeoer9udxmtdnz`; fixture owner `owner0000000000`; fixture administrator `yrxxu3h6i028v0l`; action `xp126ngmel0i8sm` (UUID `11111111-2222-4333-8444-555555555555`). Auth tokens are identified by those account IDs and purpose; signup/resend verification tokens by signup ID and purpose. No values are retained. The runner stopped PocketBase/SMTP and removed the entire isolated data directory in `finally`; its fake local store was discarded. Ledger: `open-signup-live-identifiers.jsonl`, new entries after line 37. Python fixture identifiers and cleanup are recorded in `invite-proof-identifiers.jsonl`; each fixture removes its isolated data directory after shutdown.

VPS deployment, production mail/isolation proofs, APK/web release: pending gate, not run. Closing-gate review and reviewer re-check: not run by this writer.

Unrelated dirty work left untouched: `.claude/skills/quran-quick/*`, `pic/`, `docs/runs/2026-12-11-open-signup-run-log.md`.
