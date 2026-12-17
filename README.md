# tt-rss

This directory contains a Docker Compose deployment of
[tt-rss](https://tt-rss.org/). It runs PostgreSQL, the tt-rss application and
updater, an nginx frontend, and a weekly backup service.

## Requirements

- Docker Engine
- Docker Compose v2
- A reverse proxy or a directly accessible HTTP port

The images are pinned to immutable registry digests. Review upstream releases
and security advisories before changing those references.

## Configuration

Copy the example environment file and edit it:

```sh
cp .env.example .env
chmod 600 .env
```

Set a strong private value for `TTRSS_DB_PASS`. Configure
`TTRSS_SELF_URL_PATH` to the complete URL at which tt-rss is served, and set
`HTTP_PORT` to the local address and port exposed by the frontend.

The app is configured to use `TTRSS_SELF_URL_PATH` when generating links, rather
than deriving its URL from request headers. The frontend receives no `.env`
variables, and its container masks the local plugin's `.git` metadata.

Additional tt-rss settings may be supplied in `.env` using `TTRSS_*`
variables. Local PHP configuration snippets can be placed in `config.d/`.

## Running

Start the deployment:

```sh
docker compose up -d
```

Check service status and logs:

```sh
docker compose ps
docker compose logs -f app
```

The application is served under `/tt-rss/` by default. When using a reverse
proxy, forward the original `Host`, client address, and `X-Forwarded-Proto`
headers.

## Backups

The `backups` service creates weekly database and local-plugin backups in the
`backups` Docker volume. To create one immediately:

```sh
docker compose exec backups /etc/periodic/weekly/backup
```

From the local repository, `make backup` creates a backup and downloads it to
`~/Downloads/tt-rss/`. See [RUNBOOK.md](RUNBOOK.md) for VM administration and
recovery procedures. Periodically test restoring a backup into a separate
environment.

## Updating

Image references are intentionally pinned. To update, review the new tt-rss,
nginx, and PostgreSQL images, replace their digests in
`docker-compose.yml`, then run:

```sh
docker compose pull
docker compose up -d
```

Review the service logs after each update. If tt-rss reports a database schema
upgrade, follow its instructions before resuming normal use.
