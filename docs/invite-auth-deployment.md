# Open account deployment (1.0.10)

Only run after the closing gate approves the reviewed commit. The writer makes no VPS changes.
Only `pocketbase-mushaf`, its migration watcher and its directories are in scope. The old owner
ID environment setting may stay; sign-up no longer reads it. Release without `--min`.

1. Run `scripts/deploy_open_signup.sh --after-gate`. A read-only SQLite preflight refuses ANY invite
   record, including expired and used records, before upload or replacement. Do not delete records
   to bypass this check: get an owner ruling. No rollback migration is provided.
2. The script uploads and checks hashes outside watched directories. It stops this project's
   `pocketbase-mushaf-migrations.path` and pending `.service`, then stops `pocketbase-mushaf`.
   It rechecks invite count while stopped, closing the preflight race, and copies hooks, migrations
   and the stopped `pb_data` into the printed stage/backup directory. This is a short auth outage.
3. All three hooks are installed while stopped, then the migration last. Only then is the container
   started. Journal count, absent invites collection, users rules, hashes and health must pass
   before restarting the watcher. No intermediate hook/rule combination serves requests.
4. If any stage fails after stopping, the script leaves this container stopped and the watcher off,
   with recovery instructions and backup path. Before the new journal entry, restore the saved
   hooks/migrations only, inspect the schema, then start the old container/watcher. Once journaled,
   recover with a forward fix. Never restore an old whole database over new sign-ups.
5. Prove signup with no code and no owner configuration; malformed legacy code is ignored;
   both unverified accounts can log in, sync their own five action collections, and fetch private
   assets; cross-user reads/writes, self-set verified, raw users create/delete and anonymous,
   malformed, expired or superuser asset access remain refused. The compatibility capability
   endpoint returns `{canInvite:false}` for users only; the invites POST is gone.
6. Confirm SMTP/appURL and all rate limits other than the invites limit are preserved, real mail
   arrives, verification is optional, reset works, and Settings refreshes confirmed status.
   Log only proof record IDs and token purposes, never credential/token values; remove dedicated
   proof accounts through the superuser tunnel, preserving production users and data.
7. Claude runs the existing release process for 1.0.10+12 (APK and web), without `--min`, after the
   gate. The writer must not run `scripts/release_vps.sh`, which pushes. Verify the persistent
   signup notice, Settings confirmation action, R83 binding and signed-out private-asset denial.
