# backend: self-hosted pgpbase + Garage

A standalone stack that runs the open-source [pgpbase/server](https://github.com/pgpbase/server)
against stock Keybase clients from this repository. The root `docker-compose.yml` is the legacy
internal ECR dev stack; this one is independent and uses only open-source components.

Services:

| service | port | purpose |
|---|---|---|
| pgpbase api | 3000 | REST API, Merkle roots, `/.well-known/keybase-instance.json` |
| pgpbase kbfs-block | 7443 | KBFS block server (TLS + framed-msgpack-RPC) |
| pgpbase kbfs-md | 7444 | KBFS metadata server |
| pgpbase gregor/chat | 9911 | chat, push channel, team channels |
| pgpbase attachments | 9913 | S3-shaped attachment store |
| garage | 3900 | self-hosted S3 for KBFS blocks and attachments (ciphertext only) |

## Quickstart

```sh
cp backend/.env.example backend/.env
backend/scripts/bootstrap-garage.sh   # starts garage, prints AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY
# edit backend/.env with the printed credentials
docker compose -f backend/docker-compose.yml --env-file backend/.env up -d --build pgpbase
curl -s 'http://localhost:3000/_/api/1.0/getsalt.json?email_or_username=nobody'
```

Run a stock client against it (devel mode, same as pgpbase's own scripts):

```sh
make client
scripts/kb-client.sh dana up
scripts/kb-client.sh dana signup --username dana --no-email
echo hi | scripts/kb-client.sh dana fs write /keybase/private/dana/hi.txt
```

## Storage tiers

`BLOB_STORE` in `backend/.env` controls where encrypted blocks and attachments land:

- `s3://keybase-blobs/pgpbase` with `S3_ENDPOINT=http://garage:3900` — default, zero cost, fully
  self-owned; the Garage data dir is `backend/garage/data`.
- any S3-compatible provider — e.g. Cloudflare R2 (10 GB free, zero egress) or Backblaze B2
  (10 GB free, $6.95/TB, free egress up to 3x stored); point `S3_ENDPOINT` at the provider and
  set the credentials. Storj requires a $50/month minimum since July 2026 and is not suitable.

Clients encrypt blocks and attachments before upload, so any backend only ever holds ciphertext.

## Security notes

- pgpbase is experimental and unaudited; read its
  [Security section](https://github.com/pgpbase/server#security) before exposing it to a network.
- Serve the instance descriptor over HTTPS (set `TLS=1`, `CERT_HOSTS=<your-host>` before first
  start so the CA is issued for the right name, `PUBLIC_HOST=<your-host>` for phone access).
- Rotate `rpc_secret` in `backend/garage/garage.toml` before first start.
- `/__emulator/*` admin routes answer loopback only; do not reverse-proxy them.
- Push notifications to phones are not wired yet; see `docs/revival/PUSH.md`.
