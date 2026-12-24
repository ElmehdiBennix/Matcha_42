#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$REPO_ROOT"

ENC_DIR="./.sops.enc"
ENV_FILE="./.env.prod"
ENC_FILE="$ENC_DIR/.env.prod.enc"

usage() {
  echo "Usage: $0 {encrypt|decrypt|update-keys}" >&2
}

if ! command -v sops >/dev/null 2>&1; then
  echo "Error: sops is required but not installed." >&2
  exit 1
fi

case "${1:-}" in
  encrypt)
    if [ ! -s "$ENV_FILE" ]; then
      echo "Error: $ENV_FILE is missing or empty; nothing to encrypt." >&2
      exit 1
    fi
    mkdir -p "$ENC_DIR"
    sops --encrypt --input-type dotenv --output-type dotenv "$ENV_FILE" > "$ENC_FILE"
    echo "$ENV_FILE -> $ENC_FILE"
    ;;
  decrypt)
    if [ ! -f "$ENC_FILE" ]; then
      echo "Error: $ENC_FILE does not exist." >&2
      exit 1
    fi
    if [ -e "$ENV_FILE" ]; then
      echo "Error: refusing to overwrite existing $ENV_FILE; move it first." >&2
      exit 1
    fi
    umask 077
    sops --decrypt --input-type dotenv --output-type dotenv "$ENC_FILE" > "$ENV_FILE"
    echo "$ENC_FILE -> $ENV_FILE"
    ;;
  update-keys)
    if [ ! -f "$ENC_FILE" ]; then
      echo "Error: $ENC_FILE does not exist." >&2
      exit 1
    fi
    sops updatekeys "$ENC_FILE"
    ;;
  *)
    usage
    exit 1
    ;;
esac
