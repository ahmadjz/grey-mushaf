# Page slider recordings, 2026-12-15

- Baseline 49b83d2 on ahmadjz/grey-mushaf. Existing changes under .claude, AGENTS.md, CLAUDE.md and pic/ were left alone.
- Routine UI and asset-loading fix. Codex investigated both local videos. Independent Sol medium review in /root/review.
- R44 and R221–222 apply. No new ruling. Drag previews remain local until release.
- In sliderbug2 the released thumb returned to its previous position while the reader took roughly 2.4–4.6 seconds to reach the new page. Sliderbug1 also shows reversions. Its last requested page was not visible before the clip ended.
- app/lib/page_slider.dart now displays the pending destination until completion. app/lib/main.dart keeps the slider state when the bars hide. The heading and saved page continue to follow the open page.
- app/lib/mushaf_bundle.dart and the controller preparation in app/lib/main.dart load the target and both adjacent screens before committing. The existing post-scroll prefetch then fills the larger window.
- Review identified two regressions in intermediate fixes. The destination alone blocked immediate swipes, and hiding the bars discarded the pending thumb. Regression tests in app/test/page_slider_test.dart failed before each fix and passed afterward.
- Targeted suite passed 30 tests. Flutter analyze passed. Android debug build passed. On Medium_Phone API 37 the final build jumped to 378 and then 37. The header and slider both reported 37. Logs and screenshot are under docs/runs/shots/sliderbug-gate-device.*. The original handset and its asset-loading times were not measured.
- Final full suite passed all 617 tests. Evidence in docs/runs/shots/sliderbug-gate.log. Verified app diff SHA-256 30303ffb3e1c0413493c8f78e2475b6e8b32f436cf2846116e6fd8e8dac7d32e at HEAD 49b83d2. Investigation, implementation, review and checks complete. Changes are local.
