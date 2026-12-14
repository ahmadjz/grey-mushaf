# Rulings

The owner's decisions. Code follows these. A new ruling gets the next number and a date, and a
changed ruling is edited in place with a note of what it replaced.

## Purpose

A fast recap of about 50 pages where the eye catches only the words the owner fails to remember.
Revealed words are weak spots and stay black, so over time the owner remembers where they sit.

## R1–R9 (2026-10-21)

1. **Handwriting** comes in a later phase. Writing over the grey text stays in the exported PDF on
   the Boox for now.
2. **A revealed word stays black** until the owner turns it grey again. The state is saved locally
   and synced between devices.
3. **Gestures.** A long-press reveals one word. ~~Long-press then drag reveals every word the finger
   passes over~~ (dropped by R43), and the page swipe is off until the finger lifts. A short tap on a
   black word turns it grey.
4. **Orientation.** Portrait shows one page. Landscape shows a two-page spread like an open mushaf:
   the odd page on the right and the even page on the left (page 1 right, page 2 left). This is the
   same on phone and Boox.
5. **Layout fidelity.** The 1441 Madinah Hafs layout must be exact: ayah positions, where each line
   starts and ends, and the line count per page, including the special opening pages 1–2. Borders and
   decoration may differ. The 1421 (V2) layout is rejected.
6. **Turning a word grey again is manual only.** The app keeps a reveal count per word, for a later
   "weakest pages" view. The count goes up only when a word turns grey→black, and a drag counts each
   word once.
7. **Export:** the grey mushaf with the weak words in black, plus a plain grey option. It is built
   server-side on the VPS, in phase 2 after sync.
8. **Devices:** an Android phone and a Boox. Distribution is replaced by R13. The phone uses natural
   colours. A black-and-white e-ink mode turns on automatically on a Boox
   (`Build.MANUFACTURER == ONYX`) and can be toggled.
9. **No audio or tafsir** for now.

## R10 (2026-10-21, owner)

10. **Offline first, sync optional.** The app works fully offline with no account. In Settings the
    user can sign in and enable sync, and then every signed-in device shares the same weak words,
    marks and bookmarks. Signing out keeps the local data. *(The last page no longer syncs: R76.)*

## R11 (2026-10-21, owner)

11. **Backend and accounts:** a dedicated PocketBase instance on the VPS behind the existing Caddy,
    with no Firebase. Anyone can sign up, with Google sign-in or email and password. Verification
    and password-reset emails go out through a free Gmail app password over SMTP. The devices keep
    local SQLite as the source of truth while offline. Each user can read and write only their own
    records.

## R12 (2026-10-21, Claude's default, the owner may overrule)

12. *(Conflict order replaced by R77; idempotent UUIDs and summed counts still hold.)* **Conflicts:** each word's state is the last action by server receive order. Actions carry a UUID
    and a device id, so retries are idempotent and there are no clock-skew ties. Reveal counts are
    stored as append-only events and summed, never overwritten.

## R13–R15 (2026-10-21, owner)

13. *(Replaced by R16: no Play release.)* **Google Play release.** This replaced R8's "sideloaded APK, no store". The package id is
    `tech.ahmadjz.greymushaf` and can never change. Play requires:
    - in-app and web account deletion;
    - a privacy policy and the Data safety form;
    - an AAB signed with an upload key that is never in git;
    - the current target API level;
    - a closed test with 12+ testers for 14 days before production, because this is a new personal
      developer account.
14. **Free, donations only.** The owner's ShamCash QR goes on the app's website and the README. It is
    not shown in the app unless Google Play's payments policy is confirmed to allow it.
15. **Licences gate phase 0.** Whichever mushaf source phase 0 picks (KFGQPC .ai outlines, or the QUL
    V4 data and fonts) must have terms that allow free redistribution in a public app. Assets never
    go in the public repo: they are fetched at build time or on first launch.

## R16–R18 (2026-10-21, owner)

16. **Personal use only, no public release.** This replaces R13 and R15's public-app clause. The
    1441 word fonts (QUL V4, from the King Fahad Complex) say "charitable only, publishing not
    permitted without prior permission", so the app is not published on Google Play or anywhere
    else. It is for the owner and friends who test it. The repo stays public, and the assets still
    never go in it.
17. **Revealed words are plain black,** like the printed 1441 mushaf. Grey words are plain grey. The
    tajweed colours in the fonts are never shown.
