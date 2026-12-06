# Writer (Sol medium, thread 01a24099) exploration — quick-look plan
- Q1 kinds closed everywhere: Dart validWird (app/lib/wird_data.dart:45), SQLite CHECK on actions+projections (app/lib/reveal_store.dart:83-101), PB select (server/pb_migrations/1796050000_wird_collections.js:44), hook (server/pb_hooks/wird.pb.js:13-31).
- Q2 1.0.1 (5d3046c) = 1.0.2 (464c4a6) parsing: unknown kind → null, cursor still advances (app/lib/sync.dart:257, 515). No crash, no misread; skipped records never re-pulled.
- Q3 window reusable as calculation; review() hardcodes 'review' + promoted hifz pages (app/lib/wird_planner.dart:179).
- Q4 stats filter 'review' explicitly; trap: wird_screen.dart:328 binary review/hifz week count.
- Q5 SQLite v6 rebuild of 4 CHECK tables (keep uuids, order, FK, upload bookkeeping); PB migration extending both selects + hook validation.
- Q6 tombstone whitelist in both validators; new one-time replay must reset cursor_plan AND cursor_dayLog (existing flag consumed).
- Note: initial config check fails open (app_updates.dart:89), so min version alone wouldn't prevent skipping.
