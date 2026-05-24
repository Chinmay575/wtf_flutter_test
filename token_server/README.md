# WTF Token Server

Minimal Node.js/Express server for 100ms auth tokens and room creation.

> **Only required when `RTC_SDK=100ms`** in the app `.env` files. Default SDK is Jitsi — no server needed.

## Setup

```bash
cd token_server
npm install
cp .env.example .env
# Edit .env — fill in HMS credentials from dashboard.100ms.live
npm start              # Runs on http://localhost:3000
```

## Endpoints

| Endpoint | Description |
| -------- | ----------- |
| `GET /token?userId=&role=&roomId=` | Returns `{ token }` — 100ms JWT auth token |
| `POST /room` body `{ name }` | Creates 100ms room, returns `{ roomId, roomName }` |
| `GET /health` | Health check — `{ status: 'ok' }` |

## Environment Variables

```env
HMS_ACCESS_KEY=your_100ms_access_key_here
HMS_SECRET=your_100ms_secret_here
HMS_TEMPLATE_ID=your_template_id_here
PORT=3000
```

## Getting 100ms Credentials

1. Sign up at [dashboard.100ms.live](https://dashboard.100ms.live)
2. Create app + template with roles: `host` (trainer) and `member` (guest)
3. Go to Developer → App Access Credentials
4. Copy `Access Key` → `HMS_ACCESS_KEY`
5. Copy `Secret` → `HMS_SECRET`
6. Copy Template ID → `HMS_TEMPLATE_ID`

## Device URL

- **Android emulator:** `TOKEN_SERVER_URL=http://10.0.2.2:3000`
- **Physical device (same LAN):** `TOKEN_SERVER_URL=http://<your_machine_LAN_IP>:3000`

Run `ip addr | grep 192` or `hostname -I` to find your LAN IP.
