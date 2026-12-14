# Mutashabihat dataset check on every open — run log

- mode: codex-only · route routine (fetch frequency of a public file; nothing saved/synced beyond the
  existing cache) · base f1a6eef
- ruling: R229 (owner, commit f1a6eef); release 1.0.17 requested by owner
- cause: app/lib/mutashabihat.dart:456–464 skips the check within 1 day (in-memory `_attempted` and SQLite
  `claim()` at :326); a phone that checked just before v10 went live waits up to 24 h
- dirty at start, not ours: .claude/*, AGENTS.md, CLAUDE.md, pic/
- sessions: writer Sol high 01a270c0-a5e6-75d2-901c-98e26a61b435; pre-check skipped (one-file, known cause,
  not sensitive); reviewers Astra medium + Sol medium (fresh), cross-verified; gate Sonnet high

Next action: writer implements test-first.

## Step 4 implement — done
- commit e2e5c89 (f1a6eef..e2e5c89): throttles removed in MutashabihatRepository._check; `attempted` column kept
- red docs/runs/shots/check-every-open-red.log; targeted 82 passed; full suite 616 passed; analyze clean
- Android API 37: two cold starts 2.6 s apart each fetched version.json (manifest only); resume downloaded a
  newer version (check-every-open-device.log); Chrome reload proof passed (check-every-open-web-proof.log)

## Step 5 review — done
- Astra 01a27359 + Sol 01a2735a: no blocking findings, consistent; open item Android Impeller raster SIGSEGV
- writer reran with Impeller on: crashes once in two at base f1a6eef AND at e2e5c89 → pre-existing, not
  this change (check-every-open-impeller-*-result.log)

Next action: closing gate (Sonnet high), then release 1.0.17 (optional update, min stays 1.0.16).

## Closing gate — closed
- gate sonnet high f1a6eef..e2e5c89 → APPROVE, 0 C/H/M; LOWs: unused `attempted` column (intended), check()
  after close swallowed (pre-existing). 82 passed (docs/runs/shots/check-every-open-gate.log)
- disputed: none

Next action: release 1.0.17 (APK optional, min stays 1.0.16) + web.

## Release + close — done
- APK 1.0.17 (code 2019) published, min_supported stays 1.0.16; website + Telegram confirmed
- web deployed, served main.dart.js 96a55203dd0d1d3a (docs/runs/shots/release-1.0.17-*.log)
- pushed main 17adf3f (release script)
- follow-up (not this change): Android emulator Impeller raster SIGSEGV on resume, pre-existing at f1a6eef
