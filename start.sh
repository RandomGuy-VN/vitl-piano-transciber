#!/bin/sh
# ==============================================================================
# Khởi chạy đồng thời Python AI Core + Node.js Discord Bot.
# Đây là entrypoint của `npm start` — chạy được trên mọi cloud/VPS có sẵn
# Python 3.10+ và Node.js 20 (không cần Docker, không cần bash).
#
# Chế độ BOT-ONLY (Pterodactyl egg Node.js, AI Core nằm ở máy khác):
#   SKIP_AI_CORE=true  (hoặc AI_CORE_URL trỏ ra ngoài localhost, hoặc máy không có Python)
#   → bỏ qua Python AI Core, chạy thẳng `node src/index.js`.
# ==============================================================================
set -eu

PYTHON_BIN="python3"
if [ -x ".venv/bin/python" ]; then
  PYTHON_BIN=".venv/bin/python"
fi

if ! command -v node >/dev/null 2>&1; then
  echo "LOI: khong tim thay node (can Node.js 20+)." >&2
  exit 1
fi

AI_CORE_URL="${AI_CORE_URL:-http://127.0.0.1:5000}"
SKIP_AI_CORE="${SKIP_AI_CORE:-false}"

# AI Core có nằm trên máy khác không? (localhost → chạy cục bộ)
REMOTE_AI=false
case "$AI_CORE_URL" in
  http://127.0.0.1:*|http://localhost:*|http://0.0.0.0:*) ;;
  *) REMOTE_AI=true ;;
esac

echo "================================================================="
echo "   🎹 KHỞI ĐỘNG VITL PIANO BOT (NODE.JS + PYTHON AI CORE) 🎹"
echo "================================================================="

if [ "$SKIP_AI_CORE" = "true" ] || [ "$REMOTE_AI" = "true" ] || ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "ℹ️  Không khởi chạy Python AI Core cục bộ (SKIP_AI_CORE=$SKIP_AI_CORE, AI_CORE_URL=$AI_CORE_URL)."
  echo "    Bot sẽ dùng AI Core từ xa — hãy đảm bảo AI Core đang chạy tại địa chỉ trên."
  exec node src/index.js
fi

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
echo "Đang chờ Python AI Core khởi động tại $AI_CORE_URL..."
COUNT=0
while [ "$COUNT" -lt 30 ]; do
  if "$PYTHON_BIN" -c "import urllib.request,sys; urllib.request.urlopen(sys.argv[1] + '/health', timeout=2).read()" "$AI_CORE_URL" >/dev/null 2>&1; then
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
