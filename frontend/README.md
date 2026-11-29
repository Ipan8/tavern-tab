# Tavern Tab — Frontend

Read-only bounty board for the Tavern Tab realm on Gno Onyx testnet.
Single static file (`index.html`), no build step, no server, no dependencies.

## How it reads the chain

The page fetches live data from the public Gno RPC with `vm/qeval`
(no wallet, no server — the RPC sends `Access-Control-Allow-Origin: *`,
so `fetch()` works from any static host):

- `BountyCount()` → total bounties (parsed from `(N int)`)
- `GetBounty(i)` for the 10 newest → a text block with
  `status / poster / worker / reward / title / description / deadline`,
  parsed client-side.

RPC: `https://rpc.onyx.testnets.gno.land:443`
Realm: `gno.land/r/g1jt2h3n73k4kfjcrnta24tfa4nvecw8n8nkz9kn/tab`

On-chain writes (Post / Claim / Confirm / Refund / Cancel) are NOT done
here — the big **Post a bounty** button links to the gnoweb Actions tab
(`…/tab$help`), where Adena wallet signs the calls.

## Deploy (Vercel, static)

Option A — Vercel CLI (from this folder):

```sh
npx vercel --prod
# framework: "Other", output directory: . (the current folder)
```

Option B — Vercel dashboard: New Project → import `Ipan8/tavern-tab` →
set Root Directory to `frontend/` → Deploy. (Requires the `frontend/`
folder to be pushed to the repo first.)

Option C — any static host: copy `index.html` as-is; it needs no build.

## Verify locally

```sh
cd frontend && python3 -m http.server 8931
curl -s -o /dev/null -w "%{http_code}\n" http://127.0.0.1:8931/index.html
# then open http://127.0.0.1:8931/ in a browser
```

## Verified 29 Nov 2026

- Serves HTTP 200 (17,409 bytes), JS syntax valid (`node --check`).
- Live data pipeline verified against the real RPC: `BountyCount() = 2`,
  board renders `#1 [completed] Fix the tavern sign — 1 GNOT` and
  `#2 [open] Test refund — 0.5 GNOT`.
- Headless-Chromium screenshot NOT available in this VM (the bundled
  Chromium refuses to start: "Hatch WebGL domain policy is required";
  Playwright is not installed). Verify visually in a real browser after
  deploy.
