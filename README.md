# 🎹 Vitl Piano Discord Bot (Hybrid Architecture: Node.js + Python AI Core)

Discord Bot chuyên nghiệp sử dụng kiến trúc lai đa ngôn ngữ hiện đại:
- **Node.js (discord.js v14)**: Xử lý tương tác Discord Gateway, Slash Commands (`/transcript`, `/setstyle`) và tùy biến Display Name Styles. Bot không mở cổng HTTP nào khi chạy trên VPS riêng.
- **Python 3.12 (PyTorch & Transkun AI)**: Lõi AI Microservice xử lý phân tích và chuyển đổi âm thanh sang tệp **MIDI (.mid)** chất lượng cao với khả năng tăng tốc phần cứng GPU NVIDIA CUDA.

Dự án đã được **tối ưu hóa toàn diện cho việc triển khai trên Cloud (Docker, Railway, Render, Fly.io, Koyeb, VPS, GPU Cloud)** và hỗ trợ chạy hoàn toàn tự động qua **GitHub Actions**.

---

## 🏛️ Kiến trúc hệ thống (System Architecture)

```text
┌─────────────────────────────────────────────────────────────┐
│                       DISCORD CLIENT                        │
│             (/transcript, /setstyle, Embeds)                │
└──────────────────────────────┬──────────────────────────────┘
                               │ Discord Gateway / REST v10
┌──────────────────────────────▼──────────────────────────────┐
│                  NODE.JS BOT (discord.js v14)               │
│  - Slash Commands Handler (/transcript, /setstyle)          │
│  - Display Name Styles (Font, Effect, Gradient)             │
└──────────────────────────────┬──────────────────────────────┘
                               │ Async HTTP REST (JSON / Multipart)
┌──────────────────────────────▼──────────────────────────────┐
│                 PYTHON AI CORE (Transkun Server)            │
│  - Audio Fetcher (pytubefix, scdl SoundCloud, Spotify)      │
│  - QueueManager (Semaphore chống OOM trên Cloud)            │
│  - Transkun Neural Network Inference (GPU CUDA / CPU)       │
│  - Memory Cleanup (gc.collect + torch.cuda.empty_cache)     │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎨 Tính năng tùy biến Style Tên Bot (Display Name Styles)

Hỗ trợ tùy biến font chữ, hiệu ứng và dải màu (gradient) cho biệt danh hiển thị của Bot trên Discord:
- **Discord REST API v10 Endpoint**: `PATCH https://discord.com/api/v10/guilds/{guild_id}/members/@me`
- **12 kiểu Font chữ độc đáo**: Default, Gothic/Old English, Cursive, Bold Serif, Monospace, Double Struck, v.v.
- **6 kiểu Hiệu ứng (Effects)**: Standard, Neon Glow, Gradient Flow, Sparkle/Shimmer, Shadow Outline, Glitch/Pulse.
- **Dải màu Gradient (Lên tới 4 màu)**: Tự động chuyển đổi từ mã màu HEX (`#5865F2`, `#EB459E`, `#FEE75C`) sang số Decimal theo chuẩn Discord.
- **Slash Command `/setstyle`**: Cho phép Quản trị viên (Admin) hoặc Bot Owner thay đổi style trực tiếp qua Discord với phản hồi Ephemeral kèm bản xem trước trực quan.
- **Tự động áp dụng khi khởi động**: Thiết lập sẵn trong file `.env` hoặc GitHub Secrets để tự động chạy trong sự kiện `client.once("ready")`.

---

## 🚀 Khởi chạy (native — chỉ cần code + `npm start`)

Yêu cầu: **Python 3.10+**, **Node.js 20+**, **FFmpeg** (kèm `ffprobe`).

```bash
npm install                                                      # dependencies Node.js
pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt                                  # dependencies Python (AI Core)

cp .env.example .env     # rồi điền DISCORD_BOT_TOKEN
npm start                # chạy Python AI Core (port 5000) + Discord Bot
```

`npm start` gọi `start.sh`: khởi động AI Core ở nền, đợi `/health` sẵn sàng rồi chạy bot.
Chạy riêng từng phần khi debug: `npm run ai-server` (AI Core) và `npm run bot` (bot).

