#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python_bin() {
  if [ -x "$ROOT_DIR/.venv/bin/python" ]; then
    echo "$ROOT_DIR/.venv/bin/python"
  else
    command -v python3
  fi
}

echo "════════════════════════════════════════════════════════════"
echo "🤖 SmartBot quick check"
echo "Repo: $ROOT_DIR"
echo "Time (UK): $(TZ=Europe/London date '+%Y-%m-%d %H:%M:%S %Z')"
echo "Time (ET): $(TZ=America/New_York date '+%Y-%m-%d %H:%M:%S %Z')"
echo "════════════════════════════════════════════════════════════"

if [ ! -f "$ROOT_DIR/.env" ]; then
  echo "❌ Missing $ROOT_DIR/.env"
  echo "Copy from .env.example and fill in credentials."
  exit 1
fi

if [ ! -x "$(python_bin)" ]; then
  echo "❌ Python not found (and .venv missing)"
  exit 1
fi

echo "✅ Python: $($(python_bin) --version 2>/dev/null || true)"

# Print only lengths for secrets, never values.
$(python_bin) - <<'PY'
from pathlib import Path

env = {}
for raw in Path('.env').read_text().splitlines():
    line = raw.strip()
    if (not line) or line.startswith('#') or '=' not in line:
        continue
    k, v = line.split('=', 1)
    env[k.strip()] = v.strip()

for k in ['TRADING212_API_KEY', 'TRADING212_API_SECRET']:
    v = env.get(k, '')
    print(f"{k}_LEN={len(v)}")

print(f"TRADING212_MODE={env.get('TRADING212_MODE','')}")
print(f"TRADING212_BASE_URL={env.get('TRADING212_BASE_URL','')}")
print(f"TRADING212_AUTO_CONFIRM={env.get('TRADING212_AUTO_CONFIRM','')}")
print(f"TRADING212_RISK_PER_TRADE={env.get('TRADING212_RISK_PER_TRADE','')}")
print(f"TRADING212_MAX_DAILY_LOSS={env.get('TRADING212_MAX_DAILY_LOSS','')}")
print(f"TRADING212_MAX_DAILY_LOSS_PCT={env.get('TRADING212_MAX_DAILY_LOSS_PCT','')}")
PY

if pgrep -f "auto_trader.py" >/dev/null 2>&1; then
  echo "✅ auto_trader.py is running"
else
  echo "⚠️  auto_trader.py is NOT running"
  echo "Start it with: cd $ROOT_DIR && ./start_all.sh"
fi

echo "════════════════════════════════════════════════════════════"

