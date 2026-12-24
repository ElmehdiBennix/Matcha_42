# Deployment

Production runs the Compose stack on a server using prebuilt images from GHCR (`.github/workflows/release.yml`). The deploy workflow is added once the target server/domain is confirmed; this runbook documents the intended procedure.

## Server layout

```text
/srv/matcha/
  docker-compose.prod.yml
  .env.prod                 # mode 600, never committed
  certs/                    # fullchain.pem, privkey.pem (bind-mounted into the web Nginx edge)
  backups/                  # database dumps before deployments
```

- Deploy user must be able to run `docker compose`; protect SSH access and the Docker socket.
- TLS certificates must exist on the server at `/srv/matcha/certs/fullchain.pem` and `/srv/matcha/certs/privkey.pem` before nginx starts (override `CERTS_DIR` if stored elsewhere).
- Do not place `.env.prod` in Git or pass secrets on command lines that are logged.
- Development env only: `make secrets-encrypt` encrypts local `.env` to `.sops.enc/.env.enc` (see [CONTRIBUTING.md](../CONTRIBUTING.md)). Production `.env.prod` is never encrypted into this repository.

## Release

1. Merge changes to `master` with green CI.
2. Maintainer creates and pushes a tag:

```bash
git tag -a v0.1.0 -m "chore(release): v0.1.0"
git push origin v0.1.0
```

3. `.github/workflows/release.yml` verifies the tag is semver on `master`, builds `ghcr.io/elmehdibennix/matcha-{api,web}` for `linux/amd64`, and pushes immutable tags `v0.1.0` and `sha-<short>`. Production never deploys `latest`.

## Manual deploy (until the deploy workflow is added)

On the server, as the deploy user from `/srv/matcha`:

```bash
export VERSION=v0.1.0

# 1. Back up the database before changing code/schema
docker compose --env-file .env.prod -f docker-compose.prod.yml exec -T database \
  sh -c 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' > "backups/pre-${VERSION}-$(date -u +%Y%m%dT%H%M%SZ).sql"

# 2. Pull the exact release images
docker compose --env-file .env.prod -f docker-compose.prod.yml pull

# 3. Run migrations when the app has a migration runner (do not skip once schema changes exist)
# docker compose --env-file .env.prod -f docker-compose.prod.yml run --rm backend <migration-command>

# 4. Roll services with health checks
docker compose --env-file .env.prod -f docker-compose.prod.yml up -d --remove-orphans

# 5. Smoke test
curl -fsS -k https://127.0.0.1/api/health
curl -fsS -k -o /dev/null -w '%{http_code}\n' https://127.0.0.1/
```

## Rollback

Re-run the deploy commands with the previous `VERSION` tag after confirming the corresponding image exists. If a migration was destructive, restore the pre-deploy backup before bringing the old version up. Database snapshots live in `/srv/matcha/backups/`.

## Secrets

- Application secrets: `/srv/matcha/.env.prod` (mode 600), referenced by `docker-compose.prod.yml` and Compose interpolation.
- Move production secrets to Docker/Compose secrets or an orchestrator secret manager when deployment is automated. Sops/age is kept for the development `.env` only and must not be used for `.env.prod`.
- Deploy credentials (when the workflow is added): GitHub Environment `production` secrets for host/user/SSH key and required reviewer protection.
- CI never receives application secrets.
