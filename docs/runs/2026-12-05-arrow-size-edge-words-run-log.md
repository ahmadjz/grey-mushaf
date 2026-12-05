# Arrow size, page edge words, download page text — run log

mode default · base 1ff2f51 · dirty at start (owner's, untouched): .claude/codex-worker-rules.md, .claude/skills/quran-quick/SKILL.md, .claude/skills/quran-quick/references/modes.md

## Step 1 — done
Problem: owner asks an arrow-size slider, a page edge-word display toggle, a description on /app, optional release.
Rulings needed: none open; R135–R138 + Claude defaults written from the ask (a28d73e).
Surfaces: app/lib/main.dart (_arrowSize :277, _arrow :2049, _openSettings :724, _tapWord :1206, drag reveal :1197, mark box :1219, _page :2085), app/lib/page_ink.dart (PageInkController.color :146, _inputs :356), app/lib/reader_settings.dart, app/lib/reveal_store.dart (local_metadata prefs :312–:337, load :440–:530), server/pb_hooks/app_config.js:129, tests/test_pocketbase_rules.py /app tests.
Proof: widget tests for slider/persist/edge paint/tap guard/cache refresh; integration settings restart; emulator screenshot of edges on + big arrows; /app served text on VPS; release published optional.
Sessions: route routine (local display prefs in local_metadata, no sync or schema change). Writer Opus medium (session). Pre-check Sol medium 01a247a7. Reviewers Fable medium + fresh Sol medium.
Verified premise: all 604 pages end on an ayah number and none starts mid-ayah.

## Step 2 — done (no questions; rulings from the ask)
## Step 3 — done
Pre-check 01a247a7: 8 items, all kept (settings fakes, MediaQuery in initState, mark box reveal paths, Slider finders, cache/semantics coverage, deploy_web args, ayah-line flattening).


## Step 4 — done (Opus session)
Commits: 50af140 app (slider, edge words, store prefs, R75 test → 52/72), e8c7d33 /app description, 45c5476 long-press test, 464c4a6 1.0.2+4, 3d98bd8 /app icon + layout (owner follow-up mid-run).
- flutter analyze: no issues
- flutter test (full): 297 passed, 1 failed (R75 test still on 44/64) → updated; top_bar 16 passed; arrow_size_edges 7 passed
- long-press guard: test red with guard removed, green with it
- integration reader_settings_test on Medium_Phone emulator: 1 passed (arrow size/edges persist, invalid 43/97/NaN/inf/200 rejected)
- pytest tests/ (PB_BIN tariq 0.40.4): 107 passed; /app description test red before the hook change
- live emulator (debug x64): slider to 96, toggle on; reader page 1 shows 1:1:1 and 1:7:9 ظاهر (count 0), ayah ٧ number grey, 96 px arrows (docs/runs/shots/ae-settings-preview.png, ae-reader-preview.png)
- /app restyle previewed locally at 390 px (docs/runs/shots/ae-app-page-preview.png)
- not run: full widget suite after the last test-only commits (only the touched files re-run); phone/Boox install

## Step 5–7 — done
r1 Fable medium: 0/0/1 (C/H/M) MEDIUM long-press guard untested → fixed 45c5476; LOW spread/offscreen repaint coverage left (code path verified by both).
r1 Sol medium 01a247b1: no defects; P2/P3 coverage gaps (spread, dark, SnackBar, load NaN) left as LOW.
r2 Sol (owner's page follow-up + fix): no defects.

## Step 8
VPS: /srv/mushaf.ahmadjz.tech/pb_hooks/app_config.js deployed (backup /srv/mushaf.ahmadjz.tech/app_config.js.backup-20261205), sha256 eaf4bf21… = local, /api/health 200, /app serves the description and icon.
Release: owner stopped the APK upload at 44% ("don't upload apk, still plenty to do"). Server still offers 1.0.1 (config checked). App is versioned 1.0.2+4 with its CHANGELOG entry; the next release reuses or extends it. Partial upload left at vps:/tmp/mushaf-publish (rsync resumes it). Web not redeployed.
Not observed: phone/Boox install.

Next action: none for this ask; release 1.0.2 (optional) when the owner says.
