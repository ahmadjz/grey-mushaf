# surah-list-bar analysis

Ask (owner, verbatim): "also no need for back button in surahs list page, instead this button that takes us to last visited page, and also search button also in surahs list and also our menu"
Reference screenshots (another app): list bar with ⋮, search, open-book «الصفحة الأخيرة», title right.
Scope: surah list top bar only. Excludes clear-marks (its own analysis: 2026-12-12-clear-marks-analysis.md), which lands first.

Repo /home/ahmadjz/Documents/Quran · main · base 3ed9a269b5418c290c04221a752ca451e245e5d2
Dirty, not ours: .claude/skills/quran-quick/SKILL.md, references/modes.md, references/analyse.md, pic/, docs/runs/2026-12-12-clear-marks-*.
Analysts: Astra medium `01a26972-87ce-7343-8cef-680706eeb6bf`; Claude (Opus medium, this session) verified.

## Verified findings
- The list is pushed over the reader (`app/lib/main.dart:613-631`); it pops with a NavTarget for surah/juz/bookmark (`navigation_screen.dart:69,87,118`); back pops null and the reader stays as it was. The AppBar's back arrow is implicit (`navigation_screen.dart:132`).
- The reader is always the start screen (R63), so "last visited page" = the reader underneath: book icon = `Navigator.pop(context)` with no target.
- Saved last page `reader_last_page` (`reveal_store.dart:265`) can lag the visible page during a pending save; not used for the button.
- Reader ⋮ is built inline (`main.dart:2135`); search/wird/jump handlers live in the reader (`main.dart:633,661,720`) and act on the reader directly; from the list they must close the list then navigate. SearchScreen returns a NavTarget.
- The list's Theme is captured when the route is built (`main.dart:618`), so a night-mode change from the list needs a rebuild.
- Tests near this: navigation_test.dart:149,440,479; bars_autohide_test.dart:474; flagged_pages_test.dart:481. No test pins the list bar layout.

## Disputed
- Astra rated the route sensitive; rejected: navigation only, nothing from the sensitive list (no auth, synced-data deletion, migrations, reveal persistence).

## Rulings
R205–R207 (commit 54dd827). Claude's defaults: Settings from the list redraws it; book button returns to the live reader, not the saved last page.

## Plan sketch
1. NavigationScreen gets the actions it can request (search, wird, quick jump, flagged pages, Settings) as a result type or callbacks owned by the reader; list pops with an action and the reader runs it, so a destination never changes underneath the open list. Search cancel stays on the list.
2. AppBar: `automaticallyImplyLeading: false`; actions = book (tooltip «الصفحة الأخيرة»), search icon, ⋮ (flagged pages, wird, quick jump, Settings). Share the menu entries with the reader's shortened ⋮ from clear-marks rather than copying.
3. Rebuild the list theme after Settings.
Route routine (navigation only). Size: medium; navigation_screen.dart, main.dart, tests.

## Acceptance proofs
- No back arrow; book/search/⋮ on both tabs, RTL, narrow portrait and landscape fit.
- Book and system back return to the same page/spread/flagged mode/wird shading.
- Search result opens its page with the list closed; search cancel returns to the list. Wird, quick jump, flagged pages from the list work like from the reader (R149 mode exit).
- Night mode toggled from the list redraws it. Bars get their 10 s on return (bars_autohide).
- Web: same, plus browser back.

## Delivery
Mode codex-only (owner). Next: after clear-marks pushes, new session (or here if room):
`/quran-quick --codex-only --from-analysis docs/runs/2026-12-12-surah-list-bar-analysis.md surah list top bar`
