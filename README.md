# NexChecker v4.0.0 — fully advanced 🔍

**NexChecker** is a multi-platform registration checker and automated virtual
number acquisition bot: it verifies whether Indian mobile numbers are
registered across 27 consumer platforms and auto-receives OTPs via NexNum.
It runs as a **website** (FastAPI + web UI) and as a **Telegram bot**.

This repository carries the project as a **base zip + upgrade patch**:

| File | What it is |
|---|---|
| `NexChecker-fixed` | the complete v3.5 base project (zip) |
| `upgrade-v4.patch.gz.b64` | the gzip+base64 patch that upgrades it to v4.0.0 |
| `apply-upgrade.sh` | one command that unpacks + patches → full v4 source tree |
| `Dockerfile` / `render.yaml` | deploy this repo directly; the build applies the upgrade itself |

## One command to the full v4 source

```bash
git clone https://github.com/amansinghlal08-design/Heechkfifnfb.git
cd Heechkfifnfb
bash apply-upgrade.sh          # → ./NexChecker  (v4.0.0, 27 platforms)
```

`apply-upgrade.sh` unpacks the base zip, applies the patch (44 files), drops
the superseded PNG logos and — if `fastapi`/`pytest` are installed — runs the
69-test suite. Requires `unzip`, `patch`, `base64`, `gunzip`.

Then:

```bash
cd NexChecker
pip install -r requirements.txt
cp .env.example .env      # add BOT_TOKEN / NEXNUM_API_KEY
python -m uvicorn api.main:app --host 0.0.0.0 --port 8000
```

## Deploy straight to Render

*Render → New → Blueprint → this repo.* `render.yaml` builds the image with the
root `Dockerfile`, which applies the upgrade patch **during the build** — the
deployed service is the full v4 app with `/api/health` answering
`version: 4.0.0`. Free plan builds without Chromium (`INSTALL_BROWSER=0`);
set it to `1` on a 2 GB+ plan to enable all browser-driven platforms.

## What v4.0.0 adds (13 → 27 platforms)

**14 new services**, all on the proven shared browser engine:

IRCTC · Paytm · Snapdeal · BookMyShow · Ola · Uber · Groww · Policybazaar ·
FirstCry · Urban Company · Hotstar · Dream11 · Tata 1mg · PharmEasy

Every layer lights up automatically: website platform chips, the Engines tab,
purchase-API NexNum service codes, and the Telegram commands `/irctc`,
`/paytm`, `/snapdeal`, `/bookmyshow`, `/ola`, `/uber`, `/groww`,
`/policybazaar`, `/firstcry`, `/urbancompany`, `/hotstar`, `/dream11`,
`/tata1mg`, `/pharmeasy`.

## Advanced features

- 🚦 **Per-identity rate limiting** (`api/rate_limit.py`) — sliding window per
  API key / guest / Telegram user / IP on the check endpoints; `429` with
  `Retry-After` and `X-RateLimit-*` headers. `NEX_RATE_LIMIT_PER_MIN` (40).
- ⚡ **Short-TTL result cache** (`api/result_cache.py`) — conclusive verdicts
  are remembered for `NEX_RESULT_CACHE_TTL` seconds (600); errors are never
  cached; cached answers carry `"cached": true`.
- 🖥️ **Bounded browser concurrency** — all-platform scans cap simultaneous
  Chromium checks (`NEX_BROWSER_CONCURRENCY`, 3) so a 27-platform scan cannot
  OOM a small host.
- 📥 **CSV export** for batch scans, all-platform scans and history.
- 🐛 **Bug fixes** — a `NameError` in `browser_engine.py`'s launch-failure
  path, and the eight binary PNG logos replaced by 27 lightweight SVGs.

## Verification

- `pytest tests` — **69 passed** (15 new tests in `tests/test_advanced.py`
  covering the wave-2 catalogue, the limiter and the cache).
- App boots under uvicorn; `/api/health` reports `4.0.0`, `platform_count: 27`,
  cache + rate-limit stats; live rate limiting verified (40/min then 429s).
- Browser-checked UI: 27 platform chips, 27 engine cards, zero broken logos.

See `FIXES.md` inside the project for the complete changelog, and
`README.md`/`QUICKSTART.md` for full setup, Termux and AWS instructions.
