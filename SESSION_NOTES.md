# SmartBot session notes (2026-12-05)

## What’s fixed / updated

- Removed hardcoded `/home/tradebot` paths so SmartBot runs from this repo directory.
- Updated startup/monitor scripts to run from the repo and use `.venv` when present.
- Made optional ML dependencies non-fatal (missing `joblib`, `sklearn`, `textblob` no longer crash the bot).
- Added compatibility for `TRADING212_API_BASE_URL` (legacy name) in addition to `TRADING212_BASE_URL`.
- Updated docs to use `/workspaces/smartbot` paths.

## Files changed

- `.env.example`
- `.gitignore`
- `README.md`
- `RESTART_INSTRUCTIONS.md`
- `auto_trader.py`
- `bot.py`
- `cleanup_positions.py`
- `live_trader.py`
- `ml/predict_signal.py`
- `notify.py`
- `overnight_analysis.py`
- `smartbot_brain.py`
- `start_all.sh`
- `status.sh`
- `watchdog.sh`

## Current state

- `.env` exists but **credentials are intentionally blank**.
- Live broker calls will fail until you paste your Trading212 API key/secret into `.env`.

## Next steps to go live (unattended)

1) **Rotate/Revoke any keys you pasted into chat** (they are compromised).
2) Edit `.env` locally (do NOT paste into chat):

```bash
TRADING212_API_KEY=YOUR_NEW_LIVE_KEY
TRADING212_API_SECRET=YOUR_NEW_LIVE_SECRET
TRADING212_BASE_URL=https://live.trading212.com/api/v0
TRADING212_MODE=live
TRADING212_AUTO_CONFIRM=1
```

3) Verify cash endpoint:

```bash
cd /workspaces/smartbot
./.venv/bin/python bot.py --cash --mode live
```

4) Start the system:

```bash
cd /workspaces/smartbot
./start_all.sh
./status.sh
tail -f /workspaces/smartbot/auto_trader.log
```

## Note about timing

Today is **Saturday, 2026-12-05**.
- The bot can run and scan now.
- US equities trading resumes **Monday, 2026-12-07 (9:30 AM ET)**.

