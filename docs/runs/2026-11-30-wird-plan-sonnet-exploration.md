# Sonnet high exploration, base 13d0a02

Eight tool calls over the cap; nothing was changed. Every claim below comes from reading the code or running a read-only grep, except the points marked as uncertain.

## Q1. Local storage and schema versioning
- **Finding:** There is one sqflite database, `reveals.db`. It is opened in `SqliteRevealStore.open`. The version is a literal `4`, and `onDowngrade` throws a `StateError` for a newer database. `onCreate` builds the base tables and then calls `_createMarkTables`, `_createBookmarkTables` and `_createSyncTables`. `onUpgrade` is a chain of `if (oldVersion < N)` blocks, one per bump. Settings and cursors sit in `local_metadata` (key/value), not in new tables. In-memory projections (`_bookmarks`, `_states`, `_marks`) are built at open and updated after each commit.
- **Evidence:**
  - `app/lib/reveal_store.dart:332` (`version: 4`) and `:333-338` (downgrade refusal).
  - `:376-380` has `<2` marks, `<3` bookmarks, `<4` `_createSyncTables`.
  - Bookmarks are `_createBookmarkTables` at `:64-77`: an append-only `bookmark_actions` table plus a `bookmarks` table holding the settled winner.
  - Commit `5cc8cd0` ("schema version 3") touched `reveal_store.dart`, `bookmarks.dart`, the new `integration_test/bookmarks_store_test.dart`, and a small edit to `downgrade_test.dart` and `marks_store_test.dart`.
- **How the bump was proven** (`app/integration_test/bookmarks_store_test.dart`):
  - Hand-built v1 and v2 databases are upgraded, and the saved tables are compared row for row before and after (`:219-233`).
  - A deliberately failing upgrade rolls back and keeps version 2 (`:235-262`).
  - The CHECK constraint on the page range is tested (`:332`).
  - A fresh database and the v1 and v2 upgrades must have an identical `sqlite_master` (`:358-380`).
  - `downgrade_test.dart:28` sets version 5 and expects "newer than supported version 4", so it hard-codes the current version.
  - The v4 bump added `word_action_times` and `uploaded_actions`.
- **Uncertainty:** I did not read `marks_store_test.dart` or `sync_store_test.dart` to see which other tests hard-code "4". The version assertion in `bookmarks_store_test.dart:231` is one.
- **Disconfirming check:** `grep -rn "getVersion\|version: 4\|newer than supported" app/integration_test app/test`.

## Q2. Sync end to end
- **Finding:** It is an append-only action log per kind, with the winner settled locally. Each kind has an `*_actions` table (local_seq, action_uuid, device_id, created_at, payload) and a projection table.
  - `uploaded_actions` holds the UUIDs that were pushed or pulled. `pendingUploads` returns actions whose UUID is not in it (`reveal_store.dart:742-780`).
  - Push (`sync.dart:428-450`) creates one record per action.
  - Pull (`:452-476`) lists `seq>cursor` sorted by `seq` and stores the cursor in `local_metadata` as `cursor_<kind>`.
  - `applyRemote` (`:865-905`) validates each record, skips malformed or known UUIDs, inserts the action, and re-settles the affected keys.
  - For bookmarks the winner is `ORDER BY created_at DESC, action_uuid DESC` (`:259`). A removal is a row with `saved=0`, so that is the tombstone. There is no delete anywhere.
  - Conflict rules: the latest `created_at` wins, with the UUID as tie-break. The device's own clock is forced to stay monotonic (`_after`, `:250`). The server clamps a future `created_at` to now, and the client adopts the server time in `markUploaded` (`:801-857`) and re-settles.
  - `SyncEngine._once` pushes every `SyncKind`, then pulls every `SyncKind`. It runs on a poll timer, after local changes, and when the device comes online. 12-hour token refresh, one account per device, and a generation counter against stale runs.
- **Web:** The web build uses the same code. `main.dart:38` sets `databaseFactory = databaseFactoryFfiWeb` and the database path is `'reveals.db'`. `web_shell.dart` handles sign-in and the session cookie. `scripts/deploy_web.sh` builds and rsyncs.
- **Server:**
  - `server/pb_migrations/1763650000_sync_collections.js` has an `actionCollection()` factory. It sets list/view rules to own-user only, a create rule requiring `@request.body.user = @request.auth.id`, `updateRule` and `deleteRule` null, a unique (user, uuid) index, a unique (user, seq) index, and a 300-per-10-seconds rate limit per collection.
  - `server/pb_hooks/sync.pb.js` has one `onRecordCreate` hook that clamps `created_at` and assigns `seq = MAX+1`, listing the three collections by name.
  - `bookmark_actions` was created in the first migration, so there is no precedent for adding a collection later.
