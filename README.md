# Tavern Tab — On-chain Bounty Board with GNOT Escrow

Gnome Tavern hackathon entry (Gno × DoraHacks). Post a task with a GNOT escrow → a worker claims it → the poster confirms completion → the escrow releases to the worker. Cancel while open refunds the poster in full; refund after the deadline returns the escrow too.

- **Realm path:** `gno.land/r/tavern/tab`
- **Chain:** Gno.land, Onyx testnet (`onyx-1`) for the demo; mainnet-ready code
- **Status:** live on Onyx testnet — realm deployed, escrow proven both ways on-chain (bounty #1 completed, worker paid 1 GNOT; bounty #2 refunded 0.5 GNOT), demo video done. 4 unit tests passing.

## How it works

| Action | Who | Effect |
|---|---|---|
| `PostBounty(title, description, durationHours)` | anyone (EOA) | Creates a bounty, escrows the sent GNOT in the realm |
| `ClaimBounty(id)` | any worker except the poster | Bounty Open → Claimed |
| `ConfirmCompletion(id)` | the poster only | Escrow releases to the worker; Bounty → Completed |
| `CancelBounty(id)` | the poster, while Open | Escrow returns in full; Bounty → Cancelled |
| `RefundBounty(id)` | anyone, after the deadline | Escrow returns to the poster; Bounty → Refunded |

Rules: title ≤ 100 chars, description ≤ 1000 chars, duration ≤ 720h. The realm renders a readable board via `Render` (user text sanitized).

## Verified (local devnet, 29 Nov 2026)

Full flow with real `gnokey` transactions: Post 1 GNOT → Claim → Confirm → worker paid exactly 1 GNOT (realm drained to 0). Cancel of 0.5 GNOT refunded in full. Negatives: non-poster confirm rejected, claim on a non-open bounty rejected. `gno test`: 4/4 pass (`tab_test.gno`).

## Files

- `tavern/tavern.gno` — realm entrypoint, `Render`, public functions
- `tavern/bounty.gno` — `Bounty` struct, status transitions, escrow send
- `tavern/tab_test.gno` — unit tests (post→claim→confirm, negatives, cancel)
- `tavern/gnomod.toml` — module `gno.land/r/tavern/tab`, gno 0.9

## Run it locally

```sh
# toolchain (gno/gnokey/gnodev v1.8.0)
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh
# clone the gno source (needed for GNOROOT and the p/ packages)
git clone --depth 1 --branch v1.8.0 https://github.com/gnolang/gno.git gno-src
export GNOROOT="$PWD/gno-src"
# the gnomod.toml [[replace]] entries expect gno-src/ as a sibling of tavern/
gnodev local --root "$GNOROOT"
# realm renders at http://127.0.0.1:8888/r/tavern/tab
```

## Deploy to Onyx testnet

```sh
gnokey add tavern              # save the mnemonic; fund it at https://faucet.gno.land (Onyx)
gnokey maketx addpkg \
  -pkgpath gno.land/r/tavern/tab -pkgdir tavern \
  -gas-fee 20000ugnot -gas-wanted 10000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443
# verify at https://latest.testnets.gno.land/r/tavern/tab
```

## License

MIT
