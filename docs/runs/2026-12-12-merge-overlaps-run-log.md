# merge-overlaps run log (2026-12-12)

mode codex-only · route routine (dataset content + tooling + Claude skill; nothing on the sensitive list) · writer Sol high · pre-check Astra medium · reviewers Astra medium + Sol medium (cross-verified) · gate Sonnet high

Handoff: docs/runs/2026-12-12-merge-overlaps-handoff.md (R212).

## Baseline

- grey-mushaf base bb859d2; dirty before run (not ours): .claude/skills/quran-quick/{SKILL.md,references/modes.md,references/analyse.md}, app/lib/main.dart, app/lib/reveal_store.dart, app/test/{clear_marks_store_test,clear_marks_test,memory_reveal_store}.dart, docs/runs/2026-12-12-{clear-marks,surah-list-bar,telegram-apk}-*.md, pic/.
- quran-mutashabihat base 8d9ed2c, clean.

## Steps

- 0 baseline: done.
- Next action: Step 1 writer investigation (new writer-sol-high thread; 01a269d2 belongs to the telegram-apk run, which is open in another session).
- 1 investigate: done. Writer Sol high thread 01a269de-27ba-7432-be9a-e5d70b127b52. Plan: docs/runs/2026-12-12-merge-overlaps-plan.md.
  Claude verified: the three R212 examples are pair→family (data/002.json; dataset.py:100 pair = exactly 2 members); R212 counts all 184 subsets, so pair/family merge, only continuation (0 today) is skipped. Counts 701 entries, 184 subsets (68 family→family, 116 pair→family), 51 partial overlaps.
