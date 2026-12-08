#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

COMPOSE="docker compose -f backend/docker-compose.yml --env-file backend/.env"

$COMPOSE up -d garage
sleep 3

G() { $COMPOSE exec -T garage /garage "$@"; }

NODE_ID=$(G status | grep -oE '\b[0-9a-f]{16}\b' | head -1)
if [ -z "$NODE_ID" ]; then
    echo "could not read the garage node id; run 'docker compose -f backend/docker-compose.yml exec garage /garage status' and assign the layout manually"
    exit 1
fi

G layout assign -z dc1 -c 1 "$NODE_ID"
G layout apply --version 1
G bucket create keybase-blobs || true
G key create keybase || true
G bucket allow keybase-blobs --read --write --owner keybase

echo
echo "put these into backend/.env:"
G key info keybase
echo "S3_ENDPOINT=http://localhost:3900 if you run pgpbase outside compose; keep http://garage:3900 inside compose"
