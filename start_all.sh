#!/bin/bash
# Master startup script - launches bot + watchdog + dashboard updater

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python_bin() {
  if [ -x "$ROOT_DIR/.venv/bin/python" ]; then
    echo "$ROOT_DIR/.venv/bin/python"
  else
    command -v python3
  fi
}

echo "🚀 Starting Complete Trading System..."

# Kill any existing processes (ignore if none found)
pkill -f auto_trader.py 2>/dev/null || true
pkill -f watchdog.sh 2>/dev/null || true
pkill -f update_dashboard.sh 2>/dev/null || true
sleep 2

# Start the trading bot (venv for AI)
echo "Starting trading bot..."
SMARTBOT_HOME="$ROOT_DIR" nohup "$(python_bin)" "$ROOT_DIR/auto_trader.py" >> "$ROOT_DIR/auto_trader.log" 2>&1 &
BOT_PID=$!
echo "✅ Bot started (PID: $BOT_PID)"

# Start the watchdog
echo "Starting watchdog monitor..."
nohup bash "$ROOT_DIR/watchdog.sh" >> "$ROOT_DIR/watchdog.log" 2>&1 &
WATCH_PID=$!
echo "✅ Watchdog started (PID: $WATCH_PID)"

# Start dashboard updater if it exists
if [ -f "$ROOT_DIR/update_dashboard.sh" ]; then
    echo "Starting dashboard updater..."
    nohup bash "$ROOT_DIR/update_dashboard.sh" >> /dev/null 2>&1 &
    echo "✅ Dashboard updater started"
fi

# Run daily report once at startup
if [ -f "$ROOT_DIR/daily_report.py" ]; then
    echo "Running daily report..."
    SMARTBOT_HOME="$ROOT_DIR" nohup "$(python_bin)" "$ROOT_DIR/daily_report.py" >> "$ROOT_DIR/notifications.log" 2>&1 &
    echo "✅ Daily report queued"
fi

echo ""
echo "================================================"
echo "✅ ALL SYSTEMS OPERATIONAL"
echo "================================================"
echo "Bot PID: $BOT_PID"
echo "Watchdog PID: $WATCH_PID"
echo ""
echo "Your bot is now protected by automatic restart!"
echo "Check status: ps -ef | grep -E 'auto_trader|watchdog'"
echo "View watchdog log: tail -f $ROOT_DIR/watchdog.log"
echo "================================================"
