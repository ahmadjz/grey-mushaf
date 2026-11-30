# Writer exploration (Sol medium, thread 01a22b73), base 13d0a02

- Q1 storage: SQLite authoritative, schema v4 (`app/lib/reveal_store.dart:329`), upgrade branches <2/<3/<4,
  shared table helpers; v3 bookmarks + v4 word_action_times/uploaded_actions. Proofs: integration tests
  build old schemas and compare rows (`app/integration_test/bookmarks_store_test.dart:159,235,358`,
  `sync_store_test.dart:271`).
- Q2 sync: immutable UUID actions, clock floor, conflicts by `created_at DESC, action_uuid DESC`, pending =
  not in `uploaded_actions`, pull pages by per-kind seq in one transaction (`reveal_store.dart:176,231,761,803,868`;
  `sync.dart:169,300,428,452`; `server/pb_hooks/sync.pb.js:3`). New entity needs `SyncKind`, store switches,
  `SyncChange` (`sync_local.dart:1,27,34`), a new PB migration with owner rules + unique (user,uuid),(user,seq).
  `scripts/deploy_web.sh` does not deploy migrations or `sync.pb.js`.
- Q3 split: page JSON has ordered lines and words with `location=surah:ayah:word` and ink bounds
  (`scripts/bundle_mushaf.py:269,288`); `QuranIndex` gives first page of each ayah only. Search shading is one
  page + one ayah (`app/lib/main.dart:304,351,1406,2162,2392`, `AyahShadePainter`); no multi-ayah target API.
- Q4 entry: ⋮ menu (`main.dart:331,615,1610`), navigation tabs السور/العلامات, Settings route. New routes don't
  inherit the reader theme automatically.
- Q5 tests: unit (`app/test/sync_test.dart`), integration (`navigation_live_test.dart`, `sync_two_devices_test.dart`),
  `test_driver/proof_driver.dart` PROOF_OUT, `scripts/reader_restart_proof.sh`, `tests/test_pocketbase_rules.py`
  (needs PB_BIN).
- Open decisions raised: calendar/timezone, daily log add vs replace and corrections, half/quarter metric and
  ties, what counts as memorized, plan edits vs cursor, stats definitions, entry point.
