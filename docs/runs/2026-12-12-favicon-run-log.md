# favicon run log

mode codex-only · route routine (static web icon assets) · writer gpt-6.1-sol high · reviewers gpt-6-astra medium · gate Opus medium (session) bb859d2..17a5db1

- base `bb859d2`; dirty at start (other sessions, untouched): clear-marks app files, quran-quick skill files, docs/runs/*, pic/.
- Problem: owner's browser tab shows the Flutter logo. Cause: `app/web/favicon.png` is the mushaf icon since `26fe122`; the browser holds the old Flutter favicon in its favicon store, keyed by URL.
- Rulings: none.
- Sessions: writer-sol-high `01a269e8-ead8-76e2-8bdc-86410767cce8` (01a269d2 locked by another session); reviewer-astra `01a269ee-4091-7b32-81c4-61b1899397ae`.
- Deviation: pre-check and second Sol reviewer skipped; two-line static change, one Astra review plus the gate.

## Evidence
- `17a5db1` app/web/index.html:27,30 versioned hrefs (`Icon-192.png?v=b9ab17703c75`, `favicon.png?v=a9c674052cf2`); hashes re-checked by gate.
- `heavy flutter build web --release` exit 0; hrefs present in build/web (docs/runs/shots/favicon-web-build.log).
- web.pb.js routes on path only, so the query string serves the same file.
- Review r1: Astra no findings. Note: generate_brand_icons.py does not rewrite index.html; refresh the hashes by hand on any future icon change.
- Live browser: not observed; needs a web release.

## Next action
Web release (`scripts/release_vps.sh web`) once the clear-marks session commits its app files; the script refuses while app/ is dirty.