- **A new synced entity would need** (this is inference from the pattern; the files are unchanged):
  - **Client:** a new `SyncKind` value, which is also the collection name, in `sync_local.dart:1-6`. Plus:
    - tables and projection in a version 5 step, with `_createSyncTables` unchanged;
    - `parseRemote` (`sync.dart:235`), `pendingUploads`, `pendingCount` (the hard-coded table list at `reveal_store.dart:791`), `markUploaded`, `_insertRemote`, and the `applyRemote` settle step;
    - `SyncChange`, which is bookmark-specific (`words`, `bookmarks`) and would need a third field;
    - the `FakeLocal` and `FakeServer` test fakes.
  - **Server:** a new migration with its own timestamp, the collection name added to the rate-limit list and to the hook's name list, the field rules, and tests in `tests/test_pocketbase_rules.py`.
  - **Editable plan settings** fit the bookmark shape: an action log where the latest `created_at` wins per key, for example one row per plan with a JSON or fields payload. **Daily logs** fit append-only, but one entry per (date, plan) with last-write-wins also needs a settle step.
- **Deploy a new PocketBase collection:**
  - The compose container `pocketbase-mushaf` at `/opt/vps-infra/pocketbase-mushaf` (rulings R80). Files live under `/srv/mushaf.ahmadjz.tech/{pb_hooks,pb_migrations}`.
  - PocketBase applies pending migrations at startup, so the migration and hook files must be copied to the VPS and the container restarted.
  - The `rsync` of `pb_hooks` in `deploy_web.sh` covers only `web.pb.js`, not `sync.pb.js`. Migrations are not synced by any script I saw.
  - The previous deploy is logged in `docs/runs/2026-11-20-web-run-log.md` (deploy section) and `2026-11-20-export-run-log.md:23-25`.
- **Uncertainty:** I did not read `docs/runs/2026-11-20-accounts-sync-plan.md`, so I do not know whether the migration copy step is documented.
- **Disconfirming check:** `grep -rn "pb_migrations" docs scripts`.

## Q3. Splitting a page by ayah, and shading
- **Finding:**
  - **Page data:** `app/assets/mushaf/N.json` is `{page, font, lines[]}`. Each line has `number`, `type` and `words[]`. The types over all 604 pages are `ayah` (8820), `surah_name` (114) and `basmallah` (112). Each word has `location` as `"surah:ayah:word"`, `text`, `ink` and `metrics`.
  - **End markers:** The ayah-end marker looks like its own word. On page 1, ayah `1:1` has 5 words, so the fifth is probably the marker.
  - **Page index:** `QuranIndex` (`quran_index.dart:9-51`) loads `assets/index/index.json`: per surah, the page and `ayahPages[]`, and per page the first `[surah, ayah]`. It offers `pageOf(surah, ayah)`, `ayahCount` and `place`. It has no per-ayah line or word counts and no "last ayah on page".
  - **Ayah text:** `assets/index/search.json` holds rows `[surah, ayah, page, text]`. That gives the ayah order and text but not the line layout.
  - **The split has to be built from the page JSON.** An ayah that crosses a page boundary has words on two pages.
  - **Search entry point:** `_openSearch` (`main.dart:351`) pushes `SearchScreen`, which pops a `NavTarget = ({int page, int? surah, int? ayah})` (`navigation_screen.dart:9`). `_goTo(target)` (`main.dart:303-329`) sets `_highlight`, a `ValueNotifier<({page, surah, ayah})?>` (`:239`), and jumps to the page.
  - **Painting:** `AyahShadePainter` (`main.dart:2392-2459`) matches words whose `location` starts with `"$surah:$ayah:"` and draws a rounded rectangle per line, in four colours for light/dark and B/W. It is wired in at `:2162`.
- **For a portion:** The highlight is single-ayah only, so a half or quarter page, or a portion over several ayahs, needs a range type for `_highlight` and for `NavTarget`.
- **Uncertainty:** I did not check whether the last word of an ayah is always the marker, or the first-ayah-of-surah cases (basmallah lines, ayah 0, surah-name lines).
- **Disconfirming check:** Compare word counts for a few ayahs against their text in `search.json`. Also count words per page against `metrics.json`.

## Q4. Where it hangs, and UI conventions
- **Finding:**
  - The top bar is in `main.dart`. The ⋮ `PopupMenuButton` is at `:1610-1656`, with items Search, Dark mode (a Switch), Quick jump, Show toolbar (only when hidden) and Settings. `onSelected` is an if-chain on string values (`:1613-1626`). Adding a "Plan" or "Stats" item means a new case.
  - Menu labels are English ("Search", "Settings"), and the Settings page is English LTR inside a `Scaffold` built in `_openSettings` (`:613-`).
  - The Arabic-first screens force RTL: `SearchScreen`, `quick_jump.dart:69-70`, and the navigation screen (a `TabBar` with Arabic labels at `navigation_screen.dart:134-137`). `AccountScreen` and `settings_about.dart` mix directions.
  - All pushed screens are wrapped in `Theme(data: _theme)` and take `blackWhite` as a parameter. Shading and colours switch on four dark/B&W combinations. B&W uses bold/underline rather than colour (`search_screen.dart:88-97`).
  - Stores are passed as widget fields (`widget.navigation`, `widget.settings`, `widget.index`). `NavigationStore` and `ReaderSettings` are interfaces, and `SqliteRevealStore` implements them all.
  - `main.dart` is 2459 lines and `_openSettings` is inline.
