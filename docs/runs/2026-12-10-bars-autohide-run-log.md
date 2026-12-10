# bars-autohide run log

mode codex-only · route routine (reader UI only, no sync/auth/storage) · writer gpt-6.1-sol high · pre-check gpt-6-astra medium · reviewers gpt-6-astra medium + gpt-6.1-sol medium · gate Opus medium 657dc5c..45e7b77

base 657dc5c · dirty at start: none

## Step 1 (done)

Problem: top bar + phone bars (R29) stay shown until another empty-space tap; owner wants auto-hide, and taps on words with no action to toggle the bars.

Surfaces: `_barsVisible`/`_toggleBars`/`_setBars` app/lib/main.dart; empty-tap viewport onTapUp; strip 'toolbar-top-bar'; ⋮ popup; awaited routes (Settings, nav, search, wird, quick jump, mark box); UpdateGate dialog; `_stripOpen`; flagged padding. `_tapWord` no-op set.

Proof: widget tests with fake time; Android emulator proof (expiry, grey-word toggle, Settings return, bar restart, flagged moving swipe).

Sessions: Astra analysis/pre-check/review 01a25e8e · writer Sol high 01a25ea0 · reviewer Sol medium 01a25ec3.

## Step 2 rulings (done)

R166 10 s, only bar interaction restarts, strip button same as tap, no switch. R167 no-action word taps toggle bars. R168 no double-tap guard. Claude's defaults (in R166): no hide while covered; fresh 10 s on return (pop initiation); all platforms. Commit c4dda6e; R167 wording tightened at close.

## Step 3 pre-check (done)

Astra: 8 items (UpdateGate dialog, held bar press, pop timing, late rearm after dispose, marks precedence, flagged gesture reflow, negative-reset tests, browser-safe test file). Writer accepted all.

## Step 4 implement (done) 657dc5c..498c004

analyze exit 0 · flutter test 422 passed · Chrome synthetic 26 passed (asset-backed Chrome setup timed out, exit 124) · Android proof exit 0 (docs/runs/shots/bars-android.log). Not run: Boox.

## Step 5 review r1 (done, cross-verified)

Kept: M1 keyboard activation unproven; M2 no real nested flow / Android bar restart; M3 flagged mid-swipe; M4 native race on outstanding platform call; L1 negative-reset tests; L2 stale marks_test title.
Disputed: (Astra) pop-initiation return timing — Sol rejected; (Sol) black word with pending mark add re-greys instead of toggling — Astra rejected.

## Step 7 fix (done) 498c004..45e7b77

analyze exit 0 · flutter test 433 passed · Chrome 37 passed · Android exit 0 (bars-r1-android.log, restart + moving swipe to page 2). r2 (both reviewers): all fixes landed, no regression; open: Settings→Account nested flow untested (coverage only).

## Step 8 gate (done)

gate Opus medium 657dc5c..45e7b77 · read main.dart diff (-w): route `isCurrent` covers popup/routes/dialogs; timer guarded by mounted/lifecycle/route/strip; `_tapWord` precedence unchanged. Re-ran bars_autohide + marks + reader_chrome: 68 passed, exit 0.
Disputed outcomes: pop timing → dropped (Claude's default). Pending-mark black word → dropped (word keeps its re-grey action; R167 wording tightened). Settings→Account test gap → dropped (coverage is route-generic via isCurrent, same path as tested quick-jump dropdown).

next action: none. Not observed: Boox.
