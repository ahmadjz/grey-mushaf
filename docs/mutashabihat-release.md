# Mutashabihat release assets

Release 1 is the exact CC0 dataset artifact from `ahmadjz/quran-mutashabihat`.
Import an explicitly built release (never regenerate its JSON in the app repo):

```sh
python3 scripts/bundle_index.py
python3 scripts/mutashabihat_assets.py import-release ../quran-mutashabihat/dist
python3 scripts/mutashabihat_assets.py check app/assets
```

`cells.json` contains all 6,236 ayahs, with original QUL cell keys, including
multi-token cells. It is generated private text, gitignored like the existing
index assets. Only the CC0 release and its manifest are committed.

## VPS provisioning — pending gate

No VPS changes have been made. The read-only inspection of
`/usr/local/lib/build-release/build-app.sh` confirms `prepare` copies
`$HOME/inputs/$repo/` after checkout; builds do not run `bundle_index.py`.
The following commands are prepared for execution only after the closing gate.
`INPUTS` must be the builder's existing `inputs/$repo` directory for the Quran
prepare job, not the serving directory or a database directory.

```sh
# Locally, stage only the new ignored text for the existing input tree:
mkdir -p docs/runs/shots/mutashabihat-provision
python3 scripts/mutashabihat_assets.py provision docs/runs/shots/mutashabihat-provision
# After gate, set INPUTS to the existing builder inputs directory for this repo.
# Copy just the new file, retaining every existing input:
scp docs/runs/shots/mutashabihat-provision/app/assets/index/cells.json "vps:$INPUTS/app/assets/index/cells.json"
# Run the release with the same absolute directory:
VPS_QURAN_INPUTS="$INPUTS" scripts/release_vps.sh
```

For builds started outside release_vps.sh, after the gate add this line in build-app.sh's `quran` and
`quran-web` case branches, where the working directory is `app/`:

```sh
python3 ../scripts/mutashabihat_assets.py check assets
```

After the APK build, before publication:

```sh
python3 ../scripts/mutashabihat_assets.py check-apk build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

After the web build, before splitting public/private files:

```sh
python3 ../scripts/mutashabihat_assets.py check-web build/web
```

Both built checks compare exact included bytes against the checked input assets.
A missing cells asset fails before publication. `release_vps.sh` validates the
local set, then reads the explicit `VPS_QURAN_INPUTS` tree over SSH before push or
build. Both private index files must match the validated local bytes; any CC0
release overlay must also match (otherwise those files come from the commit).
Missing, stale or corrupt inputs refuse the release. The preflight writes nothing
on the VPS. Direct remote build calls still need the build-app.sh guard above.

Native offline first launch uses the bundled release. Web proofs require an
authenticated cookie session; private assets remain authenticated and no-store.
The dataset download itself is public and does not change web authentication.
