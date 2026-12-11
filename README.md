# 🎹 Vitl Piano Discord Bot (Python 3.12 — discord.py + Transkun AI)

Discord Bot chuyên nghiệp, **100% Python**, chạy trong **một tiến trình duy nhất**:
- **discord.py v2 (app commands)**: Slash Commands (`/transcript`, `/setstyle`, `/fonts`), tùy biến Display Name Styles và Web Health Server tuỳ chọn.
- **PyTorch & Transkun AI**: Phân tích và chuyển đổi âm thanh sang tệp **MIDI (.mid)** chất lượng cao, tăng tốc bằng GPU NVIDIA CUDA khi có.

Dự án đã được **tối ưu hóa toàn diện cho việc triển khai trên Cloud (Docker, Railway, Render, Fly.io, Koyeb, VPS, GPU Cloud)** và hỗ trợ chạy hoàn toàn tự động qua **GitHub Actions**.

---

## 🏛️ Kiến trúc hệ thống (System Architecture)

```text
┌─────────────────────────────────────────────────────────────┐
│                       DISCORD CLIENT                        │
│          (/transcript, /setstyle, /fonts, Embeds)           │
└──────────────────────────────┬──────────────────────────────┘
                               │ Discord Gateway / REST v10
┌──────────────────────────────▼──────────────────────────────┐
│                 PYTHON BOT (main.py — discord.py v2)        │
│  - Slash Commands: /transcript, /setstyle, /fonts           │
│  - Display Name Styles (Font, Effect, Gradient)             │
│  - Audio Fetcher (yt-dlp, pytubefix, scdl, Spotify)         │
│  - QueueManager (Semaphore chống OOM trên Cloud)            │
│  - Transkun Neural Network Inference (GPU CUDA / CPU)       │
│  - Web Health Server tuỳ chọn (/health, /status, /ping)     │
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

## 🚀 Khởi chạy (Python thuần)

Yêu cầu: **Python 3.10+**, **FFmpeg** (kèm `ffprobe`).

```bash
pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt

cp .env.example .env     # rồi điền DISCORD_BOT_TOKEN
python main.py           # hoặc ./start.sh
```

Bot chạy AI (Transkun) **ngay trong tiến trình** — không cần service AI Core riêng, không cần Node.js.

### Biến môi trường (cloud chung)

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `DISCORD_BOT_TOKEN` | — | **Bắt buộc** |
| `DEVICE` | `auto` | Đặt `cpu` nếu máy không có GPU NVIDIA |
| `ENABLE_HEALTH_SERVER` | `true` | Mở HTTP `/health`, `/status`, `/ping` để PaaS health-check; `false` = bot chạy thuần Discord, không mở cổng |
| `PORT` | `3000` | Cổng web health server; tự dùng `SERVER_PORT` nếu có (Pterodactyl) |
| `MAX_CONCURRENT_JOBS` | `1` | Giữ `1` nếu RAM < 4GB |

---

## 🐧 Pterodactyl Panel (egg Python)

Bot là **Python thuần** nên chạy trực tiếp bằng egg **Python 3.11/3.12** — không cần Node, không cần server AI riêng.

| Startup Variable | Giá trị |
|---|---|
| Startup Command | `python main.py` (hoặc `./start.sh`) |
| `DISCORD_BOT_TOKEN` | token bot |
| `ENABLE_HEALTH_SERVER` | `true` |
| `DEVICE` | `cpu` |
| `PRELOAD_MODEL_ON_STARTUP` | `false` (tải model ở request đầu) |
| `MAX_CONCURRENT_JOBS` | `1` |

Bot tự bind cổng `SERVER_PORT` mà panel cấp → mở `http://<ip>:<port>/health` để xem trạng thái.

Cài dependency (qua Console/SSH của server), cần **≥ 2GB RAM + ~3GB disk** cho PyTorch CPU:
```bash
pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt
```

Lưu ý:
- Cần **FFmpeg/ffprobe** trong egg (đa số egg Python có sẵn; nếu thiếu thì cài thêm hoặc dùng egg kèm FFmpeg).
- Có GPU NVIDIA: dùng egg CUDA và đặt `DEVICE=cuda`.

---

## 🐙 CI

`.github/workflows/ci.yml` chạy test Python trên mỗi push/pull request vào `main`.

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

```bash
python3 -m unittest discover tests
```