18. **The mushaf ships inside the APK.** The build takes the fonts and word data from the owner's
    own machine (downloaded from QUL with the owner's sign-in) and packs them into the APK, so it
    reads offline from the first launch. Nothing is downloaded on first open.

## R19 (2026-10-21, owner)

19. **The page fills the screen.** Words must be as large as the screen allows, above all on a
    phone. Margins, borders and empty space around the page stay as thin as possible, and the
    text block scales to the available width and height in portrait and in the landscape spread.
    The special pages 1–2 keep their short centred layout (R5) at the same text size as other
    pages.

## R20 (2026-10-21, owner)

20. **Surah names and the basmallah headings are always black.** They are not words: they are never
    grey, never revealed and never counted. The basmallah that is ayah 1:1 on page 1 is a word like
    any other.
21. **A surah heading reads "سورة" plus the name,** in the mushaf calligraphy. The size and spacing of
    the heading and the basmallah match the printed 1441 pages (the owner's .ai pages).
22. **The basmallah heading has two forms, as printed.** Page 2 shows the compact basmallah. Every
    other page shows the wide, stretched basmallah traced from the owner's page-50 .ai file. The
    traced artwork stays on the owner's machine and is packed into the APK, never into the repo.
23. **Every line fits on screen in full.** On the upright phone a full page shrinks slightly so no
    word is cut by the screen edge, with the printed line breaks and one text size across pages.

## R24 (2026-10-21, owner)

24. **A word shows black only once it is saved.** If saving a reveal or a re-grey fails, the word
    keeps its last saved colour and a short "Couldn't save" message offers a retry.

## R25–R28 (2026-10-22, owner)

25. **The reader is full screen.** The phone's status bar and navigation bar are hidden so the page
    gets all the space.
26. **A single page keeps a small side margin.** In portrait the text no longer touches the screen
    edges, so it reads clearly. This narrows R19's "as thin as possible" for the portrait page.
27. **The page number is shown small, for information only.** It is not a button and takes as little
    room as possible. The page list behind it goes away. Navigation comes later as a surah list with
    the juz marked inside it, like the owner's reference app.
28. **Settings has a slider for how light the grey text is.** The owner prefers it lighter, but
    others may not, so it is adjustable.

## R29 (2026-10-22, owner)

29. **Tapping empty space shows the bars,** like the owner's reference Quran app. The reader opens
    full screen (R25). A tap on a spot with no word brings back the phone's bars and a thin top bar
    in the app, which holds Settings (and later the surah list). Another tap on empty space hides
    them. Taps and long-presses on words work as before.

## R30–R32 (2026-10-22, Claude's defaults, the owner may overrule)

30. **Page number style:** small, at the bottom centre of each page, in Arabic-Indic digits (١٠٩), as
    in the reference app. It sits in the page's own blank space; a thin strip is reserved only where
    a page has no room under its last line.
31. **Portrait side margin:** 2% of the screen width on each side.
32. **Grey slider range:** from mid grey (`#808080`) to very light (`#E0E0E0`), starting at today's
    grey (`#B0B0B0`). The setting belongs to each device and is not synced.

## R33–R35 (2026-10-22, owner)

33. **Dark mode,** like the owner's reference Quran app: a black page, unrevealed words dim, revealed
    words bright white. Surah names and the basmallah headings are white in dark mode (R20's "always
    black" means full contrast in the current mode).
34. **Dark mode has its own dimness slider.** It remembers its own level separately from the light
    mode's grey (R28), per device.
35. **Dark mode turns on only by a switch in Settings.** The app starts in light mode and does not
    follow the phone's dark mode.

## R36–R38 (2026-10-22, owner)

36. **Every launch opens in light mode,** even if dark mode was on when the app was closed. Going to
    the background and back keeps the current mode. The dark dimness level (R34) is remembered.
37. **The dark slider runs from very dim to medium grey:** from `#202020` to `#808080`, starting at
    `#505050`. Unrevealed words stay visible and never match the white of revealed words.
38. **Dark mode darkens the whole screen.** The top bar and Settings panel are dark, the page number
    is a soft light grey, and "Couldn't save" is a dark grey box with white text. Ayah-number circles
    are black inside, and their outline and number follow the word (dim, then white once revealed).
    Settings shows one slider, for the mode that is on; each mode keeps its own level.

## R39 (2026-10-23, Claude's default, the owner may overrule)

39. **The app opens fast with all 604 pages inside.** On the Medium_Phone emulator a cold start
    shows the first page within 2 seconds and stays under 300 MiB of memory (PSS as Android reports
    it), even after reading all 604 pages in one session. If loading every page
    up front misses that, pages and their fonts load as the reader nears them, with no visible
    change to text size or layout.

## R40 (2026-10-24, owner)

40. **Speed over invisible pixel parity.** A rendering speed-up may change a handful of edge pixels
    (a few per screen, at letter tips) as long as nothing a reader can see changes: same words, line
    breaks, positions, sizes and colours. Screenshot diffs stay the check, and any change beyond
    stray edge pixels goes back to the owner.

## R41 (2026-11-01, Claude's default, the owner may overrule)

41. **Page turns settle like a native Android app.** After a swipe the page snaps into place about as
    fast as Android's own page swiping, instead of the slower springy finish. Where the finger lets
    go, which page it lands on and the swipe lock during a drag (R3) don't change.

## R42 (2026-11-18, Claude's default, the owner may overrule)

42. **Memory on a real phone is judged by growth, not by the emulator's total.** Reading all 604
    pages in one session may add at most 230 MiB of PSS above the app's own launch figure on the
    same device (R39's 300 MiB total stays the emulator check). The page fonts cannot be unloaded
    once shown, so a long session grows by about their size; restarting the app frees it.

## R43 (2026-11-18, owner)

43. **Long-press reveals one word only.** No drag-to-reveal and no multi-select: after the long-press
    turns the word black, moving the finger reveals nothing else and does not turn the page until it
    lifts (Claude's default). Supersedes the drag part of R3 and R6.

## R44 (2026-11-18, owner)

44. **The next screen is ready before you swipe.** While the owner reads, the app prepares the
    previous and next screen: one page each side in portrait, a whole two-page spread each side in
    landscape. Further pages load after a swipe finishes, not during it. Showing the bars, a reveal
    or a slider move only redraws what changed. Nothing on the page looks different (R40).

## R45–R57 (2026-11-18, owner)

45. **Page-turn arrows.** Two faint round chevron buttons sit at the bottom corners, always shown,
    with an on/off switch in Settings. The left arrow goes to the next page, the right to the
    previous one; in landscape they move a whole spread. A long-press on an arrow lets the owner
    drag it anywhere, and the spot is remembered per orientation. A tap on an arrow never reveals a
    word or toggles the bars.
46. **Marks.** A word carries up to three marks at once: visible (black, R2), a line under it
    (single or double) and a shape around it (rectangle or circle). The line and the shape each
    keep their own colour. Only "visible" counts toward the reveal count (R6).
47. **Tools.** The toolbar's five tools are on/off switches sharing one active colour, and one
    long-press applies every active tool. A mark the word already has is left as it is, even in
    another colour (to change it, remove it and apply again). A single line on a double-lined word,
    or a circle on a boxed word, replaces the old one (Claude's default).
48. **Tap on a marked word.** A word that is only visible turns grey at once (R3). A word with a
    line or shape shows a small box with a checkbox per mark and "Clear all".
49. **Colours:** six fixed ones: red, blue, green, orange, purple, and black (white in dark mode).
50. **The PDF export (R7) shows every mark.**
51. **Floating toolbar,** like Xiaomi's quick ball: a faint circle showing the active tool in the
    active colour. It can be dragged anywhere, tucks half away at a screen edge, and can be pinned
    so it stays fixed. A tap opens a strip with the five tools, the colour, show/hide the top bar
    and hide the toolbar; once hidden it comes back from the top bar menu. A tap on empty space
    still toggles the bars (R29).
52. **Top bar,** like the reference app: a back arrow to the surah list; the surah name with
    "صفحة ٢١٦، جزء ١١" under it; a bookmark icon; and a ⋮ menu with search, the dark mode switch,
    quick jump and Settings. It covers the status bar and the full width. No translation or audio
    (R9).
53. **Bookmarks:** the icon saves or removes the current page, any number of pages, listed on their
    own bookmarks screen.
54. **Quick jump:** a dialog that takes a page number, or a surah and ayah, like the reference app.
55. **Search:** surah name, page and juz, plus text search from the QUL word text the owner
    downloads (Claude's default; the owner had no preference).
56. **Web, not native desktop, for now.** A web build on the VPS, usable only by users signed in with
    a PocketBase account (R11). With a mouse, holding the button is a long-press, and the wheel or
    arrow keys turn pages.
57. **Order:** (1) top bar, borders and arrows; (2) marks and the floating toolbar; (3) surah list,
    bookmarks, quick jump and search; then the phase 1 and 2 work still open (B/W mode, accounts
    and sync, export), and the web build once sign-in exists.

## R58–R60 (2026-11-18, owner)

58. **Sync runs by itself.** Every change saves on the device first (R10). Once signed in, the app
    syncs on launch and whenever the connection returns. Settings has a "Sync now" button showing
    the last sync time and how many changes are waiting.
59. **Borders,** like the reference app: a thin double line down the page's outer edge. In portrait
    that is the right edge on odd pages and the left edge on even pages; in landscape both outer
    edges and the spine.
60. **Page header line:** a thin line at the top of each page with "الجزء ١١" on the right and the
    surah name on the left, in portrait and landscape. In landscape it shrinks the text by a few
    percent; this narrows R19 there.

## R61 (2026-11-19, Claude's defaults, the owner may overrule)

61. **Top bar and header details for run 1 of R57.** The surah name and juz shown in the top bar and
    the page header line are those of the page's first ayah. Pages 1–2 get the header line and border
    too. The dark mode switch leaves Settings for the ⋮ menu; until run 3 the menu holds only the dark
    mode switch and Settings, and the bar has no back arrow or bookmark icon. The arrows start at the
    bottom corners, and their Settings switch starts on. The arrows sit flush in the corners and can
    cover the last line's corner words; a tap there turns the page until the arrow is dragged away.
    On screens shorter than today's phones (16:9 phones, the Boox) the header line shrinks the
    portrait text by about 2% too; taller phones keep today's size.

## R62 (2026-11-19, Claude's defaults, the owner may overrule)

62. **Marks and floating toolbar details for run 2 of R57.** The tools are visible, single line,
    double line, rectangle and circle. Single and double line exclude each other, as do rectangle
    and circle, so turning one on turns its partner off. On first launch only "visible" is on and
    the colour is red, so a long-press works as before; with every tool off a long-press does
    nothing. The line sits just under the word and the shape around it, thin enough not to hide
    the letters. In the tap box, unticking a mark removes it at once (it can be ticked back while
    the box is open), "Clear all" removes every mark including visible and closes the box, and the
    box closes by itself once nothing is left. A grey word with no marks ignores a tap, as before.
    The quick ball sits on the right edge, half tucked, at first launch. It stays where it is
    dropped and tucks half away only when dropped near the left or right edge; pinned, it cannot
    be dragged. With several tools on, it shows the one turned on last, with a small count. The
    strip also holds the pin switch; while it is open, a tap outside it only closes it. The tools, colour, ball spot, pin and hidden state are
    remembered on the device and not synced. The five colours other than black stay the same in
    dark mode. "Couldn't save" and "Couldn't load page" messages sit between the bottom arrows,
    and a failed save of an arrow's spot offers Retry.

## R63–R65 (2026-11-20, owner)

63. **The app opens on the reader at the page last read.** The top bar's back arrow (R52) opens the
    surah list; picking a surah, juz or bookmark there takes the reader to its page.
64. **Bookmarks are a second tab on the surah list screen:** السور | العلامات.
65. **Search works like the reference app.** Typing shows up to five matching ayahs under the search
    field, each with its text and "سورة (٢) البقرة: ١٠٤ (صفحة ١٦)", plus a "full results" row. The
    full results screen shows the count ("٩٢ نتيجة في البحث عن ...") and every ayah with the searched
    words coloured. Opening a result goes to its page with the ayah shaded behind its words; the
    words keep their own grey or black.

## R66 (2026-11-20, Claude's defaults, the owner may overrule)

66. **Navigation details for run 3 of R57.** Each surah row shows its number, name, "مكية - N آيات"
    (or مدنية, as in the reference app) and its first page; a "الجزء N" row with its page sits where each juz begins in the list,
    and tapping it opens that juz. In a landscape spread the bookmark icon is filled when either
    page is saved; a tap removes the saved pages, or saves the right-hand page. The bookmarks tab
    lists the newest first, each with surah, page, juz and a remove button. Quick jump is one dialog
    with a page field and a surah picker with an ayah field. In search, a number also finds that page
    and juz, a surah name finds the surah, and text matching treats أ/إ/آ/ا, ى/ي and ة/ه as the same
    letter. A quick jump to a surah and ayah shades that ayah too. The search shading clears on the
    next tap or page turn. The last page read stays on
    the device and is not synced. A failed save while the mark box is open shows "Couldn't save"
    with Retry inside the box.

## R67–R72 (2026-11-20, owner)

67. **B/W grey words** use the same grey as light mode, and the grey slider still works.
68. **B/W marks are all drawn black** (white in dark mode) and the toolbar's colour row hides. Each
    mark keeps its stored colour, which shows again once B/W is off.
69. **B/W page and chrome.** Borders and the header line stay black, at least 1 px thick. The search
    shading is light grey instead of light blue. The top bar, Settings, switches and sliders are
    black, white and grey only, with no colour accents.
70. **Dark mode works in B/W:** a black page, dim words, white revealed words and white marks.
71. **The B/W switch is in Settings.** It starts on for a Boox (`Build.MANUFACTURER == ONYX`) and off
    elsewhere; once the owner flips it, the choice is remembered on that device across launches.
72. **In B/W the page changes instantly,** with no slide (arrows, quick jump, search results).

## R73 (2026-11-20, Claude's defaults, the owner may overrule)

73. **B/W details.** In search results the searched words are bold and underlined instead of
    coloured (R65). The mark box swatches, the toolbar's tool icons and error text are black, white
    or grey too. A swipe still follows the finger; only arrows, quick jump and search jump at once.
    The automatic Boox check can be faked on a debug build with
    `adb shell setprop debug.greymushaf.manufacturer ONYX`; release builds ignore it.

## R74 (2026-11-20, owner)

74. **Arrow turns are instant everywhere.** A tap on the left or right arrow shows the next or
    previous page (a whole spread in landscape) at once, with no slide, in colour on the phone as
    well as in B/W (extends R45 and R72). A finger swipe still follows the finger. Quick jump and
    search already jump.

## R75 (2026-11-20, owner; sizes are Claude's defaults)

75. **Bigger arrows on the Boox.** On large screens (the Boox and tablets) the arrows are 64 dp
    instead of 44, with a bigger chevron, and start 16 dp in from the bottom corners instead of
    flush (narrows R61). Phones keep today's arrows. A spot the owner dragged an arrow to is kept.

## R76–R80 (2026-11-20, owner)

76. **The last page is not synced.** Each device opens on its own last page (replaces R10's last page
    clause; confirms R66).
77. **Newest change wins.** When two devices changed the same word, mark or bookmark, the change made
    last (by when it was made) wins once both have synced. Every reveal from every device still adds
    to the reveal count (R6), even one a newer change later overrode.
78. **Sign-in has its own screen,** opened from an "Account" row in Settings: email, password, Sign in,
    Create account and Forgot password. Signed in, Settings shows the email, "Sync now", the last sync
    time, the number of changes waiting, and Sign out (R58).
79. **Email and password only for now.** Google sign-in (R11) comes in a later run.
80. **The server is `mushaf.ahmadjz.tech`:** a dedicated PocketBase container
    (`/opt/vps-infra/pocketbase-mushaf`, 127.0.0.1:8093) behind the shared Caddy, which gets one new
    site block and a reload.

## R81 (2026-11-20, Claude's defaults, the owner may overrule)

81. **Account details.** Signing in requires a verified email. Changes made while signed out upload at
    the next sign-in.

## R82 (2026-11-20, owner; the reset details are Claude's defaults)

82. **No sign-up in the app for now.** The owner creates his friends' accounts himself in the
    PocketBase admin page, already verified. The sign-in screen has only email, password and Sign in:
    "Create account" and "Forgot password" are left out (narrows R11 and R78), and the owner resets
    a forgotten password in the admin page. TODO later: self sign-up, verification and reset emails
    over Gmail SMTP.

## R83 (2026-11-20, Claude's default, the owner may overrule)

83. **One account per device.** Once a device has synced with an account, signing in there with a
    different account is refused with "This device holds another account's words. Sign in with that
    account." Nothing is deleted or mixed between accounts. Signing out and back in with the same
    account works as before. To hand a device to someone else, clear the app's data first.

## R84 (2026-11-20, owner)

84. **The PDF export (R7, R50) is on hold.** Nothing of it is built for now; the export rulings
    (start, delivery, page shape, mark colours, range, render source) stay open until it resumes.
    Finding kept for then: `ai-pages/` holds only 74 of 604 pages, so a 604-page export would draw
    from the QUL fonts and page data.

## R85–R87 (2026-11-20, owner)

85. **The web build lives at `mushaf.ahmadjz.tech`,** the same address as the sync server: the reader
    at the root, PocketBase under `/api`. If sharing the address causes a problem, it moves to
    `read.mushaf.ahmadjz.tech`.
86. **The web page needs a connection.** Working offline in the browser is not promised.
87. **The mushaf fonts and page data are served by the VPS behind sign-in.** A signed-out browser
    gets none of them. This is not publishing (R16), because only signed-in accounts can load them.

## R88 (2026-11-20, Claude's defaults, the owner may overrule)

88. **Web details.** Signed out, the web page opens on the sign-in screen, and the reader appears
    after sign-in. The browser keeps a working copy of the account's words, marks and bookmarks and
    syncs it like a device (R58), so a refresh opens at once. One account per browser, as per device
    (R83). Signing out on the web stops the fonts loading until the next sign-in. The web has no B/W
    switch default (R71 starts it off).

## R89–R91 (2026-11-29, owner)

89. **Settings is its own page,** not a panel sliding up over the reader. It opens full screen with a
    Back button, scrolls when it doesn't fit, and Back returns to the same page of the Quran. Changes
    still save straight away.
90. **The visibility slider runs from invisible to fully clear,** in light and dark mode. At the far
    left unrevealed words vanish into the page; at the far right they look as clear as revealed
    words. Each mode still keeps its own level (R34), and a saved level opens at the same grey it
    showed before. Replaces the ranges in R32 and R37.
91. **The app remembers light or dark mode.** Reopening the app shows the mode it was in when it was
    closed. Replaces R35's "starts in light mode" and R36.

## R92–R95 (2026-11-30, owner)

92. **The app is called مصحف التثبيت · Thabit Mushaf.** The Android package id stays
    `tech.ahmadjz.greymushaf` (R13).
93. **The home-screen label is Arabic only:** "مصحف التثبيت". Settings shows the Arabic and English
    names together, beside the app icon.
94. **The icon is an open mushaf in grey lines with one dark line,** a revealed word. It is bold and
    simple so it reads on the Boox and at small launcher sizes.
95. **Settings ends with the developer line from Sohba:** "تم التطوير من قبل أحمد جمعة زبادنة ·
    ahmadjz.tech". Tapping it opens https://ahmadjz.tech in the browser.

## R96–R105 (2026-11-30, owner): review and memorization plan

96. **مراجعة plan.** The owner enters the memorized page ranges (for example 1–404 and 515–537),
    pages per day (for example 10) and days per week (for example 5). The days are flexible: any N
    days in the week count. Every day the app shows "from page A to page B", skipping pages that are
    not memorized and wrapping back to the first range after the last.
97. **Logging what was read.** The owner logs how far they actually read. The log is pre-filled with
    today's target and can be less or more.
98. **Short and missed days.** The next day starts where the owner actually stopped. A missed day
    piles nothing up; the plan simply continues.
99. **حفظ جديد plan.** The owner enters the ranges to memorize (for example 405–514 and 538–604) and
    the daily amount: one page, half a page, a quarter page, one ayah or two ayahs. The app shows
    today's portion; tapping it opens the reader on that page with the portion shaded, as search does.
100. **Half and quarter pages end at an ayah end,** the one nearest the exact half or quarter, never
     in the middle of an ayah.
101. **مراجعة المحفوظ الجديد.** Alongside new memorization the app shows the last N memorized pages to
     read (N set by the owner, for example 10), not counting today's new portion. On the first day
     there is nothing; the window grows to N pages and then moves forward with each memorized page.
102. **A newly memorized page joins the big مراجعة only when it leaves the recent window,** so no page
     is read twice on the same day.
103. **Plans and logs sync to the account** through the server, like words, marks and bookmarks, so
     the phone, Boox and web share them.
104. **Statistics page,** like the habit tracker's dashboard: streaks, completion per week, pages
     reviewed, completed review cycles (ختمات) and memorization progress.
105. **No reminders or notifications for now.** They may be added later.

## R106–R110 (2026-11-30, owner)

106. **New memorization moves on only when the owner taps "حفظته ✓"** under today's portion. A day with
     no tap repeats the same portion the next day; nothing is skipped.
107. **Logging a day again replaces that day's log,** from any device. This is also how a wrong entry
     is corrected.
108. **The streak counts weeks in a row that reached the chosen days per week,** shown with "this week
     3/5" beside it.
109. **Changing the plan keeps the current position.** New ranges or amounts apply from the next
     portion; nothing restarts.
110. **The planner is a "الورد" item in the ⋮ menu.** It opens an Arabic page with tabs: Today
     (مراجعة, حفظ جديد and مراجعة المحفوظ الجديد, each with a tappable page reference and a log button),
     Statistics and Plan settings.

## R111 (2026-11-30, Claude's defaults, the owner may overrule)

111. The week starts on Saturday and a day ends at midnight on the device clock. An ayah longer than
     the half or quarter is taken whole. A ختمة is one full pass over the memorized ranges as they
     stand. مراجعة المحفوظ الجديد is logged with a single "done" tick that counts in the statistics.

## R112 (2026-11-30, Claude's defaults, the owner may overrule)

112. After "حفظته ✓" today's portion stays shown as done until midnight, with a small "زيادة" button
     that shows the next portion; marking that one done extends today's log to cover both. Correcting
     an older day's log keeps later days as logged; statistics and the recent window are recalculated,
     and the next position follows the latest day's log.

## R113 (2026-11-30, Claude's default, the owner may overrule)

113. New memorization continues forward from the current position. When nothing is left ahead (for
     example a range added before the current page), it goes back to the earliest page in the plan
     that is not memorized yet, so "plan complete" shows only when every page is done.

## Phases

0. **Feasibility spike:** get the 1441 word data (QUL V4 layout plus words, and fonts if they can be
   used), or segment the owner's .ai outlines into words. Prove tapping and colouring on a sample of
   pages, including 1, 2 and one dense page. Check the asset licences.
1. **Offline reader:** grey pages, reveal and re-grey, navigation by page, surah and juz, bookmarks,
   last page, B/W mode.
2. **Sync and export,** plus accounts and the web page for privacy, account deletion and donations.
3. ~~**Play release**~~: dropped by R16. Friends install the APK directly.
4. **Handwriting, stats, search by text.**

## R114–R119 (2026-12-01, owner): start review from a page

114. **"أبدأ المراجعة من صفحة"** is an optional field in الخطة under the review ranges. It must be a
     page inside the review ranges being saved; otherwise it shows "اختر صفحة من نطاق المراجعة".
115. **Saving it sets where the next مراجعة portion starts** (for example 201 after reaching 200). It
     is not a reading log: it does not count in pages reviewed, the weekly bars, the streak or
     "this week x/N".
116. **It moves the position once, when saved.** Day logs saved after it move the position as usual
     (R97/R98); a later plan edit without a new start page keeps the position (R109).
117. **A ختمة counts from the start page:** wrapping past the last memorized page and back to the
     start page completes one cycle.
118. **The field is empty after saving** (it may show the current position as a hint), so re-saving
     the plan for other changes does not jump back.
119. **It syncs with the plan (R103); the latest edit wins across devices.**

Claude's defaults (2026-12-01): a review day log saved on the same date as the start page counts only
if it was saved after the start page; correcting a day before that date does not move the position.
A plan edit on a device that has not yet received another device's start page wins as the latest
edit, so that start page is dropped.

## R120–R125 (2026-12-01, owner): hide the parts of a plan that are not set up

120. **A review-only plan is valid;** saving الخطة with empty memorization fields works.
121. **With no memorization plan, اليوم shows only the مراجعة card.** The حفظ جديد and مراجعة المحفوظ
     الجديد cards do not appear (no "أعدّ خطة الحفظ").
122. **With no memorization plan, الإحصائيات shows only review figures:** week streak, "مراجعة · هذا
     الأسبوع x/N", ختمات, pages reviewed and the weekly bars. No "حفظ · هذا الأسبوع", no memorization
     progress card and no new-pages review count.
123. **In a review-only plan the streak depends only on the review days.**
124. **الخطة still shows the memorization section** so it can be filled in later. Once a memorization
     plan is saved its cards and figures appear right away, and on other devices after sync.
125. **The same holds the other way:** a memorization-only plan hides the مراجعة card and the review
     figures.

Claude's default (2026-12-01): in a memorization-only plan the week-streak card keeps only
"حفظ · هذا الأسبوع x/N", since the streak counts review weeks (R108).

## R126–R130 (2026-12-04, owner): Arabic UI and the update dialog

126. **The whole app is Arabic and right-to-left.** Every label, button, tooltip and message is Arabic,
     the ⋮ menu opens from the right, and Android's built-in labels (OK, Cancel, tooltips) are Arabic.
127. **Settings → About shows only مصحف التثبيت;** the English "Thabit Mushaf" line goes. The
     ahmadjz.tech link stays.
128. **Two kinds of update, as in Tariq.** Optional: a popup "يوجد تحديث جديد" with what is new and
     «لاحقًا» / «تحميل التحديث», shown once per new version. Required: a full screen "يلزم تحديث
     التطبيق" that blocks the app until it is updated, set only when an old version would break.
129. **«تحميل التحديث» opens a download page on mushaf.ahmadjz.tech** (public, no sign-in) showing the
     latest version, what is new and a button that downloads the APK.
130. **The first release with the updater is 1.0.0.**

Claude's defaults (2026-12-04): the web build shows no update popup (it is always the latest); the app
checks on open and when brought back; every release carries a short Arabic note of what changed, which
the popup and the download page show.

## R131–R134 (2026-12-04, owner): delete a plan and pick ranges in rows

131. **Deleting a plan removes only the plan.** Past day logs and the statistics stay; setting up a
     plan again later keeps that history. The removal syncs to the other devices.
132. **Deleting asks first:** «حذف خطة المراجعة» (or «حذف خطة الحفظ») opens "حذف خطة …؟" with «حذف»
     and «إلغاء».
133. **Ranges are rows, not typed text.** Each row is «من صفحة [__] إلى صفحة [__]» with the surah name
     under each number, an ✕ to remove the row, and «+ إضافة نطاق» below the rows. Review and
     memorization ranges use the same rows.
134. **الخطة is two cards, مراجعة and حفظ جديد,** each with its own «حفظ» and a «حذف» shown only
     when that plan exists. Days per week is a row of ١–٧ chips.

Claude's defaults (2026-12-04): while a plan is deleted its figures are hidden as in R122/R125; the
logs are kept and the figures return when the plan is set up again. The ✕ on the only range row
clears it. The first sync after updating pulls the plans once more, so a deletion an older version
skipped still arrives.

## Arrow size, page edge words, download page text (2026-12-05)

135. **Arrow size slider** (replaces the fixed sizes of R75). Settings has «حجم أسهم التقليب», a slider from 44 to 96 px with a live
     sample arrow beside it while dragging. Saved on this device only. Saved arrow positions stay on
     screen at any size.
136. **«إظهار أول وآخر كلمة في الصفحة»** (default off) shows the first and last Quran word of every
     page in the text colour (white in dark mode). Display only: it records no reveal, no reveal
     count, nothing syncs and marks are unchanged. While it is on, tapping such a word does not grey
     it; marks still work. Turning it on or off redraws the pages straight away.
137. **Download page text.** /app shows under the heading: "مصحف التثبيت: مصحف المدينة (١٤٤١) بكلمات
     باهتة، تُظهر فيه الكلمات التي تنساها وتعلّمها لتراها كلما راجعت، مع ورد يومي لمراجعة المحفوظ
     والحفظ الجديد وإحصائيات، ومزامنة بين الهاتف والجهاز اللوحي والويب."
138. **Released as an optional update.**

Claude's defaults (2026-12-05): the arrow starts at 52 px on a phone and 72 px on a tablet, and its
chevron grows with it. "Last word" is the word before the page's closing ayah number; the number
itself stays as saved. Dragging a reveal across an edge word while the setting is on records nothing
for that word.

## R139–R143 (2026-12-06, owner): a third plan, «نظرة سريعة» (quick look)

139. **«نظرة سريعة» works like مراجعة:** a moving window over page ranges the owner sets (e.g. pages
     10–30 today, 31–51 the next day), clean pages included, wrapping at the end of the ranges.
140. **الخطة gets a third card like مراجعة:** range rows, pages per day, days per week (١–٧ chips),
     an optional start page, and its own «حفظ» and «حذف».
141. **اليوم shows a «نظرة سريعة» card** with a tappable page reference and a log button. It is hidden
     when there is no quick-look plan (as R121/R125).
142. **Its statistics stay separate.** Quick-look pages do not count in مراجعة pages, the review
     streak or ختمات. It shows its own "نظرة سريعة · هذا الأسبوع x/N".
143. **It syncs like the other plans and logs,** and older app versions must not break or lose data.

Claude's defaults (2026-12-06): the card comes after مراجعة on اليوم, in الخطة and in الإحصائيات.
Logging, correcting and «أبدأ من صفحة» behave as in مراجعة. Versions 1.0.1/1.0.2 skip quick-look
records without harm (they show no quick-look card), so the update is optional, not required; the
first sync after updating downloads plans and day logs once more so nothing an older version skipped
is lost.

## R144–R147 (2026-12-06, owner): «صفحات الكلمات المعلّمة» (flagged pages) reading mode

144. **Opened from the ⋮ menu, it shows only pages with at least one flagged word:** a black
     (revealed) word, or a word with any line or shape mark. Whole Quran.
145. **Pages flip left/right exactly like the normal reader** (no vertical feed): full real pages with
     their real page numbers.
146. **Two-page (landscape) mode keeps the real mushaf pairs:** if only one page of a pair has a
     flagged word, its partner page shows beside it too.
147. **A small label shows you are in this mode,** with a way back to the normal reader.

Claude's defaults (2026-12-06): the page list is fixed when the mode opens (un-revealing a word does
not make its page vanish mid-session) and refreshes the next time it opens; tapping and marking work
as usual; the first/last-word display (R136) does not count as flagged; with no flagged pages it shows
a short Arabic message; leaving returns to the page you were on before.

## R148–R150 (2026-12-06, owner): flagged pages mode details

148. **It opens at the first flagged page from where you are,** wrapping to the start of the Quran
     when none comes after.
149. **Search, jump, surah/juz, bookmark or a wird page link closes the mode** and opens the normal
     reader at that page.
150. **If the app closes during the mode,** it reopens in the normal reader at the page you were on
     before entering it.

## R151–R155 (2026-12-09, owner): choose the day when recording a wird entry

151. **Every record action (مراجعة, نظرة سريعة, حفظ جديد/زيادة, مراجعة المحفوظ الجديد) offers اليوم or
     أمس,** default اليوم. No full date picker, no future dates.
152. **The dialog shows the concrete date.** If that kind already has a log on the chosen day, it says
     the save will replace it (review/quick) before saving.
153. **Hifz on أمس** extends yesterday's hifz log only when contiguous (same rule as `canExtendHifz`);
     backdating hifz is blocked with a clear Arabic message when a hifz log dated today exists.
154. **Recording أمس never flips today's** "تم التسجيل ✓", hifz done or recent checkbox.
155. **`at` stays the real save time;** the midnight timer, the dialog's starting date and sync are
     unchanged. No server change (`wird.pb.js` accepts any real date).

Claude's defaults (2026-12-09): choosing أمس keeps the portion the dialog is showing and only changes
its date (after midnight that is the portion meant for yesterday); for مراجعة المحفوظ الجديد أمس
records "done" for yesterday without rebuilding yesterday's window; a non-contiguous hifz on أمس is
blocked with a message rather than saved as a second log. A مراجعة/نظرة سريعة entry for أمس when a
new start point was set today is saved and counted in the stats, but does not move today's portion
(the new start point wins).

## R156–R158 (2026-12-09, owner): Latin digits and a UI font

156. **App numbers use Latin digits (109).** Every number the app itself shows (top bar, menus,
     navigation, search, quick jump, wird, dialogs, hints and error messages) is Latin. The page's own
     chrome keeps R30/R60: the page number under each page and «الجزء ١١» in the page header line stay
     Arabic-Indic, in their current font. Mushaf artwork (words, ayah circles, surah headings) is untouched.
157. **The app's UI font is Tajawal** (OFL, bundled in the app, so it works offline and on the web
     before sign-in). Dubai is not used: its licence does not allow a public app to ship it. Page
     chrome and mushaf fonts keep their own fonts.
158. **The /app download page is not changed** in this run (R137's text and browser fonts stay).

Claude's default (2026-12-09): number fields keep accepting both ١٢٣ and 123 and show what was typed.

## R159–R165 (2026-12-09, owner): invite-only self sign-up, part 1

159. **R11 clarified: "no Firebase" means no Firebase backend or storage.** Other Firebase services,
     such as push messaging, are allowed when they are the better choice.
160. **Invites.** Only the owner's account sees «دعوة صديق» in the account screen. It creates a
     single-use code valid for 7 days, which the owner sends on WhatsApp. The server accepts only
     invites created by the owner's account. The app is still not published (R16); invites are how
     friends join without the owner setting up their phone.
161. **Sign-up.** The sign-in screen gets «إنشاء حساب»: invite code, name, email, password. A
     verification email is sent; after tapping its link the friend signs in (R81 still holds). No valid
     code, no account. This replaces R82's "no sign-up" and narrows R11's "anyone can sign up".
162. **Forgot password.** «نسيت كلمة المرور» → email → the reset link opens a small page on
     mushaf.ahmadjz.tech to choose a new password.
163. **Arabic emails.** The verification and reset emails are Arabic, right to left, and each says to
     check the spam folder. PocketBase's app name becomes «مصحف التثبيت».
164. **The web build gets the same screens.**
165. **No account deletion in this part.** The owner deletes accounts in the admin page.

Claude's defaults (2026-12-09): the owner's account is fixed on the server (its record id in the
server configuration, not in the app or the repo); without it nobody can create invites. The invite
code is short enough to paste from WhatsApp (letters only, no look-alike characters) and is rate
limited. The sign-in screen offers «إعادة إرسال رسالة التفعيل» for an account that is not verified yet.
On a device or browser already bound to an account (R83), «إنشاء حساب» is disabled with the R83
message, so an invite is never used up on an account that device would refuse. A password-reset link
also verifies an unverified email (it proves the same mailbox). Signing up never signs in by itself.
The verify and reset pages are plain pages that load no mushaf assets. Google sign-in and wird
reminders are later parts.

## R166–R168 (2026-12-10, bars auto-hide)

166. **The bars hide by themselves after 10 seconds.** Once the top bar and phone bars are shown (an
     empty-space tap, a word tap per R167, or the floating toolbar's show-top-bar button, R51), they
     hide again 10 seconds later. Only using the bar itself (its buttons, the surah name, the ⋮ menu)
     restarts the 10 seconds; reading, swiping, revealing and marking do not. No Settings switch.
     A tap while they are shown still hides them at once (R29). Claude's defaults: they never hide
     while something opened from them is still up (the ⋮ menu, Settings, surah list, search, wird,
     quick jump, a dialog, the floating toolbar strip); coming back from one starts a fresh 10
     seconds; web and Boox behave the same.
167. **A tap on a word with no tap action toggles the bars like empty space.** That is a grey word
     with no marks (replaces R62's "a grey word with no marks ignores a tap"), a first/last word shown
     by R136, or a word whose own reveal or re-grey is still saving (a revealed word with only a mark
     still saving keeps its re-grey tap). A revealed word still turns grey on a tap (R3)
     and a marked word still opens its box (R48), so a second tap on a word just greyed shows the
     bars. With the floating strip open, a tap outside it still only closes it (R62).
168. **No double-tap guard.** Two quick taps on a revealed word grey it, then toggle the bars; there
     is no delay that ignores the second tap.

## R169–R171 (2026-12-10, tutorials page)

169. **A public «شروحات» page** at mushaf.ahmadjz.tech/tutorials lists how-to videos, each with a short
     Arabic title and description, a player and a download button. Anyone with the link can open it,
     like the /app download page, even though the videos show mushaf pages.
170. **Where it is linked:** the /app download page, and inside the app as «شروحات» in the ⋮ menu
     next to Settings. It opens in the browser.
171. **New videos need no app update.** The page lists the videos named in a list kept on the server
     beside the video files; adding a video means uploading it and adding it to that list.

## R172–R178 (2026-12-10, mutashabihat)

172. **A long-press on a black word opens a full «المتشابهات» page** (not a sheet) listing the places
     similar to that word, each with its whole ayah. If a mark tool is on and the word lacks that
     mark, the first long-press still adds the mark and a second long-press opens the page. The page
     has filters: the same surah, chosen surahs, or the whole Quran.
173. **Nothing on the متشابهات page is saved.** The chosen surahs and the filter are for that one
     lookup only; the page opens fresh each time. Nothing about it is synced.
174. **The متشابهات page shows only places that come from real memorizers' sources** (a cited book
     or curated list), never matches the app guesses by itself. Each place shows its whole ayah, with
     the differing words highlighted when the source names them. No «all places of this word» list.
     The easiest page wins: the app goes to a scholar who is not used to phone apps.
175. **The متشابهات data is our own dataset, grown over time** from books and sites, each entry with
     its source. It can be published as open source. The feature can ship first with the free lists
     that already exist and grow as entries are added.
176. **The app downloads the متشابهات data from our server**, not from the app itself, so new entries
     need no app update. The app checks the data's version and downloads a newer set when there is
     one. Claude's default: the app also carries a copy inside, so it works with no internet on the
     first run.
177. **The dataset lives in the owner's own GitHub repo, in our own format.** (2026-12-10: replaces
     "started from the free GitHub list" — no existing dataset is copied as it is.) The free GitHub
     list (Waqar144/Quran_Mutashabihat_Data, CC0) and QUL's lists are general knowledge we learn from
     and check against; our entries are rebuilt in our own fields, and the README credits them as
     references.
178. **An entry can be a family across the whole Quran, not only a pair.** For example every
     «ما / بما / مما» + «كسبت / عملت / كسبوا / عملوا …» place in the Quran is one family the owner
     confuses; the page shows the whole family with the differing words highlighted.

## R179–R183 (2026-12-10, mutashabihat dataset)

179. **The dataset repo is `ahmadjz/quran-mutashabihat`** on the owner's GitHub, public.
180. **The dataset is CC0**: anyone may use it freely without crediting it, like the Waqar144 list.
181. **The owner's own examples count as sourced** (source: a memorizer, the owner) and show on the
     page from the first release: Yusuf 11/12, Nahl 84/89, 89/102, 16:127 ↔ 27:70, the R183 family,
     and the Anfal groups of R182.
182. **Anfal «يا أيها» is two groups**: «يا أيها الذين آمنوا» at 8:15, 20, 24, 27, 29, 45, and
     «يا أيها النبي» at 8:64, 65, 70.
183. **The first R178 family is only «ما كسبت / ما عملت»** (10 places, e.g. 2:281, 3:161, 16:111,
     39:70), not every ما/بما/مما + كسب/عمل form; wider forms can be added later as their own entries.
     Claude's default: the data is served at `mushaf.ahmadjz.tech/datasets/mutashabihat/`.

## R184–R185 (2026-12-10, mutashabihat page)

184. **The long-pressed ayah shows once at the top of the «المتشابهات» page** as the ayah you are on;
     the similar places are listed below it, and the filters change only that list.
185. **No source line on the page.** Each row shows only the surah name, the ayah number and the whole
     ayah; sources stay in the dataset.

## R186–R187 (2026-12-11, book-sourced mutashabihat)

186. **Groups from «درة التنزيل وغرة التأويل» go live without a review first** (status `verified`), citing
     the Umm al-Qura 1418 edition (tahqiq Muhammad Mustafa Aydin) and its page, once each place is checked.
     Claude's default: سورة البقرة first as a pilot, then the rest.
187. **The words the book names as differing are highlighted**, with the book page as evidence.

## R188–R189 (2026-12-11, owner): open sign-up

188. **No invite code.** Anyone can create an account with a name, email and password: no code and no
     owner approval. «دعوة صديق» and the «رمز الدعوة» field are removed. This replaces R160 and R161's
     "No valid code, no account". R16 and R87 now mean "behind sign-in" instead of "owner and friends only".
189. **Confirming the email is optional.** A new account can sign in, sync and read straight away
     without confirming its email. It stays marked not verified and can be verified later from the
     email link. This replaces R81's "Signing in requires a verified email" and R161's "after tapping its
     link the friend signs in".

## R190–R191 (2026-12-11, owner): after sign-up

190. **Signed in straight away.** After «إنشاء الحساب» succeeds, the app signs the new account in and
     says the confirmation email was sent and confirming is optional. This replaces the 2026-12-09
     default "Signing up never signs in by itself".
191. **Confirm email from settings.** While the account's email is not confirmed, settings shows a
     «تأكيد البريد الإلكتروني» option that sends the confirmation email; once confirmed it shows the
     email as confirmed. Reading and sync never depend on it.

## R192 (2026-12-11, owner): browser and download links

192. **Each version points to the other.** The download page (`/app`) says the mushaf can be tried in
     the browser right away, with a button that opens the web reader. The web version links to the
     download page; the Android app links to the web reader.
     Claude's defaults: the Android ⋮ menu gets «النسخة على المتصفح» (opens mushaf.ahmadjz.tech in the
     browser); the web ⋮ menu gets «تحميل تطبيق أندرويد» (opens `/app`), and the web sign-in screen shows
     the same link so a visitor without an account can still find the APK.

## R193–R198 (2026-12-12, owner): clear marks and a shorter ⋮ menu

193. **Clearing marks removes everything the word's "Clear all" removes:** revealed words go back to
     grey and lines and shapes go away. Bookmarks, reveal counts and the wird stay as they are.
194. **Clear this page** is a ⋮ menu item, «مسح تعليمات الصفحة ٢١٦», with a Cancel / Clear
     confirmation. **Clear the whole Quran** is a Settings row, «مسح تعليمات القرآن كله», with the
     same kind of confirmation.
195. **In landscape** the menu item clears both shown pages and names them: «مسح تعليمات الصفحتين ٢١٥ و٢١٦».
196. **No undo.** The confirmation is the safety net.
197. **Shorter ⋮ menu.** Search moves out of the menu to an icon in the top bar next to the bookmark
     icon. The dark mode switch moves into Settings. «النسخة على المتصفح» (web: «تحميل تطبيق أندرويد»)
     and «شروحات» move to the end of Settings.
198. **Settings shows the app version** at the end of the page.

## R199–R200 (2026-12-12, owner): portable mutashabihat dataset

199. **A portable copy of the dataset uses Tanzil text.** Alongside the app's file, the dataset repo
     also offers a version anyone can use without QUL: standard word ids, the ayah text from Tanzil
     with the similar and differing words marked, and a CSV. New books go into both automatically.
200. **The dataset repo must be clear for anyone to use**, not only for developers who know QUL.

## R201 (2026-12-12, owner): clearing marks across devices

201. **A clear removes what the device holds when it is pressed** (all of the account's marks when it
     is online and synced). Marks made on another device that was offline at that moment come back
     when that device syncs. A word the clear removed and that another device had changed earlier stays
     cleared (R77, newest change wins). (Search icon sits next to the bookmark icon, confirmed.)
     *(Wording corrected 2026-12-12: first written as "what had reached the server".)*
     Claude's defaults: a bulk clear also clears the stored reveal of a first/last word shown by R136
     (it stays black while that setting is on); the version in Settings comes from the build, on web too.

## R202–R204 (2026-12-12, owner): portable dataset downloads

202. **Downloads in two places:** an `export/` folder in the dataset repo that opens right on GitHub,
     and the same files attached to each GitHub release.
203. **Text style:** Tanzil's Uthmani text, plus a plain column without diacritics for searching in a
     spreadsheet.
204. **Spreadsheet row:** one row per ayah in an entry: entry, ayah, full ayah, similar part, differing
     words, book and page. A bracketed copy of the ayah is wanted only if easy to keep; Claude kept it
     out because Tanzil's terms forbid changing its text.

## R205–R207 (2026-12-12, owner): surah list top bar

205. **The surah list has no back arrow.** In its place an open-book icon, «الصفحة الأخيرة», returns
     to the reader exactly as it was left (same page, landscape spread, flagged-words mode, wird
     shading). The phone's back gesture does the same. Title on the right; book, search and ⋮ on the
     left; the two tabs stay.
206. **Search and ⋮ on the surah list.** Search opens the search screen; picking a result closes the
     list and opens that page, backing out returns to the list. The list's ⋮ menu holds
     صفحات الكلمات المعلّمة, الورد, انتقال سريع and الإعدادات (no page-only items).
     Claude's default: a Settings change made from the list redraws the list at once.
207. **Built right after clear-marks** (R193–R198, R201), as its own job.

## R208–R210 (2026-12-12, owner): APK on Telegram

208. **A public Telegram channel carries every APK release,** alongside the website download (which
     is slow from the owner's side). Anyone can find and join it. This extends R16/R188 the same way
     the public `/app` download already does.
209. **Posting is automatic.** Each release, after the website publish succeeds, a bot posts the same
     signed APK with its version and Arabic notes to the channel; no manual step.
210. **The `/app` download page links to the channel** («تحميل من تيليجرام» or similar), next to the
     existing download button.
     Claude's defaults: the in-app updater still opens `/app`; a Telegram failure leaves the website
     release valid and can be retried without rebuilding; the bot token stays in a locked file on the
     VPS, never in the repo.

## R211 (2026-12-12, owner): suggestions and bugs through Telegram

211. **The app invites suggestions and bug reports** through the channel's direct messages,
     `https://t.me/thabit_mushaf?direct`, on Android and web. It sits in Settings, next to the version number.

## R212 (2026-12-12, owner): overlapping mutashabihat entries are merged

212. **When one entry's ayahs sit inside another entry, merge them into the bigger entry**, which then
     cites every book. Each ayah keeps the longer marked passage and every highlighted word from both.
     This applies to every new book import and to the existing overlapping entries (184 cases on
     2026-12-12). Example: Durra's 2:170 / 31:21 pair folds into al-Burhan's 2:170 / 5:104 / 31:21
     entry, keeping Durra's longer passage from «وَإِذَا قِيلَ لَهُمُ».

## R213–R214 (2026-12-12, owner): the web opens on the mushaf

213. **The web opens straight on the mushaf, like the phone.** Anyone with the link reads without an
     account; signing in and signing up stay optional in Settings. The VPS serves the mushaf fonts and
     page data to signed-out browsers. This replaces R56's "usable only by users signed in", R87's
     "behind sign-in" and R88's "Signed out, the web page opens on the sign-in screen" and "Signing out
     stops the fonts loading"; R188's reading of R16/R87 as "behind sign-in" no longer applies to the web.
214. **Signing out on the web works like the phone (R10, R83).** The marks, words and bookmarks stay in
     that browser and the mushaf stays open; only the same account can sign in there again.
     Claude's defaults: the web still does not keep the mushaf files between visits (R86 stands); the
     old web session endpoints stay for one release so open older pages keep working; the APK download
     link stays where it is in the web Settings (R197) now that the sign-in screen is no longer the landing page.

## R215–R216 (2026-12-12, owner): Shamela book imports

215. **Every new book's groups go live right after the independent check** (status `verified`), citing
     the book's edition and page, with no owner review first. This extends R186 from Durra to every
     book imported with /import-shamela-book.
216. **The first real /import-shamela-book run is «كشف المعاني في المتشابه من المثاني»**
     (https://shamela.ws/book/1403), as the end-to-end proof of the skill through dataset release 9.
     Claude's defaults: batches run one after another (parallel only if a real book proves too slow);
     Astra extracts and Sol (`gpt-5.6-sol` on the CLI) checks, as the skill already sets.
     *Note (2026-12-12, later):* the CLI is now Codex 0.177.3, so the skill's defaults for new runs are
     `gpt-6.3-astra` extracting and `gpt-6.2-sol` checking. Release 9 keeps the models in its own config.

## R217 (2026-12-12, owner): Telegram download in the update prompts

217. **The update dialog and the required-update screen both offer «تحميل من تيليجرام»,** opening the
     channel `https://t.me/thabit_mushaf`, next to the existing website download (which still opens
     `/app`). This extends R128/R129 and R210's updater default.
     Claude's defaults: the channel URL is fixed in the app (no server/config change); the optional
     dialog closes only after a link opens, and on failure stays open with «تعذر فتح الرابط»; the
     required screen stays blocking after either link; web is unchanged (no update prompts there).

## R218–R220 (2026-12-12, owner): tutorial video skill

218. **A tutorial video shows the app version people have now** (the released one), not unreleased code.
219. **A finished video publishes straight away** to /tutorials and @thabit_mushaf, with no owner preview.
220. **The skill writes the Arabic caption cards** from the feature name and a short line about it; the owner
     need not give caption text.
     Claude's defaults: the skill records with its own locked Playwright from the normal signed-out web
     build; the repo's tutorials manifest is resynced to the live one (5 entries).

## R221–R222 (2026-12-12, owner): bottom page slider

221. **The reader gets a bottom page slider with no Settings switch.** It shows and hides with the top
     bar (R29, R166); dragging it counts as using the bar. A bubble shows «صفحة 382 - سورة النمل» while
     dragging, and the page jumps once on release.
222. **The track runs full width just above the page arrows,** dropping nearer the bottom when the
     arrows are off.
     Claude's defaults: page 1 at the right, 604 at the left; Latin digits (R156); the bubble names the
     surah of the page's first ayah; landscape picks single pages and opens the spread holding it; a
     slider jump closes flagged-pages mode (R149); a tap on the track without a drag does nothing; an
     interrupted drag jumps nowhere; bars stay up while dragging and get a fresh 10 s on release.

## R223–R227 (2026-12-12, owner): explaining the mutashabihat

223. **The «المتشابهات» page explains why the wording differs.** A folded «وجه الاختلاف» section sits
     under the top ayah (R184) and opens even when the filter hides the other surahs; the ayah rows stay
     as they are.
224. **Each explanation names its book** («ملاك التأويل: …») inside that section only. This is a narrow
     exception to R185; the ayah rows still show no source.
225. **Each explanation shows two parts, each opening and closing on its own:** the author's own words
     from the book, and a short simple Arabic summary labelled as an AI summary
     («ملخص بالذكاء الاصطناعي»). Each covers only the ayahs that book actually explained.
226. **Explanations go live without review** (status `verified`) right after the independent check,
     for the four imported books and every later one. This extends R215.
227. **New books may be any kind that benefits the dataset,** classical or modern. Claude gives the list
     and the owner picks them one at a time.
     Claude's defaults: explanations are stored per entry with their covered ayahs and survive R212
     merges; the backfill keeps existing entry ids and highlights; the app data schema stays 1 if older
     apps are proven to ignore the new field.

## R228 (2026-12-13, owner): 1.0.16 is a required update

228. **1.0.16 ships as a required update (minimum version 1.0.16).** Phones on 1.0.15 or older cannot
     open the large v10 mutashabihat dataset on Android and fall back to the small built-in list, so they
     must update; no compatibility path is kept for the old app. Web always serves the latest.
     Claude's defaults: no server-side v9 fallback for old apps; the Android fix reads the saved dataset in
     pieces.

## R229 (2026-12-14, owner): look for a new mutashabihat dataset every time the app opens

229. **The app checks for a newer mutashabihat dataset every time it opens** (start and return to the
     app), instead of at most once a day, so new explanations and books show up straight away. Only the
     tiny version file is fetched; the dataset itself downloads only when it is newer. Ships as 1.0.17.
