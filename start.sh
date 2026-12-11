#!/bin/sh
# ==============================================================================
# Khởi chạy Vitl Piano Bot (Python thuần — discord.py + Transkun AI trong cùng
# một tiến trình). Entrypoint của `npm start` / `./start.sh` trên cloud, VPS
# hoặc Pterodactyl (egg Python).
# ==============================================================================
set -eu

PYTHON_BIN="python3"
if [ -x ".venv/bin/python" ]; then
  PYTHON_BIN=".venv/bin/python"
fi

if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "LOI: khong tim thay python3 (can Python 3.10+)." >&2
  exit 1
fi

echo "================================================================="
echo "   🎹 KHỞI ĐỘNG VITL PIANO BOT (PYTHON) 🎹"
echo "================================================================="

exec "$PYTHON_BIN" -u main.py
