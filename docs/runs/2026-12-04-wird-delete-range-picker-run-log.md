# 2026-12-04 · wird delete + range picker

mode balanced · base fd8e250 · dirty (not mine): .claude/codex-worker-rules.md, .claude/skills/quran-quick/SKILL.md, .claude/skills/quran-quick/references/modes.md

## Step 1 — done

Problem
- A saved plan can never be removed: الخطة's save sends `null` for an empty section
  (app/lib/wird_screen.dart:906-938), and `validWird` (app/lib/wird_data.dart:26-36) plus the server
  hook (server/pb_hooks/wird.pb.js:12) reject a plan action with empty ranges. Plans are append-only
  actions settled latest-wins (app/lib/reveal_store.dart:776-845), so removal needs a "removed" action.
- Ranges are typed as free text "١-٤٠٤، ٥١٥-٥٣٧" (parseRanges, wird_screen.dart:780-793).

Rulings needed: what delete removes (history?), confirmation, picker unit (pages vs surah), layout.

Surfaces: wird_screen.dart (_PlanEditor, _load), wird_data.dart validWird, server wird.pb.js (VPS
deploy), sync.dart parseRemote (uses validWird), tests wird_screen/wird_sync/wird_unset_plan.

Proof: widget tests for delete + picker; sync test that a removal reaches a second device; server
hook accepts removal; emulator screenshot of the new الخطة.

Sessions: route sensitive (adds a synced removal action and changes the server validation hook) →
writer Opus medium (session); pre-check Sol medium fresh; review Sol medium fresh + Sonnet high, then
Opus full check.

Next action: Step 2 rulings.

## Step 2 — done
Owner: 1A 2A 3A 4A → R131–R134 (3b5a6f2). Claude's defaults appended to rulings.md.

## Step 3 — done
Pre-check Sol medium fresh 01a24194. Kept: old 1.0.0 skips removals for good (→ one-time plan
re-pull), per-card drafts must survive the other card's save, server tests. Stats hidden after
delete taken as Claude's default (R122/R125).

## Step 4 — done (writer Opus medium, session)
0658d70 removal action (app + hook + tests) · 7985c68 two cards, range rows, delete · 3d1724d fixes ·
c0fa147 device proofs · db26608 hook start/at parity.
- flutter analyze: no issues
- flutter test: 292 passed (docs/runs/shots/wird-full2.log)
- pytest tests/ (PB_BIN tariq 0.40.4): 107 passed (wird-pytest2.log)
- emulator Medium_Phone: wird_store_test + wird_review_start_test 6 passed (wird-integ.log)
- emulator drive wird_unset_plan_test: review-only → add hifz → delete review → 2 cards; screenshot
  docs/runs/shots/plan-cards/plan-cards-preview.png (cards, rows, chips seen)

## Step 5–7 — done
Reviewers: Sol medium fresh 01a2419d, Sonnet high (Agent).
r1: Sol P1 rollout (kept → re-pull), P2 stats (Claude default), P3 last-row ✕ (fixed);
Sonnet M snackbar lost on remount (fixed), M _hifzDays stale (fixed), M no real-store removal test
(fixed, device test), LOWs left. r2 (sync touched): no new C/H/M from either; Sol's pre-existing
server start/at parity gap fixed in db26608.

## Step 8
VPS: /srv/mushaf.ahmadjz.tech/pb_hooks/wird.pb.js deployed (backup wird.pb.js.backup-20261204),
sha256 68ffc6f4… matches, container restarted on change, /api/health 200.
Release (owner: go ahead): 1.0.1+3 (5d3046c), arm64 APK code 2003 published with --min 1.0.1 in
21:52; public file 200, 93,139,948 B = local; config for 1.0.0 → update required, 1.0.1 → none; /app
shows «تحميل الإصدار 1.0.1». Web redeployed (backup web.backup-20261204); served main.dart.js
carries the new code. Not observed: install on phone/Boox.
