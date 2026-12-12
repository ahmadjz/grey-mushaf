# Mutashabihat page + dataset download — run log

- mode: codex-only (owner flag)
- analysis: `docs/runs/2026-12-10-mutashabihat-page-analysis.md` (analysis base 3238e32; drift to HEAD = feature 1 only: `docs/rulings.md`, `server/pb_hooks/mutashabihat*`, `scripts/*mutashabihat*`, `tests/test_mutashabihat.py`, run docs; no app file changed, app claims stand)
- base: 51929e1
- dirty at start, not ours: `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`, `.claude/skills/quran-quick/references/analyse.md`, `pic/` (the page analysis file is ours to commit with this log)
- remote: ahmadjz/grey-mushaf ok

## Step 0 — done

## Step 1 — done
Writer 01a25ff0 was locked by another session ("already has an active writer") → NEW `writer-sol-high` 01a2604f with feature-1 handoff. Analysis replaces fresh investigation; targeted gap checks only.

Problem: long-press on a black word (when the press applies nothing) opens a full «المتشابهات» page from our dataset; dataset bundled + downloaded with version/sha check.
Design (writer, Claude verified cited lines): new `app/lib/mutashabihat.dart` loader (bundle → cache db separate from reveals, check at start + ≤1/day, atomic replace, keep last good; init beside main.dart:48); lookup `by_word[surah:ayah:cell]` from wordKey (reveal_store.dart:18) via main.dart:1370; new `mutashabihat_screen.dart` after search_screen pattern, returns NavTarget → `_goTo` main.dart:547; hook in `_start` main.dart:1497 only when nothing applied and word shown black (page_ink.dart:141 incl. pinned edges); per-cell ayah text via new ignored `cells.json` from bundle_index.py:80/98; bundled release-1 bytes + manifest as CC0 asset by an import/check script.
Wrong premises: Yusuf 11/12 has no `diff` (only R183 family highlights); search.json can't give cell boundaries; "zero writes" = no reveal/mark/sync writes (cache + `_goTo` last-page save still write).
Rulings needed: current ayah placement; source line on each row.
Surfaces: app/lib/main.dart, new mutashabihat*.dart, scripts/bundle_index.py (+ import script), app/assets, pubspec.yaml, tests.
Proof: loader tests (offline bundle, upgrade, same/older, malformed, bad hash, timeout, corrupt cache, throttle); pipeline tests (release-1 bytes, multi-token cells, circle exclusion); widget tests (first press marks / second opens, grey doesn't open, R3/R48/R167/R168 taps unchanged, swipe unlock); page tests (filters, 16:127 → 27:70 whole Quran only, R183 highlights, Yusuf none, no reveal/mark/sync writes); emulator + Boox + web (offline first run, upgrade).
Sessions: route routine (read-only lookup; no reveal persistence/sync/auth/schema) · writer Sol high 01a2604f · pre-check Astra medium (fresh) · reviewers Astra medium + Sol medium (fresh, cross-verified) · gate Sonnet high.

## Step 2 — done
R184 (current ayah once at top, filters change the list below), R185 (no source line on rows) — owner "both 1".

## Step 3 — done
Astra 01a2607b pre-check: HIGH release builds copy pre-provisioned assets, VPS has no cells.json (scripts/release_vps.sh:11); HIGH bundle assets are behind auth on web, load after openReader not before WebShell (main.dart:48,71, web.pb.js:20); MEDIUM web offline first run impossible under existing shell — split native offline proof from web (web_shell.dart:70,106); MEDIUM add explicit R184/R185 tests. Relayed unverified with R184/R185.

## Step 4 — done
Writer 01a2604f: f9ed912..8a5880d. Pre-checks 1–4 accepted, none disputed. Logs in docs/runs/shots/.
- flutter analyze clean (mutashabihat-analyze-proof-2.log)
- flutter test 448 passed (mutashabihat-flutter-gate-2.log)
- pytest 72 passed, 114 skipped (mutashabihat-python-gate.log)
- gesture red with hook disabled → green (mutashabihat-gesture-{red,green}-final.log)
- emulator integration: SQLite restart/throttle + gesture/navigation passed (mutashabihat-emulator-2.log); screenshot mutashabihat-preview.png
- proof db cleanup confirmed (mutashabihat-cleanup-confirmed.json)
- bundled assets in debug APK + web: 6,236 ayahs verified (mutashabihat-assets-final.log); web build exit 0
- not run: Boox (no device); authenticated web live proof (no session); release APK
- pending gate: VPS cells.json/asset provisioning (docs/mutashabihat-release.md)
Writer at SOFT (122k) after Step 4 → rotate before Step 7.

## Step 5 — done
Astra 01a2607b: A1 HIGH release_vps.sh:7 VPS cells.json provisioning manual, no guard against unprovisioned release; A2 MEDIUM main.dart:1463/mutashabihat.dart:356 sign-out during download closes the next session's shared SQLite handle; A3 MEDIUM mutashabihat.dart:67–101 kind/source type unchecked, diff:null accepted with orphan evidence; A4 MEDIUM tests overclaim atomic/restart (memory storage, same-PID reopen, no interrupted replace/timeout/null matrices); A5 MEDIUM gesture test only saved-black (no grey/pending/pinned/swipe-after-return).
Sol reviewer 01a26094 (fresh): S1 MEDIUM integration :44 restart durability needs separate-process proof; S2 LOW no omission/malformed-field matrix.
Cross-verify: Sol KEEP A1–A5; Astra KEEP S1, S2. Disputed: none.

## Step 7 — done
Writer rotated at SOFT → 01a26099. Fixes 8a5880d..a8f3b3f (ef7967e, 2f101db, f00dc6b, c866a1a, b72c4f7, a8f3b3f). None disputed.
- A1 release_vps.sh remote-input guard, 4 tests (a1-green.log)
- A2 independent SQLite handles, held-request proof (a2-green.log)
- A3 enum/null/orphan validation, 16 tests (a3-green.log)
- A4/S2 rollback, concurrent claims, timeout, null/omission matrices, 74 targeted (a4-green.log); Android SQLite 4 proofs (mutashabihat-review-sqlite-emulator.log)
- S1 production startup across PIDs 11551→11677, cached v2 survives bundle v1 (s1-green.log)
- A5 gesture cases; first failure was fixture hit-target (overhanging ink), no impl change; emulator 2 passed (a5-final-emulator-2.log, a5-final-preview.png)
- flutter analyze clean (a5-final-analyze-2.log); flutter test 512 passed (a5-final-flutter-test.log); pytest 74 passed 114 skipped (mutashabihat-review-pytest.log)
- not run: Boox, authenticated web. pending gate: VPS provisioning.

## Step 7 round 2 — done
Astra: A1–A5, S1, S2 FIXED, no new. Sol reviewer: all FIXED + NEW MEDIUM mutashabihat.dart:186 `singleInstance:false` rejected by web SQLite backend → web runs without cache. Cross-verify: Astra KEEP (retracts A2 FIXED for web); Sol no disagreement. Disputed: none.
Writer fix 195b988: web keeps shared handle, native independent (mutashabihat.dart:190); red→green (round2-web-cache-{red-2,green}.log); analyze clean; flutter test 513 passed (round2-flutter-test.log); Android A2 passed (round2-a2-android-final.log); local web build + Chrome reload keeps v2, zero reload requests (round2-web-cache-browser-local.log). No third round; gate reads it.

## Step 8 — done
Gate Sonnet high r1 over 51929e1..195b988 + run docs: MEDIUM added comments/docstrings (kept), LOW R172 open guard used saved not shown state (kept), LOW offline launch spends daily claim (dropped: matches once-a-day default), LOW decoder ignores id pattern/unique ids (dropped: lenient only, no wrong output), LOW cells.json load couples openReader (dropped: acceptable). Re-checked A1–A5, S1, S2, 195b988: all FIXED; web shared handle does not reintroduce A2.
Writer rotated at FULL (01a26099 188k) → 01a260bb. G1 ab0d5a6 comments removed; G2 9b94f74 open only when saved+shown black or pinned (red test first); analyze clean, flutter test 513 passed (mutashabihat-g2-agreed-flutter.log). Claude finding: release_vps.sh required VPS_QURAN_INPUTS, breaking the plain release command → a2a1bc1 default /home/builder/inputs/grey-mushaf, env override kept; red→green, pytest 80 passed (mutashabihat-release-inputs-pytest.log).
Gate r2/r3 re-read fixed hunks: close.
gate sonnet high 51929e1..a2a1bc1 · dirty 50dfb2995ec9 (untracked: this run log, docs/runs/2026-12-10-mutashabihat-page-analysis.md; rest pre-existing not ours) · disputed: none · verdict close.
Post-gate (writer 01a260bb): provisioned only /home/builder/inputs/grey-mushaf/app/assets/index/cells.json (builder:builder 0644, sha matches), other inputs unchanged (mutashabihat-provision-transfer.log); remote check-inputs preflight exit 0 (mutashabihat-provision-check-inputs.log). No build, no container change.

Proofs:
- long-press black word, reveal only → page opens: gesture test + emulator (a5-final-emulator-2.log)
- unapplied mark: first press marks, second opens: gesture test
- tap unchanged (R3/R48/R167/R168): marks_test, bars_autohide_test pass; _tapWord untouched
- filters 16:127 → 27:70 only under whole Quran: page test + emulator
- R183 highlights; Yusuf 11/12 none (analysis premise corrected): page test
- R184/R185: page test + emulator screenshot
- offline first run uses bundle: native yes (tests + restart proof); web not observed (web needs login, by design)
- newer server version replaces bundle and survives restart: s1-green.log (separate PIDs); web reload round2-web-cache-browser-local.log
- zero reveal/mark/sync writes from page: gesture proof counts
- not observed: Boox (no device); authenticated production web; release APK (no release asked)

Next action: none for this feature; next app release (scripts/release_vps.sh) ships it.

## Release + tutorial video (owner ask, codex-only)
- Video by Astra video-maker 01a25ef4: ~/Videos/mushaf-mutashabihat.mp4 (56 s, 860×1864), «عرض المتشابهات والانتقال إلى مواضعها»; live /tutorials 4 cards anonymous, video 200/206 video/mp4, sha256 777436e4… matches, old 3 unchanged. Manifest 7aad929.
- Release 1.0.9 (a771382): dry run ok; APK 1.0.9 (code 2011) signer ok, latest 1.0.9, min 1.0.1 (optional); web deployed main.dart.js d3a05f01eb796f90. VPS inputs preflight passed both.
- not observed: phone/Boox install of 1.0.9.

## Tutorial video 5 (owner ask, codex-only, 2026-12-12)
- Astra video-maker 01a25ef4 recorded ~/Videos/mushaf-flagged-pages.mp4 (48.5 s, 860×1864, sha256 792b3746…) from a clean worktree of e67f8d0: «مراجعة صفحات الكلمات المعلّمة فقط». Frames checked by Claude. Live on /tutorials as card 5, old 4 unchanged (checksums matched). Video shows the unreleased clear-marks menu entry.
