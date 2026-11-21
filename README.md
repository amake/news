# tt-rss deployment

This directory is the replacement Compose configuration for the legacy
`/root/ttrss-docker-compose` installation on `news`.

## Migration plan

1. Keep the legacy containers stopped and preserve the old Docker volumes.
2. Take one final logical PostgreSQL backup from the legacy PostgreSQL 12
   container, and copy the latest `plugins.local` backup. The existing
   `ttrss-backup-20261114.sql.gz` and matching tar backup are already valid
   rollback inputs.
3. Start this Compose project with a new PostgreSQL 17 volume. Do not mount
   the old PostgreSQL 12 data directory into PostgreSQL 17.
4. Restore the logical dump into the new database, restore `plugins.local`
   into the new app volume, and start `app`/`updater` so tt-rss can apply any
   schema migration.
5. Start `web-nginx`, verify all services and logs, then test login, feeds,
   preferences, plugins, and the reverse-proxied URL.
6. Keep the old volumes and backup files until the new deployment has been
   validated; only then remove the legacy checkout or old volumes.

The private `.env` is intentionally ignored by git. It should retain the
existing database credentials and URL settings; use `.env.example` as the
tracked template. The Compose images and service layout follow the current
tt-rss installation guide, with backups enabled. Image references are pinned
to the digests verified on the server; update them deliberately after reviewing
the upstream release and security advisories.
