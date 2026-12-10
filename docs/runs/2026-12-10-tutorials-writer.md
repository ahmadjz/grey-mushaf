# Tutorials implementation and local proof — 2026-12-10

Source baseline: `8f08f4c` (original task base `cd1e602`). R169–R171 followed.
The pre-existing `2026-12-10-tutorials-run-log.md` was left untouched.

## Change

Public `/tutorials` and explicit `/tutorials/videos/{path...}` hooks render the server-side
list and stream allowlisted regular MP4 files, including HEAD, byte ranges and attachment
responses. `/app` links to it; the Reader links only from ⋮ beside Settings.
The launcher runs directly from menu selection before other work.

`server/tutorials/manifest.json` supplies the three Arabic entries. Recordings remain
outside Git; `*.mp4` is ignored. The publisher uploads listed files, verifies SHA-256,
preserves existing names and replaces the list atomically last. Provisioning is scripted
for the existing `/pb/web` mount and derives ownership from `web/public`.
Neither script was run against the VPS.

## Diagnosis and tests

The logged 503 cause was an unavailable JS binding, `evalSymlinks`:
`shots/tutorials-diagnose.log:4`. The follow-up established that `lstat` is also
unavailable (`shots/tutorials-diagnose-current.log:4`). Generated runtime types and a
logged value confirmed `readDir` plus `DirEntry.type().isRegular()` are supported;
FileMode is exposed as an object, so comparison with numeric zero is incorrect.
The module is required inside every handler. The explicit media handler delegates to
the documented static helper after validation, rather than calling an absent file helper.

Existing red tests are retained in `shots/tutorials-server-red.log` and
`shots/tutorials-publisher-red.log`. The immediate-launch widget test now reveals the
bars before opening the menu, matching the existing menu-test setup.

Final uninterrupted gates, all exit 0:
- Analyze: `shots/tutorials-analyze-final.log:2`.
- Flutter: 436 passed, `shots/tutorials-flutter-full.log:2765`.
- Python with PocketBase 0.40.4: 165 passed, `shots/tutorials-pytest-full.log:4`.
- Shell syntax and `git diff --check`: passed.

## Live local proof

`tests/tutorials_live_proof.py` built production `lib/main.dart`, served it through an
isolated PocketBase and the normal public/private asset split, and published the three
real recordings locally. Proof exit 0: `shots/tutorials-live.exit`.

- All three anonymous videos played and sought to 75%; explicit ranges returned exact
  bytes with 206 and video/mp4; browser downloads matched source SHA-256 hashes:
  `shots/tutorials-live.log:6`.
- 430px RTL layout has no horizontal overflow; light/dark checks passed without cookies:
  `shots/tutorials-live.log:9`.
- Actual Reader ⋮ → شروحات opened a new browser page with active user activation,
  while popup blocking was enabled; the Reader remained open:
  `shots/tutorials-live.log:10`.
  The production destination was intercepted and redirected to local PocketBase only.
- Device inventory: `shots/tutorials-devices.log`; Android proof not run because this
  task allowed the production web menu proof.
- Saved and inspected two <=720px-wide previews: `shots/tutorials-page-preview.png`
  and `shots/tutorials-menu-preview.png`. The page capture is before playback.

## Cleanup and limits

Every isolated PocketBase was stopped and its data directory removed. Identifiers and
cleanup are retained in `shots/tutorials-diagnostic-identifiers.jsonl`,
`shots/tutorials-pytest-identifiers.jsonl`, and `shots/tutorials-live-identifiers.jsonl`
(187 unique logged record identifiers across these runs). Auth tokens are identified
by record ID/purpose only; no token values are retained in these ledgers. Diagnostic
setup-token URLs were redacted from saved logs. Seeded `app_config/appconfig000001`
was removed with each isolated test data directory. Build/capture assets remain ignored.

No push or VPS writes. Production deployment, provisioning and live VPS proofs remain
pending the closing gate. No reviewer or closing-gate result is claimed here.
