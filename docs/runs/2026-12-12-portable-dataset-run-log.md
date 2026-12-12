# Portable dataset run log

- Mode: codex-only. From analysis: docs/runs/2026-12-12-portable-dataset-analysis.md
- Repo: quran-mutashabihat (main), base `5c0faa0` (clean; no drift since the analysis base).
  grey-mushaf only for rulings/run log; its dirty files belong to another session (clear-marks) and are left alone.
- Route: sensitive (commits third-party licensed Tanzil text; app artifact must stay byte-identical; publishes release 7).
- Writer: Sol high (NEW writer-sol-high thread: the registered one is busy in the parallel clear-marks session).
- Pre-check: Astra medium (fresh). Reviewers: Astra medium + fresh Sol medium, cross-verified. Gate: Opus medium (session).
- Rulings: R199–R200, R202–R204.

## Step 1 block

- Problem: dataset needs a QUL-free portable export (Tanzil Uthmani text + plain column, word ids, JSON + CSV) built from the same data, plus docs clear for anyone.
- Rulings needed: none open.
- Surfaces: quran-mutashabihat tools/dataset.py, new tools/tanzil.py, third_party/tanzil/, export/, tests/, README.md, MAINTAINING.md, CITATION.cff, .gitignore, tools/publish.py (unchanged contract).
- Proof: exhaustive 6,236-ayah alignment test; app dist/mutashabihat.json byte-identical for release-6 inputs; clean-clone build without QUL DB; CSV parses with Arabic intact; release 7 live; GitHub release v7 with export assets.
- Sessions: (filled below)

## Steps

- Step 0 done. Next: writer plan.
- Sessions: writer Sol high 01a26976-83b4-7d40-85ef-edfccb5836dc · pre-check/reviewer Astra medium 01a26979-f5d1-72a1-891f-4eaa768b1183 · reviewer Sol medium 01a26992-fb76-72e2-919e-8c29e9b31c9e · gate Opus medium (session).
- Step 1/3 done: writer plan; Astra pre-check: HIGH CSV notice bloat (>512 KB on GitHub), MEDIUM spreadsheet proof + 12:11 time conversion, LOW schema.json missing from release. Claude defaults: R204 human-readable columns, surah/ayah int columns, short per-row attribution, per-surah CSVs export/csv/NNN.csv.
- Step 4 done: 5c0faa0..e91f47c (8d10d04, fb3e48b, e91f47c). 44 passed; clean offline build without QUL 44 passed; 6,236-ayah alignment + optional QUL all-cell check match; 701/2,152/1,549; LibreOffice import every cell preserved; largest per-surah CSV 274,856 B; app bytes identical old vs new builder for v6 and v7.
- Step 5 r1: Astra HIGH (CSV lacks full Tanzil notice) — Sol cross-verify KEEP; Sol no findings. Fixed cc2f050 (notices in first data row of every CSV), 45 passed. r2 both: fixed, no new findings.
- Disputed: none.
- Gate Opus medium 5c0faa0..8d9ed2c: MEDIUM comments/docstrings (style rule), MEDIUM README opened without intro (R200), LOW release jargon in README — fixed 8d9ed2c; fixed lines re-read; 45 passed; exports byte-identical. Gate closed.
- Post-gate: release 7 app file published to VPS (sha 362780f1…, check_live ok, v6 retained, other sites 200). Pushed quran-mutashabihat main 8d9ed2c, tag v7, GitHub release v7 with mutashabihat.json, mutashabihat.csv, schema.json, LICENSE-TANZIL.txt (sizes match local; CSV needed a curl upload after two gh 408 timeouts).
- Not observed: Excel / Google Sheets import (LibreOffice only); app picking up release 7 on a device.
- Done. Next action: none.