### Biến môi trường (cloud chung)

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `DISCORD_BOT_TOKEN` | — | **Bắt buộc** |
| `DEVICE` | `auto` | Đặt `cpu` nếu máy không có GPU NVIDIA |
| `ENABLE_HEALTH_SERVER` | `false` | `true` = mở HTTP `/health` (port `PORT`) để PaaS health-check; tắt thì bot chạy thuần Discord |
| `PORT` | `3000` | Cổng web health server (chỉ dùng khi bật `ENABLE_HEALTH_SERVER`); tự dùng `SERVER_PORT` nếu có |
| `AI_CORE_URL` | `http://127.0.0.1:5000` | Địa chỉ AI Core; trỏ ra ngoài localhost thì bot bỏ qua AI Core cục bộ |
| `SKIP_AI_CORE` | `false` | `true` = chỉ chạy bot, không spawn Python AI Core (dùng cho egg Node.js) |
| `MAX_CONCURRENT_JOBS` | `1` | Giữ `1` nếu RAM < 4GB |

---

## 🐧 Pterodactyl Panel (egg Node.js)

Egg **Node.js** của Pterodactyl chỉ có Node — không có Python/PyTorch, nên **không thể** chạy Transkun AI
trong cùng server đó. Cách chạy chuẩn: **1 server cho bot (egg Node.js) + 1 server cho AI Core (egg Python)**.

**Server 1 — Bot (egg Node.js, generic):**

| Startup Variable | Giá trị |
|---|---|
| Startup Command | `npm start` |
| `DISCORD_BOT_TOKEN` | token bot |
| `SKIP_AI_CORE` | `true` |
| `AI_CORE_URL` | `http://<ip-ai-core>:<port-ai-core>` |
| `ENABLE_HEALTH_SERVER` | `true` (để panel/uptime check được) |
| `DEVICE` | `cpu` |

Bot tự bind cổng `SERVER_PORT` mà panel cấp (không cần set `PORT`).

**Server 2 — AI Core (egg Python 3.11/3.12):**

| Startup Variable | Giá trị |
|---|---|
| Startup Command | `python ai_core/server.py` |
| `AI_CORE_HOST` | `0.0.0.0` (bắt buộc, mặc định chỉ nghe localhost) |
| `AI_CORE_PORT` | `SERVER_PORT` (cổng allocation của server này) |
| `DEVICE` | `cpu` |
| `PRELOAD_MODEL_ON_STARTUP` | `false` (tải model ở request đầu) |
| `MAX_CONCURRENT_JOBS` | `1` |

Cài dependency cho server AI Core (qua console/SSH của panel), cần **≥ 2GB RAM + ~3GB disk** cho PyTorch CPU:
```bash
pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt
```

Lưu ý:
- AI Core **không có xác thực** — chỉ mở cổng trong mạng riêng/VPN, hoặc chặn IP lạ bằng firewall.
- Bot không cần FFmpeg; **AI Core cần FFmpeg/ffprobe** (egg Python thường không kèm → cài thêm hoặc dùng egg có sẵn FFmpeg).
- Muốn tất cả trong 1 server duy nhất thì phải dùng egg tự build (Python + Node + PyTorch) hoặc Docker.

---

## 🐙 CI

`.github/workflows/ci.yml` chạy test Node.js + Python trên mỗi push/pull request vào `main`.

---

## 📖 Hướng dẫn sử dụng Slash Commands

### 1. Lệnh `/transcript` (Chuyển đổi âm thanh sang MIDI)
- **Từ liên kết SoundCloud / YouTube / Spotify**:
  ```text
  /transcript url:https://soundcloud.com/artist/piano-track
  ```
  ```text
  /transcript url:https://www.youtube.com/watch?v=dQw4w9WgXcQ
  ```
  ```text
  /transcript url:https://open.spotify.com/track/4cOdK2wGLETKBW3PvgPWqT
  ```
- **Từ tệp âm thanh tải lên**:
  ```text
  /transcript file:[chọn file .mp3 / .wav / .m4a]
  ```

### 2. Lệnh `/setstyle` (Đổi Font chữ, Hiệu ứng & Gradient Tên Bot - Admin/Owner Only)
- **Cú pháp**:
  ```text
  /setstyle font_id:2 effect_id:3 colors:#5865F2, #EB459E, #FEE75C all_guilds:True
  ```
- **Tham số**:
  - `font_id` (1-12): Kiểu chữ mong muốn.
  - `effect_id` (1-6): Hiệu ứng mong muốn (Neon, Gradient, Sparkle, v.v.).
  - `colors`: Danh sách tối đa 4 mã màu HEX phân tách bằng dấu phẩy.
  - `all_guilds`: Áp dụng cho tất cả server hoặc chỉ server hiện tại.

---

## 🧪 Kiểm thử tự động (Unit & Integration Tests)

Chạy toàn bộ bộ test kiểm thử tự động của cả 2 ngôn ngữ:
```bash
# Chạy cả Node.js và Python tests
npm test

# Chạy riêng Node.js tests
node --test tests/node_tests.test.js

# Chạy riêng Python tests
python3 -m unittest discover tests
```
