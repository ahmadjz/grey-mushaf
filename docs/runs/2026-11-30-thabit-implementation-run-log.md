# Thabit Mushaf branding and Settings About (R92–R95)

Base: `aa6825b` (owner rulings). Pre-existing untracked file
`docs/runs/2026-11-30-about-branding-run-log.md` left untouched and uncommitted.

## Implementation

- Hand-authored master: `app/assets/brand/icon.svg`; open grey mushaf with one
  dark line. Local ImageMagick rasterizer: `app/tool/generate_brand_icons.py`.
  It produces the bundled Settings PNG, transparent adaptive foreground and
  monochrome source, then runs flutter_launcher_icons 0.14.4 and pads web
  maskable icons. No artwork or fonts downloaded.
- Five Android legacy densities; five adaptive foreground/monochrome densities;
  white background; adaptive XML applies 16% foreground/monochrome inset.
  Web 192/512 icons, separately padded maskable versions, and favicon.
- Settings About is last in the scrollable page (`main.dart:745`), with icon,
  Arabic/English names, and the exact developer credit. Separate RTL Arabic
  and LTR domain text runs provide the equivalent of HTML bdi isolation.
- `settings_about.dart:19` uses LaunchMode.externalApplication. Reader accepts
  an optional WebsiteLauncher for widget proof; normal operation uses launchUrl.
  False/exception results give visible feedback. Android declares an HTTPS query.
- Arabic Android label, bilingual web/MaterialApp titles, Arabic web short_name,
  updated pubspec/web descriptions. Package name and Android applicationId unchanged.

## Red-first and gates

All paths below are under `docs/runs/shots/`.

- `about-offline-deps.log`, `about-icon-deps.log`, `about-link-deps.log`: exit 0,
  dependency resolution via flutter pub get --offline. url_launcher 6.3.3 and
  flutter_launcher_icons 0.14.4 resolved from the local cache.
- `about-red.log`: exit 1, intended missing Arabic app-name widget before About
  implementation. The injectable Reader constructor seam was added before red.
- `about-green.log`: exit 0, seven Settings tests. New test checks both names,
  bundled icon, developer credit, LTR domain, and tap URI/external mode through
  the injected launcher. Existing light/dark/B&W pixels and scrolling still pass.
- `about-icon-regeneration.log`: exit 0, all icons generated locally.
- `about-analyze.log`: exit 0, no issues.
- `about-tests.log`: exit 0, all 217 tests passed using
  heavy flutter test --concurrency=2.
- git diff --check: exit 0.

## Live proof

Medium_Phone / emulator-5554 / Android 17 API 37, listed by flutter devices
(`about-devices-ready.log`, exit 0). Initially no emulator was running:
`about-live-no-device.log` records that failed pre-install attempt. A detached
emulator launch did not stay alive; launching in a persistent execution session
succeeded (`about-emulator-retry.log`). No AVD created or reset.

`about-live.log`: exit 0, native integration proof from
`app/integration_test/about_branding_test.dart`. It uses the real bundled reader,
About UI and platform URL launcher with an in-memory reveal store.
`about-live.json`: About names/link visible and real launcher returned without
failure. No accounts, tokens or database records created by this proof.

- Settings screenshot: `about-settings-raw.png`, inspected at 720px width as
  `about-settings-preview.png`. Shows icon beside both names and full developer
  credit below; one capture for this check.
- Home launcher: first capture `about-launcher-raw.png` showed the icon in the
  prediction dock, which hides labels. Dragged the icon onto the workspace with
  Android input draganddrop, then captured `about-launcher-labelled-raw.png` and
  inspected `about-launcher-labelled-preview.png` at 720px width. Two captures
  for the launcher check, no more. `about-home-labelled.xml` confirms TextView
  text/content-desc exactly `مصحف التثبيت` on the home workspace; launcher-owned
  label truncation is visible at the default grid width. Shortcut remains on the
  emulator for review. No production account/data touched.
- Icon inspected separately at actual 48px in `about-icon-48.png`; book outline,
  grey strokes and the dark revealed stroke remain distinct.
- Link tap opened an external Chrome activity. `about-browser-logcat.log:7`
  records ACTION_VIEW from tech.ahmadjz.greymushaf to Chrome for ahmadjz.tech.
  `about-browser-state.txt` records Chrome as topResumedActivity and exact Intent
  URI `https://ahmadjz.tech`. No browser screenshot needed; website content/network
  loading was not an assertion.

Not run: physical Boox/device proof, web runtime/install proof, independent review,
iOS (no target exists). No push.

Local commits: `26fe122` icon assets/tooling; `398efef` Settings About/link;
final naming commit also includes this evidence log.
