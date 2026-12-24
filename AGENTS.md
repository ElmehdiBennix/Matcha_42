# Matcha_42 — Agent & Contributor Rules

42 school Matcha dating app: TypeScript/Express 5 + raw `pg`/SQL backend (`apps/api`), React + Vite frontend (`apps/web`), PostgreSQL, Nginx, Docker Compose.

## Source of truth (in order)

1. `subject/en.subject.pdf` — mandatory project requirements.
2. `SECURITY.md` — mandatory security rules.
3. `Docs/Conventions.md` — coding patterns (repository layer, raw SQL, Haversine, etc.).
4. `AGENTS.md` — operational commands and agent rules (this file).
5. `CONTRIBUTING.md` — human Git/PR workflow.

If documents conflict, flag the conflict instead of silently choosing.

## Layout

- `apps/api` — Express API; ESM TypeScript, strict mode, path aliases `@core/* @modules/* @shared/* @config/* @db/*`.
- `apps/web` — React + Vite + TypeScript SPA; production Nginx edge config in `apps/web/nginx.conf`.
- `infra/postgresql/init.sql` — fresh-volume bootstrap only; real schema changes belong in migrations.
- `scripts/` — shared local/CI automation; `.githooks/` — versioned Git hooks.
- `Docs/` — architecture, conventions, delivery workflow, deployment runbook.

## Commands

Run from the repository root unless noted:

- `make bootstrap` — create local `.env` from `.env.example` and enable hooks.
- `make hooks` — set `core.hooksPath` to `.githooks`.
- `make verify` — full local verification: shell checks, API/web typecheck/lint/test/build, Compose config validation.
- `make up` / `make dev` / `make down` / `make logs SERVICE=backend` — development stack.
- `make install` — install API and web dependencies from lockfiles.
- `pnpm --dir apps/api <script>` and `pnpm --dir apps/web <script>` — `dev`, `build`, `typecheck`, `test`, `lint`, `format`.
- `make secrets-encrypt` / `make secrets-decrypt` / `make secrets-update-keys` — manual sops/age workflow for the development `.env` only; never for production.
- Production deployment uses `docker-compose.prod.yml` with `VERSION=vX.Y.Z` and `/srv/matcha/.env.prod`; see `Docs/Deployment.md`.

## Non-negotiable rules

### Git workflow

See `Docs/Workflow.md` for the end-to-end branch → PR → CI → release → production flow.

- Branch names: `^(feat|fix|docs|style|refactor|test|chore)/[a-z0-9._-]+$`.
- Commit messages: `<type>(<scope>): <description>` where type is one of the above types and description is 1–500 chars; scope is lowercase if present.
- Merges to `master` are squash-only; the PR title must follow the commit-message format.
- Never commit or push directly to `master`; work on a typed branch and open a PR.
- Never use `--no-verify` or bypass hooks/CI. Never force-push shared branches.
- Agents must not create/push release tags or deploy production; maintainers do that after CI is green.
- Versioning is stack-wide via Git tags `vMAJOR.MINOR.PATCH`; do not hand-bump version fields for releases.

### Secrets

- Never commit decrypted `.env` files, `.env.prod`, `secrets/**`, keys, or tokens. Only `.env.example` and the encrypted dev file `.sops.enc/.env.enc` belong in Git.
- `.env` is local development only; `.env.prod` lives on the server with mode 600. Production secrets must move to an orchestrator/secret manager when deployment is automated. CI never receives application secrets.
- Do not print secret values in logs, diffs, commits, or issue text.
- Sops runs manually for the development `.env` only, never from commit hooks; age private keys stay outside Git.

### Code and security

- No ORM: raw SQL only, always parameterized (`$1`); keep SQL in repository/model modules, never routes.
- Use Haversine in SQL for distances (no PostGIS). Use `array_agg` when collapsing joins.
- Validate all mutating requests with Zod; return `400` before touching the database.
- Passwords: Argon2id. Sessions: JWT in `HttpOnly`, `Secure`, `SameSite=Strict` cookies; add CSRF protection for cookie auth.
- No `dangerouslySetInnerHTML`; sanitize user-generated text server-side; configure Helmet/CSP.
- Uploads: check extension and magic bytes, rename to UUID, enforce limits.
- Use UUID v4 identifiers; never leak stack traces to clients in production.
- Follow `Docs/Conventions.md` and `SECURITY.md` for all feature work.

### No slop

- Make the smallest complete change that fits existing patterns; do not reformat unrelated files.
- No placeholder modules, empty handlers, fake tests, unused dependencies, commented-out code, or speculative abstractions.
- Bug fixes include a regression test; behavior changes include tests.
- Tests live in `apps/api/test` and `apps/web/test` (unit/integration); add cross-stack e2e tests separately when needed.
- Do not invent APIs, migrations, environment variables, or library behavior. Check the code/docs or ask.
- Keep `AGENTS.md` accurate; update it when commands/layout change.

## Definition of Done

- Branch and commit/PR title follow the conventions.
- Relevant tests added/updated and passing; typecheck, lint, build pass.
- `make verify` passes (or the exact failing commands are reported).
- Compose/dev stack still starts and `/api/health` responds when affected.
- No secrets staged; `git diff` contains only intended changes.
- Report the exact commands actually run and their results; never claim verification that was not executed.
