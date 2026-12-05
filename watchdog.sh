#!/bin/bash
# Watchdog to restart bot if it crashes

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python_bin() {
  if [ -x "$ROOT_DIR/.venv/bin/python" ]; then
    echo "$ROOT_DIR/.venv/bin/python"
  else
    command -v python3
  fi
}

while true; do
  if ! pgrep -f "auto_trader.py" > /dev/null; then
    echo "$(date): Bot crashed, restarting..." >> "$ROOT_DIR/watchdog.log"
    cd "$ROOT_DIR"
    SMARTBOT_HOME="$ROOT_DIR" nohup "$(python_bin)" "$ROOT_DIR/auto_trader.py" > /dev/null 2>&1 &
  fi
  sleep 60
done
