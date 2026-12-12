# Web opens on the mushaf: analysis

Ask (verbatim): "let's make web similar to mobile app / we open directly mushaf / not on login page"

Scope: the Flutter web build at mushaf.ahmadjz.tech and the PocketBase hook serving its assets. One feature.
Excluded: offline web/caching (R86), a separate guest profile or a sign-out wipe, any Android change.

## Baseline

- Repo `/home/ahmadjz/Documents/Quran`, branch `main`, base `1bad3f0a8f444d4b8737da48fb9379766a31bbde`
  (ledger commit `a7b6773` on top).
- Dirty files that are not part of this feature: `.claude/skills/quran-quick/SKILL.md`,
  `.claude/skills/quran-quick/references/modes.md`, `.claude/skills/quran-quick/references/analyse.md`, `pic/`.

## Analysts

- Astra · gpt-6-astra medium · thread `01a2697c-2859-78b0-9b27-5c03d87c7ce1`
- Sol · gpt-6.1-sol medium · thread `01a2697e-8b89-7ca3-9167-9ea2dffccb6f`
- Claude Opus medium verified the cited lines. Session id unknown.

## Verified findings

- Client gate: `app/lib/main.dart:78` puts `WebShell` in front of the reader on web. `app/lib/web_shell.dart:130`
  shows `AccountScreen` when there is no token. `:62-103` requires the session cookie before `_loadReader`, and
  `_loadReader` returns early without a token. `:43-50` pops and drops the reader on sign-out.
- Server gate: `server/pb_hooks/web.pb.js:19-28` returns 401 for `/assets/assets/*` unless the
  `mushaf_session` cookie holds a valid `users` token. The shell route (`:4-16`) refuses `assets/assets`,
  so the private dir is reachable only through that route. Caddy only proxies, so no Caddy change is needed.
- Local store: `main.dart:52-55` opens the web SQLite `reveals.db` (IndexedDB) before any auth, so guest
  edits already persist.
- First sign-in: `app/lib/sync.dart:404-422` binds an unowned store to the account, resets cursors and
  syncs, pushing pending actions first. Sign-out (`:425-429`) clears only the token, and `owner` stays
  bound (R83).
- Tests that enforce the old behaviour and must change: `app/test/web_shell_test.dart:57` and `:106`;
  `tests/test_pocketbase_rules.py:252-286` (anonymous asset denial); `tests/test_mutashabihat.py:75`
  (asserts 401). Keep the traversal-protection and account-isolation tests.

## Disputed or rejected

None. The analysts agreed. The claim that a Caddy change is needed is rejected: Caddy only proxies.

## Uncertainties and disconfirming checks

- The deployed hook was not checked live: Sol's anonymous request timed out with HTTP 000. Check it
  after deploy with a cookie-less request for a page JSON and a font.
- Guest persistence across a refresh and a browser restart, and guest-plus-existing-account merge
  convergence, are unproved in a real browser.
- Behaviour with several open tabs is unproved (the IndexedDB adapter is not cross-tab safe on fallback).

## Rulings

- R213: the web opens on the mushaf; anonymous reading; the VPS serves the assets signed out.
  Replaces parts of R56, R87, R88 and R188.
- R214: sign-out on the web keeps the local data and the account binding, like the phone.
- Claude defaults (recorded under R214): keep `private, no-store`, keep the session endpoints for one
  release, and keep the APK link in the ⋮ menu.

## Plan sketch

1. Web: open the reader without auth. Either drop `WebShell` for web or reduce it to load + error/retry
   with no token or cookie dependency. The reader stays open across sign-in and sign-out. The client
   stops calling the cookie endpoints.
2. Server: `web.pb.js` `/assets/assets/*` serves the private dir without a token, keeping `no-store`
   and path normalisation. The `/api/mushaf/session` routes stay for one release.
3. Tests, red first: the web shell opens the reader signed out and keeps it on sign-out; the PocketBase
   tests expect anonymous assets 200, traversal still blocked, and user records still private; update
   the mutashabihat 401 test.
4. Deploy the server hook before the web bundle (`scripts/deploy_web.sh`).

Route: sensitive. It changes the PocketBase access boundary, and the sign-in/sign-out flow touches sync
of reveals.
Size: about 5-8 files (web_shell, main, web.pb.js, Flutter and PocketBase tests, possibly a browser
proof). No schema, sync-protocol, Caddy or Android change.

## Acceptance proofs

- A fresh browser with no cookies opens the mushaf directly. Page turns, distant pages, search and
  mutashabihat load. A load failure shows retry.
- Guest words, marks and bookmarks survive a refresh. No sync writes happen before sign-in.
- First sign-in keeps the guest changes and the existing account data. Sign-out keeps the reader and
  the data. Account B is refused after A.
- Anonymous requests cannot read or write user records, and traversal stays blocked.
- `flutter analyze`, `flutter test` and the PocketBase rule tests pass. Production web build proof on
  the VPS. Android unchanged.

## Delivery

Mode: codex-only (owner confirmed). Next: `/quran-quick --codex-only --from-analysis
docs/runs/2026-12-12-web-open-mushaf-analysis.md web opens on the mushaf`, here (owner confirmed).
