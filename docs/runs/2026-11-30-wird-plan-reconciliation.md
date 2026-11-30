# Reconciliation (Opus medium), base 13d0a02

Agreement (both reports, checked at cited lines):
- Local: schema v4 at `app/lib/reveal_store.dart:332`, upgrade chain `:376-380`; v5 adds plan tables the same way.
  `app/integration_test/downgrade_test.dart:28` hard-codes version 4 and must move to 5.
- Sync: per-kind action log + projection, latest `created_at, action_uuid` wins (`reveal_store.dart:259`),
  `SyncKind` (`app/lib/sync_local.dart:1`), `pendingCount` table list (`reveal_store.dart:791`), `SyncChange`
  only words/bookmarks. Server: `actionCollection()` factory in `server/pb_migrations/1763650000_sync_collections.js`,
  hook name list in `server/pb_hooks/sync.pb.js`.
- Deploy: no script copies `pb_migrations` or `sync.pb.js` (`grep pb_migrations scripts/*.sh` empty). Per the sync
  run, copying files into `/srv/mushaf.ahmadjz.tech/pb_{migrations,hooks}` triggers the PB restart path unit.
- Split: page JSON words carry `surah:ayah:word`; `QuranIndex` has first page per ayah only. Shading is single
  page + single ayah (`main.dart:239,303-329,2392`), so a range highlight is needed.
- Entry: ⋮ menu if-chain `main.dart:1610-1656`; new routes wrap `Theme(data: _theme)` and take `blackWhite`.

Disagreements: none of substance. Sol mentions `NavTarget` reuse; Sonnet says NavTarget/`_highlight` need a range
type. Both hold: one range-capable target replaces the single-ayah highlight.

Highest-impact shared assumption: plan settings and daily logs fit the bookmark action pattern (latest edit wins per
key). Checked: bookmarks settle per page key with tombstones via `saved=0`; a plan keyed by plan kind and a log keyed
by (plan, date) settle the same way. Holds, given the owner ruling that a day's log is replaced, not added.

Open decisions go to the owner (Rulings R106+) or become Claude defaults; see run log.
