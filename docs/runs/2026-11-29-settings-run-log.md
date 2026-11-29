# Settings page, visibility and remembered theme (R89–R91)

Base: `9c4b155` (implementation starts after the owner's rulings).

Settings uses a pushed, scrollable page with Back. Visibility is 0–255, from
background to foreground. SQLite keeps RGB levels; light-mode slider values
convert with `255 - greyLevel`, preserving every existing saved grey exactly.
Dark mode uses its own saved RGB level. Equal paint colours are deduplicated.
Theme is stored in local_metadata as reader_dark_mode; saves share the slider
write queue and offer Retry on failure.

Red-first evidence in docs/runs/shots/:
- settings-route-red.log: exit 1, found the old BottomSheet; route green: exit 0.
- visibility-red.log: old minimum 128 rather than 0; interrupted after the intended
  failure when repeated font loading stalled. Fixtures now load once in setUpAll.
- visibility-paint-red.log: exit 1, doubled glyph-edge alpha (177 versus 114).
- visibility-green-2.log: exit 0, 11 checks, including saved appearance and both
  endpoints in light/dark and colour/B/W, and exact single-pass glyph pixels.
- theme-red.log: exit 1, white startup page despite saved dark preference.
- theme-green.log: exit 0, startup restoration plus failed save and Retry.
- dark-route-green.log: exit 0, 5 existing dark-rendering/gesture checks adapted
  to Back navigation and the expanded slider range.
- settings-analyze-final.log: exit 0, no issues.
- settings-tests-final.log: exit 0, all 211 tests passed with heavy flutter test --concurrency=2.
- settings-tests.log: exit 1, four legacy dark-mode tests used Close Settings;
  updated to Back and the new range, retaining their pixel assertions.

Android proof: Medium_Phone, emulator-5554, Android 17/API 37.
settings-live-write-kept.log and settings-live-read-kept.log: exit 0 each.
settings-write-kept.json and settings-read-kept.json report PIDs 8699 and 8837.
Assertions: pushed route, scrolling/Back controls, same Quran page after Back,
legacy RGB retained, release saves, both invisible endpoints, independent slider
levels, persisted theme/B/W/arrows after force-stop and a separate process.
The first driver pair was invalid because Flutter drive uninstalls on completion;
--keep-app-running preserves the write installation for the read phase.

Visual evidence:
- shots/settings-page-preview.png (original: settings-page-raw.png).
- shots/settings-zero-final-preview.png (original: settings-zero-final-raw.png).
The initial zero capture was stale; the one retry explicitly pumped the frame.
One Settings capture and two zero-slider captures; no further captures.
shots/settings-live-capture.log: exit 0, visual-check assertions.

Proof data and cleanup (no accounts or tokens created):
- settings-restart-proof.db uses local_metadata record identifiers device_id,
  identity_version, reader_grey_level, reader_dark_level, reader_dark_mode,
  reader_black_white and reader_arrows_shown.
- Initial write device identifier 80cf2c51-34c4-4c2c-a36b-6049a32e7b7e:
  removed by Flutter drive uninstall. The failed read created a fresh device_id
  record (UUID not retained); its database was deleted by the test finally block.
- Restart pair device identifier ac8982a5-e8ef-492c-ae2f-49bd6da9c1cc:
  read-phase finally block closed and deleted the proof database.
- Capture device identifier 060d8810-ff31-4d31-b805-430d977c21bf:
  force-stopped the app, removed that exact proof database and its journal/WAL/SHM
  files through run-as; listing the databases directory returned empty.

Not run: physical tablet/Boox proof, standalone reader_settings_test.dart native
integration suite, independent reviewer. Tablet-sized widget geometry is covered.
