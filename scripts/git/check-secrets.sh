#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "Error: not inside a Git work tree." >&2
  exit 2
}
cd "$REPO_ROOT"

mapfile -d '' -t staged_files < <(git diff --cached --name-only --diff-filter=ACMR -z)
if [ "${#staged_files[@]}" -eq 0 ]; then
  exit 0
fi

forbidden=()
for file in "${staged_files[@]}"; do
  base=$(basename "$file")
  case "$base" in
    .env.example)
      continue
      ;;
    .env | .env.*)
      forbidden+=("$file")
      continue
      ;;
  esac

  case "$file" in
    secrets/* | */secrets/*)
      forbidden+=("$file")
      ;;
  esac
done

if [ "${#forbidden[@]}" -gt 0 ]; then
  echo "Error: refusing to stage sensitive files:" >&2
  printf '  %s\n' "${forbidden[@]}" >&2
  echo "Use .env.example for documented, non-secret defaults." >&2
  exit 1
fi

if command -v gitleaks >/dev/null 2>&1; then
  if ! gitleaks protect --staged --redact --no-banner; then
    echo "Error: gitleaks detected a potential secret in staged changes." >&2
    exit 1
  fi
else
  echo "gitleaks is not installed; using fallback secret-pattern scan on staged additions." >&2
  pattern="(password|secret|api[_-]?key|token|credentials?)[[:space:]]*[:=][[:space:]]*[\"']?[A-Za-z0-9_+/=-]{8,}"
  if git diff --cached --no-color -U0 --diff-filter=ACMR -- . \
    ':(exclude).env.example' ':(exclude)**/.env.example' |
    grep -E '^\+[^+]' | grep -Ei "$pattern" >/dev/null; then
    echo "Error: possible secret detected in staged changes; install gitleaks and inspect the diff." >&2
    exit 1
  fi
fi
