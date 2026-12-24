# Contributing

The short operational rules for agents and humans live in [AGENTS.md](AGENTS.md). Mandatory security rules are in [SECURITY.md](SECURITY.md), and coding patterns are in [Docs/Conventions.md](Docs/Conventions.md). The end-to-end branch, CI, release, and deployment flow is documented in [Docs/Workflow.md](Docs/Workflow.md).

## Local setup

```bash
make bootstrap    # creates .env from .env.example, installs Git hooks
make install      # installs API and web dependencies
make up           # builds and starts the development stack
make verify       # runs checks equivalent to CI
```

Development endpoints:

- Proxy: `http://localhost:8080` (HTTPS on `https://localhost:4433`, self-signed)
- Frontend dev server: `http://localhost:5173`
- API: `http://localhost:3000`
- PostgreSQL: `localhost:5432`

## Contribution flow

1. Start from an up-to-date `master` and create a typed branch (`feat/`, `fix/`, `docs/`, `style/`, `refactor/`, `test/`, `chore/`).
2. Commit with Conventional Commit subjects: `<type>(<scope>): <description>`.
3. Run `make verify` before pushing.
4. Push the branch, open a PR using the template, and wait for all required CI checks.
5. Maintainers squash-merge when green. Do not push directly to `master`.

Version tags (`vMAJOR.MINOR.PATCH`) are created by maintainers on `master` after CI passes and trigger the release workflow; see [Docs/Workflow.md](Docs/Workflow.md) and [Docs/Deployment.md](Docs/Deployment.md).

## Rules of thumb

- Do not add ORM, unparameterized SQL, or SQL in route handlers.
- Add tests with fixes/behavior changes; no placeholder tests.
- Never commit `.env*` (except `.env.example`), `secrets/**`, or decrypted sops files.
- Report exact verification commands in the PR; see the PR template.
- Use the documented Make/pnpm targets rather than inventing build commands.
