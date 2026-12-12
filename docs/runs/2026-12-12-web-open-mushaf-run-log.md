# Web opens on the mushaf: run log

Mode: codex-only. From analysis: docs/runs/2026-12-12-web-open-mushaf-analysis.md (analysis base 1bad3f0; drift: only docs/rulings.md, R213–R214 added).
Base: a7b6773. Dirty, not this run: .claude/settings.json, .claude/skills/quran-quick/SKILL.md, .claude/skills/quran-quick/references/modes.md, .claude/skills/quran-quick/references/analyse.md, pic/. Created by this run: the analysis file and this log.

## Step 1 block

- Problem: the web build shows the sign-in screen when signed out, and the server refuses mushaf assets without a session cookie. R213/R214 want the web to open on the mushaf like the phone.
- Rulings: R213, R214 (settled before the run).
- Surfaces: app/lib/web_shell.dart, app/lib/main.dart, server/pb_hooks/web.pb.js, app/test/web_shell_test.dart, tests/test_pocketbase_rules.py, tests/test_mutashabihat.py.
- Proof: see the analysis file's acceptance proofs; the VPS deploy proof is pending gate.
- Sessions: route sensitive (PocketBase access rules; sign-in/out touches reveal sync). Writer Sol high, thread 01a26a2a-ce6a-7392-a650-a5a19cc0c215. Pre-check Astra medium (fresh). Reviewers Astra medium + Sol medium (fresh). Gate: Opus medium (session).

## Steps

- 0 baseline: done.
- Next action: writer plan (Step 1), then the Astra pre-check.
- 1 writer plan: done (writer 01a269e8, later rotated at FULL to 01a26a2a, then at SOFT to 01a26a8a).
- 3 pre-check Astra 01a26a54: 2 MEDIUM, 2 LOW (traversal sentinel, separate-launch persistence, superuser cookie on asset GET, Settings link); all folded in. R214's default corrected (link stays in Settings, d2e7e1b).
- 4 implement: 237dc3f. Analyze 0; flutter test 556 passed; PocketBase 95 passed; browser proof (scripts/web_open_mushaf_proof.mjs) 5 phases passed.
- 5 review r1 (Astra 01a26a54 + Sol 01a26a85, cross-verified): symlink escape in the asset route (agreed, seen live); integration proof used mocks and seeded data (MEDIUM, kept by both); expiry test never hit sync (LOW, kept by both). Disputed: none.
- 7 fix: 287f8ba (refuse symlinks), e39196e (real gesture → restart → real PocketBase sign-in merge; real 401 expiry). Analyze 0; flutter 556; PB 98; browser 5 phases; server holds both guest and account data.
- review r2: a symlinked private/ root was still followed (agreed, seen live). Fixed in 4403524 (root and ancestors checked; VPS layout read first: ordinary dirs). PB 100 passed; analyze 0.
- Full pytest: the only failures are unrelated (missing Playwright in test_open_signup_verify_page; earlier also the Shamela import tests from another session).
- 8 gate: Opus medium a7b6773..4403524 (feature commits 237dc3f, 287f8ba, e39196e, 4403524; unrelated 644eb3a, d2e7e1b, d857e2f, b41e92a, 21c3559 excluded). No uncommitted run work read besides this log. Closed. Gate note (LOW, not blocking): the asset route now reads each directory on the path per request; fine at this size.
- VPS after gate: only web.pb.js deployed (hot reload, container untouched). Production with no cookies: page JSON + font 200 with private, no-store; traversal 404; shell 200; health 200; legacy session POST 401.
- Not observed: Android device (no target; Android startup path unchanged in code).
- Pushed 3e3b9fe. Web published with `scripts/release_vps.sh web` (built at 75c7d0b, served main.dart.js cd3d18336bcf78db). Live: a fresh, isolated Chrome profile opens mushaf.ahmadjz.tech straight on al-Fatiha, signed out (docs/runs/shots/web-open-live-guest2-preview.jpg).
- Next action: none. Done.
