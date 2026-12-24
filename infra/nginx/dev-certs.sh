#!/bin/sh
set -eu

mkdir -p /etc/nginx/certs
if [ ! -s /etc/nginx/certs/dev.crt ] || [ ! -s /etc/nginx/certs/dev.key ]; then
  echo "Generating self-signed development certificates..."
  openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
    -keyout /etc/nginx/certs/dev.key \
    -out /etc/nginx/certs/dev.crt \
    -subj "/CN=localhost" >/dev/null 2>&1
fi
