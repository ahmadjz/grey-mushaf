# merge-overlaps plan (writer Sol high, Step 1) + Claude resolution

## Resolution (Claude, verified)
- R212 itself counts all 184 strict-subset cases and its example is pair→family, so pair and family are
  compatible (size, not kind). The handoff's "kind mismatch" skip means continuation vs pair/family only
  (0 continuations today). No owner ruling needed. Expected result ~546 entries, 0 strict subsets left.
- Forgiveness example ending at durra-baqarah-dedicated-offering (fixpoint chain) is consistent with R212.
- Notes: distinct editorial notes of a merged entry are kept (joined, deduped). Report: committed file
  under reports/ in the dataset repo (or similar), written every run incl. no-op, listing before AND after
  partial overlaps (51 → 34 expected).

## Dataset (quran-mutashabihat, base 8d9ed2c)
- Entries: data/NNN.json arrays, stored under lowest member surah; members have ayah + 1-based inclusive
  word-cell intervals `ranges`; `diff` same coordinates inside ranges, with diff_source_ids + evidence.
- Shared API in tools/dataset.py: relationship analysis + merge (smallest ayah sets first, into every
  compatible strict superset, repeat to fixpoint). Per shared ayah: ranges union (no gap filling), diff
  union, source ids union with deterministic alias for same id/different locator, evidence deduped and
  source-labelled in the existing string field. Bigger entry keeps id/file/extra members.
- Validation split: structural (merge command accepts contained entries) vs relationship (validate,
  load_entries, build refuse identical ayah sets and compatible strict subsets). No general bypass.
- Old milak merge.py handles equal ayah sets only; informs the import skill, not the shared merger.

## Skill
- /home/ahmadjz/Documents/Quran/.claude/skills/import-shamela-book/: SKILL.md, scripts/run_import.py
  (book id/URL, run manifest, resumable Codex extract (Astra) / check (Sol)), templates/extract.tmpl,
  check.tmpl, scripts/merge_batches.py (calls dataset shared merge; full corroborating members, not
  locator-only), scripts/snapshot.sh, references/release.md. Raw book text/batches stay in ignored
  assets-src/books/<slug>/import/<run>/.

## Proof
- Red-first tests: containment, compatibility, chains, multiple targets, interval unions, source
  collisions, evidence/notes kept, input immutability, determinism, idempotent rerun, report, validator.
- Three owner examples asserted (slaughter, forgiveness→dedicated-offering, fathers [[1,14]] at 2:170 and 31:21).
- Every removed entry's cells/highlights/citations/evidence/notes present in every final target.
- pytest both repos (jsonschema missing from system python: use the repo's venv/requirements),
  build --version 8 (dist/ + export/), JSON/CSV parity, determinism; README/CITATION counts.
- Publish, check_live --old-version 7, tag v8, GitHub release: pending gate.

Risks: 64 source-id collision comparisons; 6 children with multiple final targets; fixtures with
identical ayah sets need changing (candidate-filter assertions must stay).
