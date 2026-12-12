# Tutorial video skill — 2026-12-12

mode codex-only · route sensitive (posting uses Telegram bot secrets on the VPS) · writer gpt-6.1-sol high (01a26a92-c851-76d2-b32a-ad71f02f02ab) · pre-check gpt-6-astra medium (fresh) · reviewers gpt-6-astra medium + gpt-6.1-sol medium (fresh), cross-verified · gate Opus medium full check

base fda16a0. Dirty at start (not ours): .claude/settings.json, .claude/skills/quran-quick/SKILL.md, .claude/skills/quran-quick/references/modes.md, .claude/skills/quran-quick/references/analyse.md, docs/runs/2026-12-12-shamela-import-skill-{analysis,run-log}.md, pic/.

Ask: a repo skill that makes a tutorial video for one feature, publishes it on /tutorials and posts it to @thabit_mushaf as a real video (no GIF), idempotent.

## Steps
- 0 baseline: done
- 1 investigate: done (verified: repo manifest has 4 entries vs 5 live; web_shell loads reader signed out so no demo patch; publisher needs every listed mp4)

Problem: videos are recorded, published and posted by hand each time; posters were one-offs in VPS /tmp.
Surfaces: new .claude/skills/tutorial-video/ (SKILL.md, references, template, run_tutorial.py, record_tutorial.mjs + lock), scripts/post_tutorial_telegram.py (VPS), scripts/publish_tutorials.sh live-manifest checksum guard, server/tutorials/manifest.json resync to live (5 entries).
Proof: recorder test run on a sample feature (local mp4 passes media checks: 860x1864 h264 yuv420p 30fps silent faststart); poster unit tests (pending state, animated rejection, old-state compat); publisher stale-manifest refusal test; VPS dry-run pending gate.
Claude's defaults: skill records with its own locked Playwright; repo manifest resynced to live.
- 2 rulings: asked

Next action: owner rulings, then Astra pre-check.
- 2 rulings: done — R218 released version, R219 publish straight away (no preview), R220 skill writes captions; committed 70d2621
- 3 pre-check: done — Astra 01a26b12 (8 findings: 3 HIGH, 4 MED, 1 LOW), relayed; writer accepted all 8. Writer rotated to gpt-6.2-sol high 01a26b0f (model change). Plan docs/runs/2026-12-12-tutorial-video-skill-plan.md
- 4 implement: done — commits bb1a2ca, 1c93b84, 6591bd4 (concurrent sessions also committed 9b9c62f, 60e840c, daea50d, b7f3c79 on main; not ours)
  - tutorial tests 40 passed (docs/runs/shots/tutorial-video/pytest-tutorial-6591bd4.log)
  - recorder checks 3 passed
  - local publisher: existing entry preserved, sample byte-identical
  - live signed-out recording, release 1.0.13: long-press reveal + tap restore; mp4 12.03 s 860x1864 h264 yuv420p 30fps silent faststart (docs/runs/shots/tutorial-video/reveal-local-retry/)
  - full pytest 346 passed, 3 skipped (pytest-6591bd4-assets.log)
  - website publish, VPS poster staging, Telegram dry run: pending gate

Next action: Step 5 review (Astra 01a26b12 + fresh Sol medium), cross-verify.
- 5 review r1: done — Astra 01a26b12 + Sol 01a26b2e, cross-verified, all agreed. Merged: H publisher writes NaN → 503 listing (publish_tutorials.sh:64); H dedup by filename only, rename resends (post_tutorial_telegram.py:136); H incomplete ledger resends confirmed tutorial (:46,:216); M release not rechecked at publish (run_tutorial.py:109); M leading-space title → pending (:94); M orphan staging worker blocks retries (stage_poster.sh:27, run_tutorial.py:219); M no GIF reconciliation path after lost ack (:166); L English-only cards pass + signedOut unconditional; L orchestration test all mocked. Disputed: none.

Next action: Step 7 fixes on writer thread, then r2 (HIGH confirmed).
- 7 fix r1: done — writer rotated (SOFT) to 01a26b35; commits d1d1291, 11794ad. 370 full pytest passed, 53 tutorial, 5 recorder; combined record CLI at 11794ad exit 0 on live 1.0.13 b15 (docs/runs/shots/tutorial-video/reveal-combined-11794ad/)
- review r2: all 9 r1 findings FIXED per both reviewers except A2 dry-run half (Astra NOT FIXED: dry-run passes on a missing confirmed row). New, agreed by both: H retry after website append but before poster ticket loses `new` → tutorial blocked forever (run_tutorial.py:286); H renamed duplicate appended to website before fingerprint rejection, then blocks later tutorials (post_tutorial_telegram.py:194); M dry-run ignores missing ledger rows (:235); M deleted-animation row blocks every later tutorial with no recovery (:199); L UTF-16 boundary assert moved into NaN param test (tests/test_tutorials.py:290). No third round: carried into the closing gate.

Next action: closing gate (Opus medium) — gate findings to writer.
- 8 closing gate: Opus medium full check fda16a0..8812c5f (our commits bb1a2ca 1c93b84 6591bd4 d1d1291 11794ad 47fdcf5 8812c5f; concurrent-session commits excluded). Gate findings G1–G6 (r2 carry-overs + SKILL.md wording) verified by Claude, fixed by writer 01a26b4a in 47fdcf5, 8812c5f; gate re-read fixed lines (intent file, preflight before append, retry mode fail-closed, shlex-quoted ssh args): closed. Disputed: none. Fix evidence: red-first 7 failures; full pytest 377 passed, tutorial 60, recorder 5.
  gate opus-medium fda16a0..8812c5f · dirty 30f64450a338 (untracked read: this run log only)

Next action: VPS no-send poster dry run (post-gate), then push.
- VPS proofs (post-gate, no send): poster dry run for mushaf-reveal.mp4 exit 0, existing fingerprint 6455d1c2…; preflight for a new candidate passed; 0 stage dirs left; tutorials.json sha 921043a6… and website manifest unchanged before/after (docs/runs/shots/tutorial-video/no-send-8812c5f.BQdhzM/).
- not observed: a real end-to-end publish of a new tutorial (no feature video requested yet); first real run of /tutorial-video will be the live proof.

Next action: first real /tutorial-video run on a feature the owner names.
