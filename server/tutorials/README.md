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

Then publish from the laptop:

```sh
bash scripts/publish_tutorials.sh server/tutorials/manifest.json "$HOME/Videos"
```

The helper uploads only listed files, verifies SHA-256, preserves existing filenames,
and atomically replaces the server list last. Rerun an interrupted upload to resume.
Use a new filename when replacing a recording; old files are retained. The server
directory is `/srv/mushaf.ahmadjz.tech/web/tutorials`, mounted at `/pb/web/tutorials`,
outside the web build's replaced `public`/`private` directories.

For a local proof, create a directory and append `--local /absolute/path/tutorials`.
This mode never invokes SSH. No app build or hook restart is needed to add a video.
