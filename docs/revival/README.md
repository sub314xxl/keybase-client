# Revival roadmap

This fork continues the open-source Keybase clients after upstream wound the hosted service
down (keybase.pub in 2023, public KBFS folders on Dec 1 2026, Stellar wallet and Web of Trust
removed from the client in 2026). The clients stay; the backend becomes something anyone can
run.

## Workstreams

| # | Workstream | Status | Where |
|---|---|---|---|
| 1 | pgpbase server as the community backend | adopted via `backend/` stack | [backend/README.md](../../backend/README.md) |
| 2 | near-zero-cost storage tier (Garage default, B2/R2 free tiers optional) | wired in the stack | [backend/README.md](../../backend/README.md) |
| 3 | phone push: fork Firebase project and/or UnifiedPush | plan + client touchpoints mapped | [PUSH.md](PUSH.md) |
| 4 | long-term alignment: FOKS federation, Keyoxide proofs | tracking, below | this file |

## Upstream pin policy

Fork point: upstream `keybase/client` master at `59b24b9c83` (client 6.7.x) as pinned by
[pgpbase/server](https://github.com/pgpbase/server). Do not fast-forward `master` past it
blindly — upstream keeps removing features the server side still needs. Known removals
(tracked in pgpbase's `docs/keybase-removals.md`):

| Feature | Upstream removal |
|---|---|
| Stellar wallet | `87059b9d98` (2026-11-23) |
| Public KBFS folder writes | `1be7e8a034` (2026-11-20) |
| Web of Trust | `ef69fd23d6` (2026-08-27) |
| Blind merkle tree / hidden team chains | `1bed523ded` (2026-08-18) |
| Browser extensions (kbnm) | `e3770b5750` (2026-08-17) |
| Owner-device lookup during provisioning | `a701bba10d` (2026-07-28) |

pgpbase still serves the endpoints for all of the above; a client sync that drops them breaks
self-hosted instances.

## Related projects to track

- [pgpbase/server](https://github.com/pgpbase/server) — open-source server for unmodified
  clients; the backend of workstream 1. Experimental, unaudited; its
  [client fork](https://github.com/pgpbase/client) adds an Android server picker.
- [FOKS](https://foks.pub) — Keybase co-founder Max Krohn's from-scratch successor: federated,
  fully open-source server, post-quantum crypto, E2EE Git + KV store. The architectural
  endgame for multi-instance trust; [whitepaper](https://css.csail.mit.edu/6.5660/2026/readings/foks-whitepaper.pdf).
- [Keyoxide](https://keyoxide.org) — decentralized identity proofs embedded in the key itself,
  the replacement for keybase.pub-era proof hosting.
- [Peergos](https://peergos.org) — PQ-E2EE p2p storage on IPFS (self-host free), the closest
  system architecture to KBFS outside the Keybase lineage.
- Active client forks worth watching: `nobug-project/keybase--client` (test-server loop),
  `buffercable/client` (KBFS write fixes), `Cerebrovinny/client` (RN 0.88 / Expo 58 /
  Electron 45 modernization), `fafrd/keybase-client` (crypto/markdown fixes).

## Near-zero-cost storage, evaluated (2026 data)

| Option | Cost | Verdict |
|---|---|---|
| Garage (self-hosted S3) | hardware only | default here; zero-cost, full ownership |
| Cloudflare R2 | 10 GB free, zero egress | good free tier for small instances |
| Backblaze B2 | 10 GB free, $6.95/TB, egress free up to 3x stored | cheapest paid tier |
| IDrive e2 | $6/TB | cheapest raw $/TB, shorter track record |
| Storj | $50/month minimum since July 2026 | no longer suitable |
| Walrus (Sui) | ~$0.023/GB/mo | on-chain durability, no independent audit yet |
| Arweave | one-time ~$3,500/TB | permanent archive tier only, slow reads |
