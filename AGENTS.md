# Vitl Piano Bot — Base44 Dev Environment

## Architecture
- **Python 3.12 bot** (`main.py`, discord.py v2): slash commands (`/transcript`, `/setstyle`, `/fonts`),
  Display Name Styles và Web Health Server (aiohttp) trên `PORT`/`SERVER_PORT`.
- **Transkun AI chạy trong cùng tiến trình** (`services/transkun_service.py`). Không còn Node.js,
  không còn AI Core microservice riêng — toàn bộ code là Python.

## Repo chỉ chứa code (native)
Repo chạy trên cloud/VPS/Pterodactyl (egg Python) bằng `python main.py` — **không** còn Dockerfile
production, `docker-compose.yml`, `deploy/` (systemd/NSSM/Alpine), `docs/` VPS, `release/*.zip`,
`Procfile`, `fly.toml`, `render.yaml`, `package.json`. Đừng thêm lại các file đó khi sửa code.
Ngoại lệ: `Dockerfile.base44` + `docker-compose.base44.yml` là **hạ tầng preview của sandbox**, không phải bản deploy.

## Setup (sandbox)
```bash
docker compose -f docker-compose.base44.yml up -d --build
```
- Health: `curl http://localhost:3000/health`
- Dashboard: `http://localhost:3000/`

## Key Configuration
| Env | Default | Purpose |
|-----|---------|---------|
| `PORT` | 3000 | Web health server port (must be 3000 for preview); `SERVER_PORT` (Pterodactyl) được ưu tiên |
| `ENABLE_HEALTH_SERVER` | true | `true` = mở `/health`; `false` = bot chạy thuần Discord |
| `DEVICE` | auto | No GPU in sandbox → `cpu` |
| `PRELOAD_MODEL_ON_STARTUP` | false | Faster startup; model loads on first transcription request |
| `MODEL_IDLE_TIMEOUT_MINUTES` | 120 | Model auto-unloads from RAM after N minutes of no requests |
| `DISCORD_BOT_TOKEN` | (secret) | Required — from `/run/base44/app.env` |
| `ENABLE_AUTO_STYLE` | true | Auto-apply bot display name style on startup |

## Live Reload
- Python **không hot reload** — sau khi sửa `main.py` / `cogs/` / `services/`, restart container:
  `docker compose -f docker-compose.base44.yml restart bot`.
- `/health` luôn trả HTTP 200 khi tiến trình sống (trạng thái thật nằm trong field `status`),
  để healthcheck của compose không đỏ khi token trong sandbox là placeholder.

## Verification
1. `docker compose -f docker-compose.base44.yml ps` — service phải `healthy`.
2. `curl http://localhost:3000/health` — JSON trạng thái bot + thiết bị AI.
3. Dashboard ở `/` render được trong preview.
4. Log: `docker compose -f docker-compose.base44.yml logs bot`.

> Token Discord trong sandbox có thể là placeholder → bot không đăng nhập được. Khi
> `BASE44_PREVIEW_MODE=1`, `main.py` vẫn giữ Web Health Server sống (chỉ log lỗi) để
> preview/healthcheck không chết. Ngoài preview, login lỗi vẫn `exit(1)` như cũ.
