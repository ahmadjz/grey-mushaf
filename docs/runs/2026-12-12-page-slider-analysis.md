# Bottom page slider: analysis

## Ask

"can we make this kind of slider at the bottom ? ... should we enable and disable it in settings or not ?"
(Screenshots of another mushaf app: thin bottom track with a draggable thumb; a pill bubble shows
«صفحة ٣٨٢ - سورة النمل» while dragging.)

Scope: Flutter reader in `app/` (Android + web). One feature. Excluded: any bottom toolbar, Settings
switch, server/data changes.

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, base `e10e163beadaa96d33064db545bea7fcabac1c6d`;
  rulings commit `c33a159` on top.
- Dirty files not ours (leave alone): `.claude/settings.json`, `.claude/skills/quran-quick/SKILL.md`,
  `.claude/skills/quran-quick/references/modes.md`, untracked `.claude/skills/quran-quick/references/analyse.md`,
  `docs/runs/2026-12-12-shamela-import-skill-analysis.md`, `docs/runs/2026-12-12-shamela-import-skill-run-log.md`, `pic/`.

## Analysts

- Astra · gpt-6.3-astra medium · `01a26b5d-b7c0-7ec0-b05c-b84ebac0d301`
- Sol · gpt-6.2-sol medium · `01a26b5f-da34-7030-934e-845e297f832f`
- Claude session: Opus medium, verification only. Neither thread may pre-check or review delivery.

## Verified findings

- No bottom bar today; reader overlays are a `Stack` at `app/lib/main.dart:2086-2096,2256-2295`
  (arrows, top bar, strip barrier, floating toolbar).
- Bar visibility + 10 s auto-hide: `main.dart:246-293` (expiry deferred while pointer down; bar
  pointer-down restarts). Long drag could end just as bars hide → restart timer on release/cancel.
- Navigation: quick jump → `_goTo(pageTarget(n))` `main.dart:592-612,753-762`; `LoadedPageController`
  `loaded_page_controller.dart:5-39` keeps current page until ready, supersedes stale requests.
  Live jumping would load page windows (`mushaf_bundle.dart:70-115`) and save last page
  (`main.dart:1950-1960`) during drag → commit on release only.
- Direction: PageView is LTR-wrapped with `reverse: true` (`main.dart:2154-2160`); left arrow = next
  (`main.dart:878-879`). Slider: page 1 right, 604 left.
- Label data: `QuranIndex.place(page)` (`quran_index.dart:17-22,50-53`) + `surahNames`
  (`mushaf_index.dart`), already loaded at `main.dart:58-70`; first-ayah convention R61.
  `pagePlace()` depends on loaded lines, so not usable for arbitrary pages.
- Digits: R156 → Latin digits in app UI (checked at `docs/rulings.md:645-651`); `ui_digits.dart` bidi helper.
- Landscape: odd right/even left (R4); spread handling `main.dart:403-425,599-612,2013-2035`.
- Flagged mode: R149 jump closes the mode.
- Insets: edge-to-edge, `MainActivity.kt:34-43,65-73`; bottom nav clearance needs device check.
- Risk (Sol): Material `Slider.onChangeEnd` also fires on cancel — don't wire it straight to navigation.
- Risk: load-error retry resolves via the failed group's first page (`main.dart:2036`); keep exact-page target.

## Disputed / resolved

- Landscape stops: Astra 604 single pages vs Sol 302 spreads → Claude default: single pages (same as portrait).
- Flagged mode: Astra exit on release vs Sol hide → exit, per R149.
- Track taps: Astra drag from track vs Sol thumb only → drag starting anywhere on the track previews;
  a tap without a drag does nothing.

## Uncertainties

Gesture/3-button nav clearance, collision with moved arrows/ball and the retry message, web keyboard
focus vs reader Left/Right keys, Boox repaint, cold-jump latency on web.

## Rulings

R221 (no Settings switch, shows/hides with bars, bubble, jump on release), R222 (full width above
arrows, lower when arrows off). Claude defaults recorded under R222.

## Plan sketch

New scrubber widget overlaid in the reader `Stack`, bound to the top-bar visibility; local preview
state; commit through `_goTo(pageTarget(n))`; pointer use counts as bar use, fresh 10 s on end; bubble
from `QuranIndex.place` + `surahNames` with Latin digits; Semantics label + one-page adjust actions;
B/W/dark colours from existing chrome palette; safe bottom inset; positioned above arrow row (arrow size
R135) or near bottom when arrows off.

## Route · size

Routine (UI + existing navigation only). Small-medium: `main.dart` + one widget + widget tests.

## Acceptance proofs

1. Bars show/hide (tap, toolbar button, auto-hide) toggle the slider together; page geometry unchanged.
2. Drag >10 s keeps bars; release gives fresh 10 s; swipes/reveals don't restart.
3. Bubble shows «صفحة 213 - سورة يونس», «صفحة 382 - سورة النمل», «صفحة 604 - سورة الإخلاص» labels
   from the index (page 604 first ayah per index) without loading destination.
4. Drag changes nothing until release; one jump; cancel = no jump, no last-page save.
5. Endpoints 1 (right) / 604 (left); landscape spread; flagged mode exits; tap without drag no-op.
6. No page swipe/reveal/mark triggered by slider drag; light/dark/B/W; device screenshot.

## Delivery

Mode: codex-only (owner's choice). Next: here, `/quran-quick --codex-only --from-analysis docs/runs/2026-12-12-page-slider-analysis.md bottom page slider` (owner confirmed "go ahead").
