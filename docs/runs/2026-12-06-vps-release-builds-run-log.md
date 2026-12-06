# VPS release builds (2026-12-05/06)

Releases now build on the VPS from the pushed commit, so only git pushes leave the laptop.
Setup, limits and layout: `vps-infra/build-release/README.md`.

- APK: `scripts/release_vps.sh --dry-run`, then `scripts/release_vps.sh [--min x.y.z]`.
- Web: `scripts/release_vps.sh web [--dry-run]`.
- After a dropped connection: `ssh vps build-release last`.
- Fallback: laptop build, `scripts/publish_apk.sh` (unchanged) and `scripts/deploy_web.sh`.

## Evidence

- Mushaf pages + index on the VPS match the laptop byte for byte (rsync --checksum, 0 bytes sent); they stay out of git.
- Signed dry run 1.0.2: build 1m11s, memory.peak 1487 MiB, anon peak 696 MiB (cap 3G); package, versionCode 2004,
  size and signer a30efd0a match the laptop build.
- Web dry run: 1m19s, anon peak 1593 MiB.
- Caps: a 4.5 GB three-child job was OOM-killed inside the slice, CPU held at 149%, a 15 s timeout left no
  children, a second run got `busy` (exit 75); 9 containers kept their start times and 56 one-second health
  samples on all PocketBase ports were 200.
- Killing the job (SIGKILL or SIGTERM) mid-build stops the build unit, removes key.properties and frees the lock.
- Review: two rounds plus follow-ups; all findings fixed, none open.
