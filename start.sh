#!/bin/sh
# ==============================================================================
# Khởi chạy đồng thời Python AI Core + Node.js Discord Bot.
# Đây là entrypoint của `npm start` — chạy được trên mọi cloud/VPS có sẵn
# Python 3.10+ và Node.js 20 (không cần Docker, không cần bash).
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
if ! command -v node >/dev/null 2>&1; then
  echo "LOI: khong tim thay node (can Node.js 20+)." >&2
  exit 1
fi

echo "================================================================="
echo "   🎹 KHỞI ĐỘNG VITL PIANO BOT (NODE.JS + PYTHON AI CORE) 🎹"
echo "================================================================="

# 1. Khởi chạy Python AI Core dưới nền
echo "[1/2] Đang khởi chạy Python AI Core Server (Transkun)..."
"$PYTHON_BIN" ai_core/server.py &
AI_PID=$!

cleanup() {
  echo "Đang dừng các tiến trình con..."
  kill "$AI_PID" 2>/dev/null || true
  exit 0
}
trap cleanup INT TERM

# Đợi AI Core sẵn sàng (tối đa 15 giây)
echo "Đang chờ Python AI Core khởi động trên cổng 5000..."
COUNT=0
while [ "$COUNT" -lt 30 ]; do
  if "$PYTHON_BIN" -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5000/health', timeout=2).read()" >/dev/null 2>&1; then
    echo "✅ Python AI Core đã sẵn sàng!"
    break
  fi
  sleep 0.5
  COUNT=$((COUNT + 1))
done

if [ "$COUNT" -ge 30 ]; then
  echo "⚠️ Cảnh báo: AI Core chưa phản hồi sau 15 giây, tiếp tục khởi động Node.js Bot..."
fi

# 2. Khởi chạy Node.js Discord Bot (tiến trình chính của container)
echo "[2/2] Đang khởi động Node.js Discord Bot..."
node src/index.js
