# Vitl Piano Bot — Base44 Dev Environment

## Architecture
- **Node.js Discord Bot** (`src/index.js`): slash commands (`/transcript`, `/setstyle`, `/fonts`), style management, và Web Health Server (chỉ bật khi preview).
- **Python AI Core** (`ai_core/server.py`): Transkun AI transcription microservice trên cổng nội bộ 5000 (aiohttp).
- Entrypoint chạy chung: **`npm start`** → `start.sh` (AI Core ở nền, đợi `/health` rồi chạy bot).

## Repo chỉ chứa code (native)
Repo được rút gọn để chạy trên cloud/VPS chung bằng `npm start` — **không** còn Dockerfile
production, `docker-compose.yml`, `deploy/` (systemd/NSSM/Alpine), `docs/` VPS, `release/*.zip`,
`Procfile`, `fly.toml`, `render.yaml`. Đừng thêm lại các file đó khi sửa code.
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
| `PORT` | 3000 | Web health server port (must be 3000 for preview) |
| `ENABLE_HEALTH_SERVER` | false | `true` = mở `/health` cho cloud/PaaS health-check (preview luôn bật qua `BASE44_PREVIEW_MODE=1`) |
| `DEVICE` | cpu | No GPU in sandbox |
| `PRELOAD_MODEL_ON_STARTUP` | false | Faster startup; model loads on first transcription request |
| `MODEL_IDLE_TIMEOUT_MINUTES` | 120 | Model auto-unloads from RAM after N minutes of no requests |
| `DISCORD_BOT_TOKEN` | (secret) | Required — from `/run/base44/app.env` |
| `ENABLE_AUTO_STYLE` | true | Auto-apply bot display name style on startup |

## Live Reload
- Node.js bot uses `node --watch` (qua `scripts/start.dev.sh`) — edits to `src/` restart the bot trong ~1s.
- Python AI Core **không hot reload** — phải restart container: `docker compose -f docker-compose.base44.yml restart bot`.

## Verification
1. `docker compose -f docker-compose.base44.yml ps` — service phải `healthy`.
2. `curl http://localhost:3000/health` — JSON trạng thái bot + AI Core.
3. Dashboard ở `/` render được trong preview.
4. Log: `docker compose -f docker-compose.base44.yml logs bot`.

> Token Discord trong sandbox có thể là placeholder → bot không đăng nhập được. Khi
> `BASE44_PREVIEW_MODE=1`, tiến trình **vẫn giữ Web Health Server sống** (chỉ log lỗi) để
> preview/healthcheck không chết. Ngoài preview, login lỗi vẫn `exit(1)` như cũ.
