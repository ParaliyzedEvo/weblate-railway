# weblate-railway

Deployment image for [Weblate](https://weblate.org/) on [Railway](https://railway.com).

`FROM weblate/weblate:latest` plus a single launcher shim. Upstream's image runs as
UID 1000 and never takes ownership of `/app/data`, while Railway attaches volumes
root-owned — so the stock image exits at boot with *The /app/data volume is not
writable*. `start-railway` replaces the binary the image's `ENTRYPOINT` names: it
chowns `/app/data` and `/app/cache` as root, then drops back to UID 1000 with
`setpriv` before exec'ing upstream's own `start` script. nginx, granian and every
Celery worker still run unprivileged.

Nothing else is patched and no version is pinned, so each deploy picks up the current
Weblate release.

## Runtime expectations

| | |
|---|---|
| Port | `8080` (the image's built-in nginx) |
| Volume | `/app/data` — VCS checkouts, uploaded media, the generated Django secret |
| Health check | `/healthz/` — anonymous, exempt from the HTTPS redirect |
| Database | PostgreSQL 12+ (`POSTGRES_*`) |
| Cache, queue, sessions | Redis (`REDIS_*`) |

`/app/cache` stays on the container's ephemeral layer on purpose: it holds only
collected static files and the avatar cache, both regenerated on every start.

Configuration is upstream's — see the
[Docker install documentation](https://docs.weblate.org/en/latest/admin/install/docker.html).
