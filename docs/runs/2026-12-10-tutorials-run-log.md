# Tutorials page «شروحات» run log

mode codex-only · route routine (public static page + menu link; no auth, data or sync change) · base cd1e602

## Step 1 (done)

- Problem: a public «شروحات» page with how-to videos (Arabic title + description, inline player,
  download), linked from /app and from inside the app; adding a video must be easy.
- Design (Sol): new public hook `/tutorials` beside `server/pb_hooks/app_config.pb.js:8`; link from the
  /app card (`app_config.js:103`); in-app entry near `app/lib/main.dart:2079` using the launcher
  pattern of `settings_about.dart:14`; videos + `manifest.json` in
  `/srv/mushaf.ahmadjz.tech/web/tutorials/` (already under the `/pb/web` mount, untouched by
  release `job.sh:153-154`); hooks read the manifest per request, so new videos need no app release.
  Videos stay out of git.
- Videos (made by Astra, recorded from a sign-in-free local demo build): ~/Videos/mushaf-reveal.mp4
  (91 s), mushaf-marks.mp4 (119 s), mushaf-remove.mp4 (76 s); 1.0–1.5 MB each.
- Rulings needed: in-app placement; public vs signed-in page (mushaf imagery shown publicly).
- Proof: PB hook tests (routes, escaping, manifest validation, missing files, range/download,
  traversal), Flutter menu test, analyze + test + pytest; live Android/browser; VPS pending gate.
- Sessions: writer Sol high 01a25efe-ca74-7790-a7cd-cdc17f0fd7dc (new: old writer thread FULL);
  pre-check + reviewer Astra medium (fresh); reviewer Sol medium (fresh).

## Step 2 (done)

Rulings R169–R171: ⋮ menu only; public page; server-side list.

## Step 3 (done)

Astra pre-check 01a25f05: 3 medium (explicit media route + download headers, web.pb.js:16; VPS dir provisioning/permissions; web menu → browser proof). Relayed to writer.

## Step 4 (done)

Writer commits 64646a0, 833163d (cd1e602..833163d). analyze exit 0; flutter test 436 passed; pytest 165 passed; local browser play/seek/206/download hashes ok; web ⋮ → popup ok (docs/runs/2026-12-10-tutorials-writer.md, shots/tutorials-live.log). VPS pending gate.

## Step 5 (done)

Astra 01a25f05: 1 MEDIUM provision_tutorials.sh:7 follows a symlinked tutorials dir (reproduced). Sol reviewer 01a25f1a: no findings; Android ⋮ → Chrome seen live. Cross-verify: Sol KEEPS the medium.

## Step 7 (done)

Medium fixed by Claude as a ≤5-line patch (writer thread at SOFT): 0d01dec refuses symlinks on
/srv, the site, web and web/tutorials before `install -d`.

## Step 8 (done)

gate sonnet high cd1e602..0d01dec: no findings (symlink fix reproduced in a scratch tree; pytest
test_tutorials 14 passed; media route, escaping, publisher ordering, ⋮ launch, no binaries in git).
Disputed findings: none.

VPS (writer 01a25f21, from 0d01dec): provisioned web/tutorials, deployed tutorials.js,
tutorials.pb.js, app_config.js to pocketbase-mushaf only (backup
/srv/mushaf.ahmadjz.tech/pb_hooks.backup-tutorials-20261210T084804Z), published 3 videos.
Live: /tutorials 200 with 3 cards anonymously; videos 200/206 video/mp4, sha256 match; /app shows
«شروحات»; private mushaf asset 401; ahmadjz/tariq/sohba/visa/office 200.

Not observed: the ⋮ entry on the phone/Boox or the live web app; it ships with the next APK/web
release (not asked for yet).

Next action: owner decides on an APK + web release for the ⋮ entry.
