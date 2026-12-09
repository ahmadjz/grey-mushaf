# latin-digits-font run log

mode codex-only · route routine (UI text + bundled UI font; nothing on the sensitive list) · base 0e685dd · dirty at start: none

## Step 1 — done

Problem: app numbers render as Arabic-Indic via `arabicDigits` (app/lib/mushaf_index.dart:38) plus literals
(quick_jump.dart:47,61,114; wird_screen.dart:1069,1132). No UI font is bundled; `*.ttf` is gitignored.

Rulings needed: page chrome digits (main.dart:2438 juz header, :2526 page number, R30/R60); UI font
choice (Dubai's EULA forbids public bundling); download page scope (server/pb_hooks/app_config.js:147, R137).

Surfaces: main.dart top bar :2012; navigation_screen, search_screen, quick_jump, wird_screen; themes at
main.dart:117,125,254 and dark SnackBar :258. Font in `app/fonts/` (not `app/assets/`, which is behind
sign-in on web, web.pb.js:21). Input keeps accepting both digit sets (quran_index_test.dart:56).

Proof: widget tests for Latin output and both-set input; flutter analyze/test; emulator screenshot of
wird + navigation; page chrome unchanged; signed-out web loads the font.

Sessions: analysis Claude + Astra medium (reviewer-astra 01a25b95) · writer Sol high (new writer-sol-high)
· pre-check Astra medium · reviewers Astra medium + Sol medium (fresh) · gate Sonnet high.

## Step 2 — done

Owner: 1a 2a 3a → R156–R158 (3e52dc8). Claude's default: inputs accept both digit sets, shown as typed.

## Step 3 — done

Astra pre-check (01a25b95): 5 items (whole header font, flagged_pages_test, release notes digits,
signed-out web proof, typed-input widget tests); writer folded in all 5.

## Step 4 — done

Writer Sol high 01a25bbe. Commits 34974b6 digits, 0049aad font.
- red: docs/runs/shots/latin-red.log (32 failed on old output), font-red.log
- flutter analyze exit 0 (docs/runs/shots/flutter-analyze.log)
- flutter test 348 passed exit 0 (docs/runs/shots/flutter-test-final.log)
- Android emulator-5554: wird/navigation/page chrome, 5 assertions (docs/runs/shots/ui-digits-font-proof.json)
- web build + signed-out browser: 3 font requests 200, no cookies, Tajawal rendered (docs/runs/shots/web-browser-proof.log)
- VPS: none needed (web deploy happens at release)

## Step 5 — done

Astra (01a25b95) + Sol medium reviewer (01a25bd4), cross-verified.
- MEDIUM agreed: numeric ranges reversed in RTL (wird_screen.dart:309, quick_jump.dart:110) → fixed
- LOW agreed: no resolved font assertions for dialog/input/hint → fixed
- LOW disputed (Sol rejected): web proof gap — log shows 200s, no session → gate
- LOW disputed (Astra rejected): OFL.txt CRLF flagged by diff --check → gate

## Step 7 — done

abef8f7: LRI/PDI isolates + glyph-position tests; analyze exit 0; flutter test 352 passed
(docs/runs/shots/rtl-full-test.log); Android wird range seen (docs/runs/shots/rtl-wird-range-preview.png).
Second review not needed (no CRITICAL/HIGH, 2 fixes, nothing sensitive).

Next action: closing gate (Sonnet high) on 0e685dd..abef8f7.

## Step 8 — done

gate sonnet high 0e685dd..abef8f7: 0 C/H/M; read untracked run log + gitignored web-browser-proof.log.
Disputed: (a) web proof gap → dropped (log: 3 fonts 200, cookies empty, privateRequests 0; web.pb.js:11
gates only assets/assets, fonts served at /assets/fonts/tajawal); (b) OFL.txt CRLF → dropped (upstream
bytes, hash matches README).
LOW-2 «50٪» → Claude patched: app/lib/wird_screen.dart:752 - Latin % with Latin digits (15d7bcb; wird_screen_test 27 passed).
LOW-1 proof logs gitignored → key lines kept in this log. LOW-3 root theme not asserted directly → accepted.
Proofs: all observed except Boox (not observed: no device attached) and the live VPS web (not observed:
ships with the next web deploy).
Next action: none; release when the owner asks.
