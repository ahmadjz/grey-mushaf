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

## Review fix round

Starting HEAD: `a5965ac`; clean working tree. Settings now paints the reader's
white/black backdrop (`app/lib/main.dart:625`), matching FlatInk's background.
Real-route, golden-free pixel tests cover midpoint and both endpoints in light,
dark, colour and B/W. A 300px-height test actually scrolls Settings with the sync
Account section present, bringing the initially clipped slider into view.

Red-first: `shots/settings-fix-red.log`, exit 1. All four preview tests failed
for the intended backdrop mismatch: light red-channel background 245/249 rather
than 255; dark 24 rather than 0. The initial short-height fixture also failed
because the shared menu helper taps y=450; it now opens Settings at normal height
and then shrinks to 300px before checking and exercising scroll.
`shots/settings-fix-green.log`: exit 0, all six Settings tests pass.

Gates:
- `flutter analyze`: exit 0, no issues (`shots/settings-fix-analyze-final.log`).
- `heavy flutter test --concurrency=2`: exit 0, all 216 tests pass
  (`shots/settings-fix-tests.log`). This includes the existing theme failure/Retry
  test: failed save leaves the persisted/cache value unchanged, then Retry saves
  the current active theme (`main.dart:378`, `reveal_store.dart:125`).
- `git diff --check`: exit 0.

Android target: emulator-5554, Android 17/API 37 (devices command exit 0,
`shots/settings-fix-devices.log`). Native SQLite proof now saves dark mode with
legacy dark level 80, closes/reopens the real SqliteRevealStore and asserts both
values round-trip before continuing the existing process-restart proof.
No sqflite FFI unit setup exists; FFI unit proof skipped in favour of this native
SQLite integration check, which ran successfully.

`shots/settings-fix-live.log` and `shots/settings-fix-read.log`: exit 0 each.
JSON summaries: `shots/settings-fix-live.json` (write PID 9496) and
`shots/settings-fix-read.json` (read PID 9729). Assertions include the new SQLite
round-trip, restored startup theme, route/Back, independent persisted levels,
restart restoration and both invisible endpoints.

Exactly two screenshots, both inspected as 720px-wide previews:
- `shots/settings-fix-page-raw.png` / `settings-fix-page-preview.png`: slider 128.
- `shots/settings-fix-zero-raw.png` / `settings-fix-zero-preview.png`: slider 0.

`shots/settings-fix-pixels.txt` records ImageMagick statistics on the original
pixels (0–255 RGB). Flutter reports the dim-word rect as
LTRB(98.3,228.0,168.0,264.0), DPR 3. Word crop: `208x108+295+684`;
blank page crop: `20x20+250+684`. Commands use
`magick <raw> -crop <crop> +repage -format` with
`%[fx:minima*255]`, `%[fx:mean*255]`, `%[fx:maxima*255]`.
Slider 128: word min 127, mean 245.11, max 255; page min/mean 255.
Slider 0: word min/mean/max 255; page min/mean 255. The midpoint visibly
renders grey and the zero word box is entirely the page colour.

No accounts, tokens or remote records created. Proof device identifier:
`6581e0c5-0d4b-4bc8-afab-c7e3a6220c66`. Local proof database:
`settings-restart-proof.db`; metadata record keys device_id, identity_version,
reader_grey_level, reader_dark_level, reader_dark_mode, reader_black_white,
reader_arrows_shown. Read-phase finally closed and deleted the database;
force-stopped the app and verified its databases directory is empty.
The widget sync fixture uses only an in-memory FakeLocal and makes no requests.

Not run: physical tablet/Boox proof, dark/B&W emulator screenshots (covered by
widget pixels), standalone reader_settings_test.dart native suite, independent
reviewer. No push.
