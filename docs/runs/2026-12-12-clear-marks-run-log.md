# clear-marks run log

mode codex-only · route sensitive (bulk removal of synced reveals and marks) · base fe8b770

Dirty at start, not ours: .claude/skills/quran-quick/SKILL.md, references/modes.md, references/analyse.md, pic/

## Step 1 (done)

**Problem.** No way to clear every mark on a page or across the whole Quran; only the per-word tap box "Clear all" (R62, `app/lib/main.dart:1681`).

**Findings (Sol high, verified by Claude at cited lines).**
- Visible counts as a mark (R46). Per-word Clear all enqueues `WordAction(key,false)` (skips pinned edge words) and `MarkAction(key,kind,null)` per line/shape (`main.dart:1683-1692`).
- Removals are appended actions, synced one POST per action (`sync.dart:527-541`); PocketBase batch API disabled (`server/pb_migrations/1763650000_sync_collections.js:69`).
- No bulk clear exists in store, ⋮ menu (`main.dart:2133+`) or Settings.
- Reveal counts, bookmarks, wird stay untouched by removals.

**Options for sync.** (a) bulk local transaction that appends per-word removal actions, existing protocol, no server change; clears what this device knows now. (b) new scope-clear record type: one record, also beats unseen older marks from other devices; needs schema + protocol + old-client plan.

**Rulings needed.** scope (visible too?), placement, landscape, undo, other-device unsynced marks.

**Surfaces.** app reader ⋮ menu, Settings, reveal store, sync; web shares the same code.

**Proof.** unit: page/spread boundaries, all mark combos, edge words, counts/bookmarks/wird unchanged, cancel no-op, pending-save ordering. integration: clear offline → restart → reconnect → second device agrees. live: phone + web, landscape wording.

**Sessions.** writer gpt-6.1-sol high `01a266c8-9a1a-78c2-85c3-51c92537dc1e` · pre-check gpt-6-astra medium (fresh) · reviewers gpt-6-astra medium + gpt-6.1-sol medium (fresh) · closing gate Opus medium (full, sensitive).

## Step 2 (done)

R193–R198 (c33900a), R201 (3ed9a26; first committed as R199, renumbered after another session took R199–R200). Claude's defaults in R201: edge-word stored reveal cleared; version from build.
Re-analysis by Sol high + fresh Astra medium: docs/runs/2026-12-12-clear-marks-analysis.md. Astra's blind analysis doubles as the Step 3 pre-check; both agree.

## Step 3 (done)
Astra's blind analysis (01a2696e) served as the pre-check; items relayed to the writer.

## Step 4 (done)
Writer Sol high 01a26977 (replaced 01a266c8 at SOFT). Commits 5aced42 store, db16651 reader, b782170 menu/Settings/version.
Evidence docs/runs/shots/clear-evidence.txt: analyze ok; 534 tests; Android 3; Chrome 2; 1,000-removal sync stress.

## Step 5–7 (done)
r1 Astra 01a2696e + Sol 01a2698f, cross-verified: H1 press-time boundary (kept both), M proof gap HTTP pull/process loss (kept), L version bidi (kept), L web version mocked (kept), failed-save drops clear (disputed: Sol reject, Astra LOW) → fixed with a notice.
Fixes fed05d4, 3a80092 (538 tests, Android 6, force-stop PID 6691→6963 recovery + peer HTTP pull of word/line/shape, web version.json 1.0.11+13).
r2 both kept HIGH: membership not captured (Sol reproduced, clear-r2-cutoff-probe.log); Astra M clock rollback.
Fixes f7fafde, 7c936c3 (545 tests, Android 11). f7fafde swept in another session's staged Telegram hunks; a9854c9 reverts them; net Telegram change = only that session's 6a4c509; their staged work left staged.

## Step 8 (done)
gate opus medium fe8b770..7c936c3: read clearMarks/captureMarks (reveal_store.dart:816-890), caches loaded whole at open (so whole-Quran snapshot is complete), _after monotonic, _confirmClear flow, Settings. Disputed failed-save: kept as notice (fixed). No new findings.
Claude patched: app/lib/main.dart, app/lib/reveal_store.dart - removed 3 doc + 3 inline comments (owner style rule), 4b22eb6; flutter analyze ok.
not observed: real-server two-device sync (protocol unchanged; mock-HTTP peer pull proven); deployed web version fetch (local build version.json proven); Boox.

**Next action.** Owner: release when wanted; then surah-list-bar via its analysis file.
