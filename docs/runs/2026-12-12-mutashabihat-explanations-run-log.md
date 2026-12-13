# Mutashabihat explanations, feature 1 (dataset + import skill + backfill) — run log

- mode: codex-only (flag overrides the analysis's default)
- analysis: docs/runs/2026-12-12-mutashabihat-explanations-analysis.md (analysis base 55b150d; drift to
  HEAD only page-slider files + ledger, none in scope; claims unchanged)
- base: 7f84a85 (Quran repo); dataset repo quran-mutashabihat 8ad1027 (v9, clean)
- dirty at start, not ours: .claude/settings.json, .claude/skills/quran-quick/SKILL.md,
  .claude/skills/quran-quick/references/modes.md, .claude/skills/quran-quick/references/analyse.md,
  app/lib/main.dart, docs/runs/2026-12-12-mutashabihat-explanations-analysis.md,
  docs/runs/2026-12-12-page-slider-*.md, pic/
- rulings: R223–R227 settled (commit 37cf07b)
- route: sensitive (public CC0 dataset release and payload older apps download)

## Step 0 baseline — done

## Step 1 investigate — done

Writer thread: writer-sol-high 01a26b9d-4156-78d3-a067-97817aad581a (gpt-6.2-sol high).

Problem: add optional `explanations[]` {source_id, ayahs, quote, summary} per entry (schema.json:4-24,
export/schema.json:189), validator (dataset.py:90), R212 merge remap (dataset.py:205), exports
(dataset.py:318, export.py:49), CSV column; import skill extract/check templates + explanation-only
backfill mode in run_import.py; backfill four books (61 batches, ~122 codex exec calls + 8 preflight,
~10.8M tokens est.; Astra medium extracts, Sol medium checks per skill SKILL.md:35); release v10 pending gate.
Rulings needed: none from owner (both writer questions invisible to owner, Claude defaults below).
Surfaces: quran-mutashabihat repo (schemas, tools, tests, data, exports, docs); Quran repo
.claude/skills/import-shamela-book/.
Proof: red-first validator/merge/runner tests; v9 entries byte-equal after stripping explanations;
repeat backfill stable; example family scopes (Burhan all 3, Durra 2:49/14:6, Milak Q1–2 2:49/7:141 +
Q3 2:49/14:6, Kashf all 3); old app reader on v10 payload; every CSV shard < 512,000 bytes.
Writer premise correction: example family has five citation scopes across four books, not three.

Claude defaults: CSV over the gate → numbered parts (one table split, combined download kept);
portable format id bumps to `mutashabihat-portable-v2` (additive field, strict v1 validators would reject).

Sessions: writer Sol high (new thread, writer-sol-high 01a26b56 at SOFT, 01a26b7d at FULL);
pre-check Astra medium (fresh); reviewers Astra medium + Sol medium (fresh), cross-verified;
gate Opus medium full check (sensitive).

## Step 2 rulings — done (none needed; R223–R227 settled)

## Step 3 pre-check — done

Astra medium 01a26ba0-c718-7162-ba3c-1283cae8dec8: 9 HIGH, 4 MEDIUM, 2 LOW (licensing gate per edition,
app_payload_test hardcodes v7→v8, old reader 10,000,000-byte cap app/lib/mutashabihat.dart:271, Milak item
spanning two entries data/001.json:341,554, two Milak citation ids data/002.json:2287, multi-target R212
alias dataset.py:272, per-explanation review evidence, zero-explanation pass, 46 cross-batch citations,
Durra pilot has no citations before p215, numbered-shard cleanup export.py:97, portable-v1 hardcoded,
oversized single row). Relayed unverified to writer.

Next action: writer implements phase A (code + tests), then pilots, then backfill.

## Step 4 implement — phase A + pilots done

- dataset 8ad1027..0af2c5a; Quran 9e1133e, e841eed (parent 8e170ab, another session's commits in between)
- gate: dataset pytest 84 passed; Quran pytest 392 passed (docs/runs/shots/explanations-*-tests*.log)
- pilot sample: 591 entries kept; old app reader download + cache reopen ok; payload 2,034,986 B (<10,000,000);
  99 CSV shards all <512,000 (max 002-01.csv 511,326)
- pilots: Durra p201–240 12 expl, Burhan p1–40 130, Milak p1–40 74, Kashf p1–40 64; 832,754 tokens;
  projected 7.16M tokens / 114 calls remaining
- all 13 pre-check items reported folded in, none rejected

Next action: full backfill run, then final payload/shard proofs.

## Step 4 backfill — running

- writer rotated at SOFT → 01a26bbb-92c2-7d73-8474-f66938abc691
- detached queue (docs/runs/shots/explanations-backfill-queue.py, pid 2981662) runs the four books, then
  explanations-v10-check-after-queue.sh (proof script + old-reader flutter test)
- checkpoint: 146 citations → 297 explanations + 1 evidenced exclusion; 591 v9 entries byte-equal after strip;
  repeat assembly/merge byte-stable; Quran pytest 392 passed (rerun)
- Milak pilot re-queued (checker split Q3 into two single-ayah excerpts)

Next action: wait for queue + check script, then writer: final proofs, gates, local dataset commit.

## Paused 2026-12-12 ~23:55 (owner asleep, machine restart)

Stopped deliberately: SIGTERM to queue (2981662), check-after script (3004056), Durra supervisor
(2962148). Durra status.json: interrupted, exit -15, 17/35 batches checked. Burhan, Milak, Kashf: pilot
only (Milak pilot still needs its revised re-run: Q3 must be one answer scoped 2:49/14:6 under `milak`).
Feature 2 may be running in another session: the old-reader proof in
explanations-v10-check-after-queue.sh pins app/lib/mutashabihat.dart to af41d31; if that file changed,
run the old-reader test against the af41d31 blob instead.

Next action (resume): reply on writer thread 01a26bbb-92c2-7d73-8474-f66938abc691 (check codex_usage
first): relaunch Durra with its identical config (launch_import.py
assets-src/books/durrat-al-tanzil/import/release-10-explanations/config.json, no --stop-after; valid
batches are reused), then restart docs/runs/shots/explanations-backfill-queue.py (its else-branch only
waits on Durra, so Durra must be relaunched first) and explanations-v10-check-after-queue.sh. Then final
proofs, gates, local dataset commit → Step 5 review (Astra 01a26ba0 thread is pre-check; reviewers fresh).

## Resumed 2026-12-13

- Durra relaunched from 17 checked; queue + check-after restarted detached. Old-reader proof moved to a
  detached worktree at af41d31 (Feature 2 has uncommitted app/lib/mutashabihat*.dart); rehearsal passed.
- checkpoint: Durra 21/35; 285 citations → 675 explanations + 1 evidenced exclusion (of 1,483 v9 book
  citation records).

Next action: wait for queue + check script, then writer finishes proofs/gates/local commit.

## Step 4 backfill — done (2026-12-13 ~14:50)

- all four books completed, exit 0: Durra 35/35, Burhan 5/5, Milak 13/13 (revised pilot ok), Kashf 8/8
- reconciliation (pinned citations → explained / excluded / explanations): Durra 290 → 289/1/730;
  Burhan 461 → 447/14/740; Milak 390 → 387/3/896; Kashf 342 → 323/19/449. Total 2,815 explanations.
- example family: burhan [2:49,7:141,14:6]; durra [14:6],[2:49,14:6] (none on 7:141); milak [2:49,14:6];
  milak-2a6656a64a0c [2:49,7:141]×2; kashf five scopes incl. all three
- 591 v9 entries byte-equal after removing explanations; repeat assembly/merge byte-stable
- app payload 3,705,679 B / 10,000,000; 102 CSV shards all <512,000 (max 006-01.csv 510,713)
- old reader af41d31 (worktree): downloads v10 from cached v9, cached restart ok — 1 passed
  (docs/runs/shots/explanations-v10-proof.log, explanations-v10-old-reader.log)

Next action: writer reruns gates, commits data/exports locally in dataset repo → Step 5 review.

## Step 4 finish — done
- dataset 8ad1027..0bfd2b9 (0bfd2b9 = v10 backfill, local only); dataset pytest 84, Quran pytest 392; worktree removed

## Step 5 review r1 — done (cross-verified)
- Astra 01a26ba0 + Sol 01a26f3d-2703-7ba1-80d6-0d92e6990fe9; every finding KEPT by the other side; 0 disputed
- HIGH: A1 rights gate accepts REPLACE: placeholders (run_import.py:174–181); A2/S2 regular import passes
  with no explanations and no exclusions (run_import.py:447–459); S1 Milak Q3 quote has OCR typo
  «بسومونكم» as Qur'an text, verbatim check blocks fixing it (data/002.json:3878)
- MED: S3 regular-import page ownership not enforced (run_import.py:458); A3 summary fidelity untested
  beyond flags (tests/...:883); A4/S4 Durra 14:6 summary exceeds its quote (data/002.json:3819);
  A5 Burhan item 118 excluded, citation ends p53, answer p54 (data/006.json:3437)
- LOW: A6/S5 CSV notice test narrowed (tests/test_export.py:144); A7 no >10,000,000 regression, Dart proof
  rejects exactly 10,000,000

Next action: writer fixes (Step 7), then r2 review (HIGH confirmed).

## Step 7 fixes r1 — done
- writer rotated at SOFT → 01a26f42-6301-7ca3-9055-9b16cbb1c379; Quran 8cfc9f3; dataset 92fae91, f2d9631
- Quran pytest 413, dataset pytest 85; 2,817 explanations / 35 exclusions; 19 OCR corrections in 17 quotes;
  591 byte-equal; payload 3,708,067 B; 102 shards (max 510,661); old reader ok incl. exactly 10,000,000 B

## Review r2 — done (cross-verified, all KEPT, 0 disputed)
- fixed: A1, A2/S2, S3, A4/S4, A6/S5, A7
- HIGH: OCR correction accepts arbitrary rewrites (run_import.py:193–225) [T1/U2]; remaining Qur'an typos in
  quotes «يذتحون», «أبنائكم/نسائكم» (data/002.json:3851,3878) [U1]; stale dist/ (2,815) is what the
  documented publish command would ship (dist/version.json, MAINTAINING.md:186) [T2]
- MED: continuation accepts unrelated later text (item 119 as 118; p41 quote for p39 citation)
  (run_import.py:223–261) [T3/U3]; Burhan 118 public locator still p53, quote is p54 (data/006.json:3437) [U4];
  lexical hedge check both bypassable and rejects faithful summaries (run_import.py:233–236) [T4/U5]
- LOW: README.md:72 says 2,815 [U6]

Next action: writer fixes r2 findings → closing gate (Opus medium full check; no third review round).

## Step 7 fixes r2 — done
- writer rotated at SOFT → 01a26f54-8ab5-7df0-89be-4cff9c9a771b; Quran d161756; dataset d6e2461
- Quran pytest 427 (writer), dataset 87; 9 more verse-text OCR fixes in 4 quotes (يذتحون, أبنائكم×5,
  نسائكم, شهدائكم, ءآمنوا); Burhan 118 locator pp.53–54 (only allowlisted v9 change); dist == fresh HEAD build;
  payload 3,708,078 B; max shard 510,657 B; old reader ok

## Closing gate — closed
gate opus-5.5 medium: Quran 7f84a85..d161756 (import-shamela-book files + tests only), dataset 8ad1027..d6e2461,
plus this run log. No uncommitted run files read.
- re-ran: dataset pytest 87 passed; tests/test_import_shamela_book.py 98 passed
- verified at lines: rights gate rejects placeholders (run_import.py:174–182) and real configs state a
  classical-author-only basis; OCR edits ≤2 chars/token, same token count, verse words must match Tanzil
  (run_import.py:314–377); continuation limited to the next page and cut at the next numbered item
  (run_import.py:302–311, 393–402); regular imports reconcile every citation + ownership (659–684);
  check.tmpl rejects negated/hardened qualifiers (lexical summary check removed, Claude default);
  publish.py --check-head/--after-gate refuse a dist that differs from a fresh HEAD build
- data: 2,817 explanations (burhan 742, durra 730, milak 896, kashf 449); no «يذتحون»/«بسومونكم» left;
  example family: durra only 14:6 and 2:49+14:6; milak-2a6656a64a0c 2:49+7:141 ×2; milak 2:49+14:6;
  milak/burhan/kashf answer يذبحون vs يقتلون directly
- disputed: none (all r1/r2 findings cross-KEPT, all fixed). Accepted limits: summary meaning is checked
  by the independent checker, not mechanically; OCR originals listed in docs/release-10.md.
- dirty files not ours (excluded): .claude/codex-worker-rules.md, .claude/skills/import-shamela-book/
  references/phase-b-1403.md, CLAUDE.md, AGENTS.md, quran-quick refs, Feature 2 app files

Next action: writer publishes v10 (VPS + GitHub release) from d6e2461, live checks; then push both repos.

## Step 8 publish + close
- VPS publish (writer, after gate) from d6e2461: live version.json v10, 3,708,078 B, sha256 d0c3a388…d4114 MATCH; v9 still 200
- check_live.py stale R56 assertion (expected 401 on signed-out mushaf asset; R213 made it public) →
  Claude patched: quran-mutashabihat/tools/check_live.py:53-54 - expect 200 per R213 (commit 308d20d, gate re-read);
  rerun: all live checks pass incl. R213 asset 200 and other sites 200
- dataset repo pushed 8ad1027..308d20d + tag v10; GitHub release v10 (4 assets, hash-compared after upload)

review    r1 3H/4M/2L (A+S) → all fixed · r2 3H/3M/1L → all fixed · disputed 0
gate      opus-5.5 medium 8ad1027..d6e2461 (+308d20d patch), Quran 7f84a85..d161756