- **Uncertainty:** I did not read how `_theme` and `_background` are derived at `:179-200`.
- **Disconfirming check:** Find the keys the existing tests use (for example `dark_mode_test.dart`, `top_bar_test.dart`) to see what the new screen must follow.

## Q5. Test infrastructure
- **Unit and widget tests** (`app/test`):
  - `memory_reveal_store.dart` is an in-memory store.
  - `sync_fakes.dart` has `FakeLocal` and `FakeServer`, and `sync_test.dart` uses them.
  - `navigation_fixture.dart` builds a fixture index with `fixtureIndexJson`.
  - Also `black_white_test`, `dark_mode_test`, `top_bar_test`, `quran_index_test` and `settings_page_test`.
- **Integration tests on a device** (`app/integration_test`):
  - `bookmarks_store_test`, `downgrade_test`, `marks_store_test`, `sync_store_test`, `sync_two_devices_test`, `restart_proof_test`, `navigation_live_test`, `black_white_test`, `settings_restart_test`, `persistence_test`.
  - `test_driver/proof_driver.dart` is the driver. It takes the `PROOF_OUT` env var and writes the test's response data as JSON.
- **Scripts:** `scripts/reader_restart_proof.sh` runs `flutter drive` in write then read phases with `--dart-define=RESTART_PHASE=...`, force-stops the app between phases, and checks the process IDs differ. It must use an isolated test database.
- **Server and tooling tests:** `tests/test_pocketbase_rules.py` (run with `PB_BIN` pointing at a PocketBase binary; the web run log reports 21 then 26 passed), `test_bundle_index.py`, `test_bundle_mushaf.py`.
- **Uncertainty:** I did not run any suite, so I cannot say the current ones pass.

## Affected boundaries
- `reveal_store.dart` (v5 tables and settle logic), `sync_local.dart` and `sync.dart`, `FakeLocal` and `FakeServer`.
- A new PocketBase migration and the hook's collection list.
- `QuranIndex` and the page JSON, for the half/quarter split.
- `_highlight`, `NavTarget`, `AyahShadePainter`, the ⋮ menu, and new screens in RTL, dark and B&W.
- `downgrade_test` and `bookmarks_store_test`, which hard-code version numbers.
- Web: sqflite-ffi-web and the `deploy_web.sh` pb_hooks rsync.

## Unresolved decisions (not settled by R96–R105)
1. What "day" means: the calendar day or a cutoff hour, and which timezone. Streaks and "next day starts where you stopped" depend on it, and a device clock change would move it.
2. Which weekdays count under "any N days": whether a missed day lowers weekly completion, and how a streak is counted when days are flexible.
3. Whether a day can be logged twice or edited later. If yes, which entry wins across devices. With append-only logs this needs an explicit rule.
4. What "completion" means for a day and for a week: reading at least the target, or any amount, and whether over-reading counts extra.
5. What a ختمة is: one full pass over the memorized ranges, and what happens when the owner edits the ranges mid-cycle.
6. What happens when the owner edits ranges or pages/day mid-plan: whether the position resets, and whether pages already in the recent window stay.
7. Whether the memorization plan advances automatically each day or on a "done" tap, and whether a missed day repeats. R98 settles this only for مراجعة.
8. Half/quarter portions when an ayah is longer than the unit, or crosses a page boundary: which page opens, and what happens with a 2-ayah unit across pages.
9. Whether the portion shading can span several ayahs or lines, and how it looks in B&W.
10. Whether the planner opens from the ⋮ menu or the settings page, and its language (Arabic against the English menu).
11. How much of the owner's history in memorization progress is derived from the log or entered by the owner. If derived, the recent-window rules (R101-R102) must be replayable from logs alone.

## Proposed verification
- **Pure planner logic:** unit tests with a fake clock, covering range skipping, wrapping, short/missed days, window growth and graduation to the big review, and the half/quarter split against real page JSON.
- **Store and sync:** v5 upgrade tests copied from the bookmarks pattern (rows preserved, rollback, schema equality, `downgrade_test` updated). Two-device convergence and replay tests in the style of `sync_store_test` and `sync_two_devices_test`.
- **Server:** extend `tests/test_pocketbase_rules.py` for the new collection (isolation, append-only, seq, malformed rejection) with `PB_BIN`.
- **UI:** widget tests for each screen in RTL, dark and B&W, and the portion shading via a range-capable highlight. A device restart proof using `proof_driver` and a script like `reader_restart_proof.sh`.
- **Deploy proof:** migrate a copy of the production data directory locally before the VPS deploy.