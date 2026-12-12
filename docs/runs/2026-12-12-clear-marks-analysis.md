# clear-marks analysis

base 3ed9a26 · mode codex-only · route sensitive (bulk removal of synced reveals) · rulings R193–R198, R201
Analysts: Sol high `01a266c8-9a1a-78c2-85c3-51c92537dc1e`, Astra medium `01a2696e-b65a-7d60-8437-3ea5931f5d62` (blind, independent). They agree on every point below.

## Plan
1. Store: `RevealStore.clearMarks(keys | null=all)` in SqliteRevealStore + memory store. One transaction appends
   `WordAction(false)` + its `word_action_times` row per revealed word, `MarkAction(kind,null)` per line/shape,
   settles `word_state`/`word_marks` (reveal_store.dart:667,718,740,792), one notification after commit.
   No history deletes, no reveal_events, counts/bookmarks/wird untouched.
2. Page scope from planner.json → QuranWords (main.dart:652, wird_planner.dart:72), not `_wordPages` (only loaded pages).
   Scope captured when the confirmation opens and kept through rotation.
3. Reader: make `_savePending` joinable (main.dart:1217); the clear waits for earlier queued edits and stops if one fails.
   Block edits during the clear; the open mark box's checkboxes are disabled; then invalidate page ink + `_wordRevision`.
   Flagged-pages list stays fixed until reopened (R150).
4. Edge words (R136): clear the stored reveal; the display setting keeps it black (Claude's default, R201).
5. Sync unchanged: one POST per action (sync.dart:527), 429 = 6 tries then retry next pass; committed actions survive kill;
   UUID dedupe on resend. Remote devices clear gradually.
6. UI: ⋮ = flagged pages → clear page/spread → wird → quick jump → show toolbar (if hidden) → Settings. Search icon beside bookmark.
   Settings: night mode → arrows/size → B/W → edge words → account/sync → visibility → whole-Quran clear → About → tutorials →
   browser/download link → version. Settings must rebuild on dark-mode toggle (own StatefulBuilder, main.dart:1027).
   Version from build info (readAppVersion is Android-only, app_updates.dart:100).
7. Tests to migrate (search/dark mode/links/tutorials move): top_bar, cross_links, tutorials, navigation, flagged_pages, bars_autohide,
   dark_mode, theme_persistence, settings_failure, ui_font, visibility, marks, black_white; integration arabic_ui, navigation_live,
   settings_restart, marks_live, parity. Edge test arrow_size_edges_test.dart:205 covers per-word Clear all (unchanged).
8. New tests: scope page/spread/all incl. unloaded pages; every mark combination; rollback mid-way; counts/history/bookmarks/wird unchanged;
   cancel = no write; double press; failed preceding save + Retry; open-box; rotation; flagged mode; Settings order + version (native/web);
   sync: thousands of removals, 429 exhaustion/recovery, kill after POST before ack, two-device convergence, older/newer offline edits.
9. Commits: (1) store API + tests, (2) reader clear + tests, (3) menu/Settings moves + version + migrated tests.

## Risks (ranked)
High: queue race (Retry restoring a cleared reveal); partial clear if done as separate commits; history/count damage if rows are deleted.
Medium: upload backlog delays other sync for minutes; rotation changing scope; stale page ink.
