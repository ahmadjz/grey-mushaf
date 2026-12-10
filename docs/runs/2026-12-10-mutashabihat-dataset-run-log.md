# Mutashabihat dataset repo + VPS publish — run log

- mode: codex-only (owner, from analysis)
- analysis: `docs/runs/2026-12-10-mutashabihat-dataset-analysis.md` (analysis base 3238e32; drift to HEAD = `docs/rulings.md` only, R172–R178 ledger — no claims to revalidate)
- base: f8591e5
- dirty at start, not ours: `.claude/skills/quran-quick/SKILL.md`, `.claude/skills/quran-quick/references/modes.md`, `.claude/skills/quran-quick/references/analyse.md`, `docs/runs/2026-12-10-mutashabihat-page-analysis.md`, `pic/` (the dataset analysis file is ours to commit with this log)
- remote: ahmadjz/grey-mushaf ok

## Step 0 — done
## Step 1 — done

Problem: own CC0 mutashabihat dataset repo (schema, validator vs Imlaei word table, seeds, build) + versioned static publish on VPS.
Design (writer, verified at server/pb_hooks/tutorials.pb.js:4, vps-infra compose.yml:13, scripts/bundle_index.py:118): entry `{id, kind, members:[{ayah, ranges, diff?, source_ids}], sources, status, note?}`; sibling repo `/home/ahmadjz/Documents/quran-mutashabihat`; `data/NNN.json`; build → `mutashabihat.json` + `version.json`; served at `/datasets/mutashabihat/` via PocketBase hook routes from `/srv/mushaf.ahmadjz.tech/web/mutashabihat/`.
Surfaces: new repo; `server/pb_hooks/` (new route); VPS web dir.
Proof: validator+build tests red-first; all seeds validate against real Imlaei; seed text fixtures; PB HTTP route tests; pending gate: GitHub repo create/push, VPS hook deploy + publish + public GET/HEAD/hash.

## Step 2 — done
Rulings R179–R183 committed 9f36e06 (name quran-mutashabihat, CC0, owner examples sourced, Anfal two groups, family ما كسبت/ما عملت only). Claude default: URL `/datasets/mutashabihat/`.

## Step 3 — done
Astra pre-check 01a25fdd: 2 High (release integrity, route confinement + real PB tests), 3 Medium (seed text fixtures / diff evidence, validator contract, deployment completeness). Relayed unverified to writer.

## Step 4 — done

Sessions: route routine (no auth, no synced data, no local schema migration; new public repo + static VPS file) · writer Sol high `writer-sol-high` 01a25f21 (reused, 60k OK) · pre-check Astra medium (fresh) · reviewers Astra medium + Sol medium (fresh, cross-verified) · gate Sonnet high.

Writer 01a25f21: grey-mushaf 9f36e06..2d6ea52; quran-mutashabihat root..6a2e144 (no remote). All 5 pre-check items addressed, none disputed.
- dataset tests 26 passed (docs/runs/shots/mutashabihat-dataset-final.log)
- PB HTTP tests 17 passed, real PocketBase (docs/runs/shots/mutashabihat-http-green.log)
- local flow GET/HEAD/hash/version + retained v1 passed (docs/runs/shots/mutashabihat-local-live.log)
- grey-mushaf pytest 182 passed (docs/runs/shots/mutashabihat-grey-gate.log)
- not run: Flutter/device (no app change). pending gate: GitHub create/push, VPS provision/hooks/publish/live check.

## Step 5 — done
Astra 01a25fdd: no findings (checked all 27 ranges against real DB; forced-contention lock proof). Sol reviewer 01a25fee: 1 MEDIUM tests/test_publish.py:59 lock test scheduling-dependent. Cross-verify: Astra KEEP (MEDIUM); Sol rejects nothing of Astra's. Disputed: none.

## Step 7 — done
Writer rotated at SOFT (01a25f21 150k) → 01a25ff0. Fix b7a4e71 (quran-mutashabihat): deterministic overlap; red with locking disabled (3 failed, mutashabihat-lock-red.log), green 28 passed (mutashabihat-lock-green.log). Round 2 not needed (single MEDIUM, no sync/auth/migration/export).

## Step 8 — done
Gate Sonnet high r1: HIGH writer report pinned stale SHA (kept, fixed); MEDIUM provenance links to 9f36e06 not on origin (kept, handled by pushing grey-mushaf before publish); LOW comments vs owner zero-comment rule (kept, fixed); LOW stage dir in pb_hooks, rsync owner, test portability (dropped: harmless/by design). Writer fix: Quran d48f6ae, dataset e5c5421; dataset 28, PB HTTP 17, grey pytest 182 passed (docs/runs/shots/mutashabihat-style-*.log). Gate r2 re-read fixed hunks: nothing new; 28 + 17 re-run passed.
gate sonnet high f8591e5..d48f6ae + quran-mutashabihat root..e5c5421 · dirty 7cd0c636e56d (untracked: this run log, docs/runs/2026-12-10-mutashabihat-dataset-analysis.md) · disputed: none · verdict close.
Post-gate (writer 01a25ff0 for VPS; Claude for GitHub pushes): grey-mushaf pushed d48f6ae before publish; Claude created https://github.com/ahmadjz/quran-mutashabihat (public) and pushed main e5c5421.
- provision /srv/mushaf.ahmadjz.tech/web/mutashabihat ok (mutashabihat-post-gate-provision.log)
- hooks deployed, pocketbase-mushaf healthy 200 (mutashabihat-post-gate-hooks-health.log)
- publish v1 8,829 bytes sha256 a0f2b307… (mutashabihat-post-gate-publish.log)
- live version.json + releases/1/mutashabihat.json 200 application/json, no-store / immutable, hash match (mutashabihat-post-gate-http.log); Claude re-checked: 7 entries, sha a0f2b307, encoded traversal 404
- other sites smoke 200, mushaf asset 401 (mutashabihat-post-gate-live.log)
- not observed: Flutter/device (no app change; app download is feature 2)

Next action: feature 2, `docs/runs/2026-12-10-mutashabihat-page-analysis.md` (app page + download from https://mushaf.ahmadjz.tech/datasets/mutashabihat/version.json).
