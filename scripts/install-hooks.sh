#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel)
HOOKS_DIR=".githooks"

if [ ! -d "$REPO_ROOT/$HOOKS_DIR" ]; then
  echo "Error: $HOOKS_DIR not found in repository." >&2
  exit 1
fi

git -C "$REPO_ROOT" config core.hooksPath "$HOOKS_DIR"
echo "Git hooks enabled: core.hooksPath=$HOOKS_DIR"
