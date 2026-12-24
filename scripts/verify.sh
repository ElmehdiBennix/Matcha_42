#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$REPO_ROOT"

run_step() {
  echo "==> $*"
  "$@"
}

if command -v shellcheck >/dev/null 2>&1; then
  mapfile -t shell_files < <(find scripts .githooks -type f \( -name '*.sh' -o -path '.githooks/*' \) | sort)
  run_step shellcheck "${shell_files[@]}"
else
  echo "==> shellcheck not installed; skipping shellcheck (CI enforces it)."
fi

run_step bash -n scripts/bootstrap.sh scripts/sops.sh scripts/install-hooks.sh scripts/verify.sh \
  scripts/git/validate-branch.sh scripts/git/validate-commit-msg.sh scripts/git/check-secrets.sh \
  .githooks/pre-commit .githooks/commit-msg .githooks/pre-push

run_step pnpm --dir apps/api run typecheck
run_step pnpm --dir apps/api run test
run_step pnpm --dir apps/api run lint
run_step pnpm --dir apps/api run build

run_step pnpm --dir apps/web run typecheck
run_step pnpm --dir apps/web run test
run_step pnpm --dir apps/web run lint
run_step pnpm --dir apps/web run build

run_step env VERSION=0.0.0 APP_ENV_FILE=./.env.example docker compose --env-file .env.example -f docker-compose.yml config -q
run_step env VERSION=0.0.0 APP_ENV_FILE=./.env.example docker compose --env-file .env.example -f docker-compose.prod.yml config -q