- 2 rulings: none new (R212 covers it). Claude defaults: pair/family compatible; distinct notes kept; report every run with before/after partial overlaps; candidate entries never merge with verified ones until checked (owner sees today's verified content; no candidates in release 7 data).
- 3 pre-check: done. Astra medium thread 01a269e4-9987-7c01-9915-5babef9b1da3: 3 HIGH (mixed status; equal-set import path; staging vs validation), 3 MEDIUM (citation identity/aliases; skill resumability/models; app v7→v8 proof), 1 LOW (format.md stable-id promise + removed-id map). Relayed to writer unverified.
- 4A implement dataset: done. quran-mutashabihat 8d9ed2c..8c5de99 (23e0a29 tooling+tests, 87ce159 data merge+reports, 8c5de99 v8 exports/docs).
  - pytest 63 passed exit 0 (docs/runs/shots/merge-full-green-final.log)
  - entries 701→546, members 2152→1721, strict subsets 184→0, identical 0, retired 155, aliases 91, skips 0, partial overlaps 51→34 (reports/merge-release-8.json)
  - preservation: 155 retired ids, 707 entry-target / 2168 member checks passed (docs/runs/shots/merge-preservation.log)
  - build v8 exit 0, deterministic 2 dist + 102 export files, largest per-surah CSV 252,225 B (docs/runs/shots/merge-determinism.log)
  - app loads v8 payload 546 entries, cached restart, flutter exit 0 (docs/runs/shots/merge-app-green.log)
  - examples asserted tests/test_merge_release.py:28
  - not run: reviews, QUL cross-check; pending gate: publish, check_live, tag v8, GitHub release
- 4B implement skill: done. Writer thread 01a269f5-07e0-7483-8f85-e4e50d804411 (replaced 01a269de at SOFT). grey-mushaf bb00b9a (parent f77f496; HEAD moved by other sessions' commits 6a4c509..f77f496, not ours).
  - pytest 153 passed, 120 skipped (PB_BIN unset) exit 0 (docs/runs/shots/import-shamela-pytest.log); import tests 13
  - real dataset CLI smoke exit 0, dataset unchanged (docs/runs/shots/import-shamela-real-api.log)
  - not run: live scrape, real model batches
- 5 review r1: Astra 01a269e4 + Sol medium 01a26a04-bd8f-77a1-8c19-176fb070c066, cross-verified, all agreed:
  - A1 MEDIUM dataset.py:246 note dedup on joined strings (A,B,A repeats)
  - A2 LOW dataset tests/app_payload_test.dart:29 proves v1→v8 not cached v7→v8
  - S3 MEDIUM run_import.py:199/242 changed book id reuses cached pages of the old book
  - B1 MEDIUM run-and-release.md:51 no README/CITATION + release-pinned test step; pin v8 assertions to frozen fixture
  - B2 LOW missing regressions: exhaustive base preservation, separated gap, cross-file survivor
  - disputed: none
- 7 fixes r1: dataset 8c5de99..563240d, grey-mushaf e183818. dataset pytest 73 passed; grey-mushaf pytest 154 passed/120 skipped; heavy flutter test cached v7→v8 passed (docs/runs/shots/step7-*.log). Migration from 8d9ed2c unchanged; 104 artifacts byte-identical.
- review r2 (required: 5 fixed): A1, A2, S3, B2 fixed (both reviewers). B1 partial: tests/test_spreadsheet.py:50 still pinned 1,722 rows (both). Astra LOW: MAINTAINING.md:39 missing MUTASHABIHAT_V7_DIST.
- fix r2: dataset 4ae12c6 (row count derived; MAINTAINING documented). red 1724≠1722 → green; dataset pytest 74 passed (docs/runs/shots/step7-r2-*.log). Flutter unchanged, not rerun.
- Next action: closing gate Sonnet high (dataset 8d9ed2c..4ae12c6; grey-mushaf bb00b9a + e183818 + run log/plan).
- 8 closing gate: Sonnet high. Round 1 on dataset 8d9ed2c..4ae12c6 + grey-mushaf bb00b9a, e183818: 0 C/H. Claude verified and kept G1 MEDIUM (run_import.py:25,318 staging rewrote all 98 files: sorted keys and ids), G2 MEDIUM (test_dataset.py:112 seed test pinned to v8), G3 LOW (comments), G4 LOW (no-op monkeypatch half), G5 LOW (release docs incomplete). Dropped: 6 (validator scoped by kind/status by design), 7 (rerunning the merge is idempotent).
  Fixed by the writer (thread 01a26a2b-d408-76b3-bb7a-1c0ebd4ab3ae, replaced 01a269f5 at SOFT): grey-mushaf 27aab79, dataset 1e8fa9e. 98/98 staged files byte-identical. Dataset 75 passed, grey-mushaf 156 passed/120 skipped.
  Gate re-read: all fixed. Dataset 75 passed exit 0, import tests 16 passed exit 0. Open LOWs (not blocking): the seed test no longer pins the ma-kasabat contrast word; MAINTAINING.md:49 has no recipe for rebuilding the frozen v8 dist.
  gate sonnet high 8d9ed2c..1e8fa9e (dataset); bb00b9a, e183818, 27aab79 (grey-mushaf). Untracked files read: this run log and the plan. Disputed findings: none.
- Next action: publish v8 from the gated sha (writer), then push both repos.
- VPS publish, after the gate, from 1e8fa9e: publish.py exit 0 (v8, 1,411,683 B). check_live exit 0: live version 8, 546 entries, v7 retained. Dataset main and tag v8 pushed at 1e8fa9e. GitHub release v8 has 4 assets (JSON 2,547,427 / CSV 1,664,410 / schema 7,687 / notice 2,403 B; hashes verified). Logs: docs/runs/shots/gatefix-release-8-publish/.
- Not observed: live scrape and real model batches of the import skill (needs a new book; first real run proves it).
- Next action: none. Follow-ups (LOW): pin the ma-kasabat contrast in the seed test against the frozen fixture; add a frozen v8 dist rebuild recipe to MAINTAINING.md.
- Claude patched: run_import.py:273, templates/run.json:11, SKILL.md:25, tests/test_import_shamela_book.py:209: check model gpt-6.1-sol → gpt-5.6-sol. The codex CLI refuses gpt-6.1-sol on this ChatGPT account (400 model_not_in_accessible_catalog, tested 2026-12-12). Import tests: 16 passed.
