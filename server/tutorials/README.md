# Tutorials

`manifest.json` is the source list; its array order is the display order. Each entry has
`file`, `title` and `description`. Use short Arabic فصحى text and Latin digits. Filenames
must be lowercase Latin letters/digits/hyphens ending in `.mp4`. Do not commit recordings.

After the closing gate, provision on the VPS once:

```sh
ssh vps sudo bash -s -- --after-gate < scripts/provision_tutorials.sh
```

Deploy `server/pb_hooks/tutorials.js`, `tutorials.pb.js` and the changed `app_config.js`
separately, using the existing staged hook deployment procedure and restarting only
`pocketbase-mushaf` if required. No migration, Caddy or compose change is needed.

For normal publication, follow the
[tutorial-video skill](../../.claude/skills/tutorial-video/SKILL.md). Its runner
snapshots the deployed manifest and uses its SHA-256 with the publisher.
The publisher holds its lock while checking the live snapshot and preserving all
existing entries in order. It verifies existing files in place, checks uploaded
bytes and switches the manifest last. Give each new recording a fresh filename.

The server directory is `/srv/mushaf.ahmadjz.tech/web/tutorials`, mounted at
`/pb/web/tutorials`, outside the web build's replaced `public` and `private`
directories. No app build or hook restart is needed to append a video.

Run the publisher against an existing temporary directory for local proof.

```sh
bash scripts/publish_tutorials.sh candidate.json recordings/ --local /absolute/path/tutorials
```
