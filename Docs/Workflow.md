# Git & Delivery Workflow

How code moves from a local branch to production. Mandatory security rules live in [SECURITY.md](../SECURITY.md), coding rules in [Docs/Conventions.md](Conventions.md), agent rules in [AGENTS.md](../AGENTS.md), and production operations in [Docs/Deployment.md](Deployment.md).

## Branch model

Development is trunk-based on `master`. `master` is protected and must always be releasable.

- Never commit or push directly to `master`.
- Use short-lived branches named `^(feat|fix|docs|style|refactor|test|chore)/[a-z0-9._-]+$`.
- Open a pull request for every change; merges to `master` are squash-only.
- Do not force-push shared branches or bypass hooks/CI (`--no-verify` is forbidden).

| Branch type | Use |
|---|---|
| `feat/<name>` | New user-facing feature or behavior |
| `fix/<name>` | Bug fix with a regression test |
| `docs/<name>` | Documentation only |
| `style/<name>` | Formatting without behavior change |
| `refactor/<name>` | Behavior-preserving code change |
| `test/<name>` | Test-only change |
| `chore/<name>` | Tooling, CI, dependencies, repository maintenance |

Local commit messages and PR titles must follow `<type>(<scope>): <description>` (scope optional, type from the table above). Because `master` uses squash merges, the **PR title** becomes the commit on `master` and is validated by CI.

## Code lifecycle

```text
local branch
  │  make verify + Git hooks
  ▼
push branch ──► open PR to master
                  │
                  ▼
            CI jobs: policy · secrets · api · web · infra
                  │  all required checks green + review approval
                  ▼
            squash merge into master
                  │  CI runs on master
                  ▼
            maintainer creates tag vMAJOR.MINOR.PATCH on master
                  │
                  ▼
            Release workflow builds/pushes GHCR images
            (ghcr.io/elmehdibennix/matcha-{api,web}:vX.Y.Z)
                  │
                  ▼
            deploy to /srv/matcha using the exact image tag
            (manual runbook now; GitHub Environment production when deploy workflow exists)
                  │
                  ▼
            post-deploy health/smoke checks; rollback to previous tag if needed
```

## Stage gates

1. **Local**
   - `make bootstrap` sets up `.env`, dependencies, and Git hooks in `.githooks/`.
   - Git hooks: `pre-commit` scans staged files for secrets, `commit-msg` validates the commit subject, `pre-push` validates pushed branch names only (release tags are validated by the release workflow).
   - `make verify` runs the full local gate: ShellCheck (when installed), bash syntax, API/web typecheck/lint/test/build, and dev/prod Compose config validation.
2. **Pull request**
   - `policy` validates the branch name and PR title.
   - `secrets` runs gitleaks.
   - `api` and `web` install from frozen lockfiles and run typecheck, lint, tests, and production builds.
   - `infra` runs ShellCheck/bash syntax, validates both Compose files, and builds production Docker targets for API and web.
   - All five jobs are required checks. Squash merge only.
3. **Merge to `master`**
   - CI runs again on the merged commit. `master` stays deployable.
   - Head branches are deleted after merge.
4. **Release**
   - Versioning is stack-wide through Git tags `vMAJOR.MINOR.PATCH` on `master`; do not hand-bump package versions.
   - Maintainers create tags after green CI. Agents must not create/push release tags.
   - `.github/workflows/release.yml` validates the tag is semver on `master` and publishes immutable `vX.Y.Z` and `sha-<short>` images to GHCR. Production never uses `latest`.
5. **Production**
   - Deploy the exact release tag using `/srv/matcha/.env.prod`, `/srv/matcha/certs/`, and `docker-compose.prod.yml`; see [Docs/Deployment.md](Deployment.md).
   - Back up the database before schema-changing deploys; run migrations only once a real migration runner exists.
   - The SSH deploy workflow is intentionally not added until the target server is confirmed. It will use a GitHub Environment `production` with required reviewers and only deploy credentials in Actions secrets.

## Hotfixes

Create `fix/<name>` from an up-to-date `master`, add a regression test, run `make verify`, and open a PR through the same gates. After squash merge, tag the next patch release (`vX.Y.(Z+1)`) and deploy it. If needed, roll back to the previous image tag first; restore the pre-deploy database backup when a destructive migration was applied.

## GitHub settings checklist (maintainers)

- Protect `master`: require pull requests, require checks `policy`, `secrets`, `api`, `web`, and `infra`, allow squash merges only, delete head branches, block direct pushes and force pushes.
- Add a tag ruleset protecting `v*` tags (restrict updates/deletions; only maintainers create tags).
- Enable GitHub secret scanning and push protection when available.
- Create a `production` environment with required reviewer(s) before enabling automated deployment; deploy credentials belong there, never application secrets.
