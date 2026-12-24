#!/usr/bin/env bash
set -euo pipefail

branch="${1:-}"
if [ -z "$branch" ]; then
  echo "Usage: $0 <branch-name>" >&2
  exit 2
fi

pattern='^(feat|fix|docs|style|refactor|test|chore)/[a-z0-9._-]+$'
if [[ ! "$branch" =~ $pattern ]]; then
  echo "Invalid branch name: '$branch'" >&2
  echo "Expected: (feat|fix|docs|style|refactor|test|chore)/<lowercase-name>" >&2
  exit 1
fi
