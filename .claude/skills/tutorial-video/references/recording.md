# Record a tutorial

Capture the live signed-out reader at `https://mushaf.ahmadjz.tech/`. The recorder
uses a fresh Chromium context with service workers blocked, fetches the live
responses over HTTPS and allows GET and HEAD requests. It reads `version.json`
before and after capture and stops if the release changes. The run template has
no URL or commit override. After the reader data loads, the recorder checks
that Settings shows the signed-out account status and returns to the reader
before running setup gestures. Chromium can use an HTTPS proxy through the
standard `HTTPS_PROXY` environment variable.

Node, npm, Playwright Chromium, FFmpeg and FFprobe are required. The runner copies
the package and lock into the ignored run before `npm ci`. If Chromium for that
lock is missing after installation, run `npx --no-install playwright install chromium`
from the ignored run's `recorder/` directory, then record into a fresh output directory.

Use a short Arabic title with no surrounding whitespace, an Arabic description
and caption cards containing Arabic letters. Use Latin digits. Frame
one feature with a starting state, enough time to read before each gesture and
a short hold on the result. Take CSS coordinates from the 430 × 932 view.
Scene `actions` and pre-capture `setup` both accept `tap`, `long-press` and `drag`.
A `drag` starts at `x`, `y`, moves to `toX`, `toY` and holds there for 1.2 seconds
before release so the slider preview stays visible.
Each action has a distinct marker. Use a scene check to save an unobstructed
`region` and later require it to `match` via `matches` or change via `differsFrom`.
Keep the region off the caption overlay and use the same coordinates for each
comparison. Inspect the resulting card placement and reader state in the video.

`record.json` in the output records the signed-out release, screen checks, video
stream and SHA-256. The expected MP4 is 860 × 1864 H.264, yuv420p, 30 fps, silent
and faststart. For implementation proof record an existing feature locally and
keep the sample and up to two representative downscaled previews under ignored
`docs/runs/shots/`.
