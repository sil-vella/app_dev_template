# WebSocket system — plain English guide

This chart shows how **wf_template** real-time messaging works across Flutter, Flask, and Dart.

## What is it?

WebSockets keep a **live connection** open (unlike REST where each request is separate). Both backends speak the **same JSON message format** as HTTP: `{ok, data}` or `{ok, error}`.

## Three tiers (same idea as HTTP)

| URL | Who | Login |
|-----|-----|-------|
| `/ws/public` | Anyone | Connected immediately |
| `/ws/authuser` | Logged-in app user | First message: send JWT |
| `/ws/service` | Internal servers | First message: send service key |

## Try it locally

1. Start Flask and Dart with `.env.local` loaded
2. Open Flutter app → **WS Demo** in drawer
3. **Dev login** → **Connect both WS** → **Ping** / **Echo**

Or use curl REST for token, then a WS client:

```bash
TOKEN=$(curl -s -X POST http://127.0.0.1:5000/public/auth/dev-login \
  -H 'Content-Type: application/json' \
  -d '{"user_id":"test"}' | jq -r '.data.access_token')

# Use wscat or Flutter demo with ws://127.0.0.1:8080/ws/authuser
# First frame:
# {"type":"auth","channel":"system","payload":{"access_token":"<TOKEN>"}}
# Then:
# {"type":"ping","channel":"system"}
```

## Demo channels

- **`system`** — `ping` → `pong` (health check for WS)
- **`demo/echo`** — send `{text}` → get `{echo: text}` back
- **`demo/room`** — subscribe stub returns `not_implemented` (game rooms later)

## Production

- **Dart :8080** — primary game / realtime (nginx `wss://game.example/ws/authuser`)
- **Flask :5001** — app notifications path (nginx `wss://api.example/ws/authuser`)
- Flask Gunicorn uses **gevent** workers for WebSocket upgrade

More: [ws-system.md](../../../00_Active_Plans/ws-system.md), [PRODUCTION_SYSTEM.md](../../../VPS/PRODUCTION_SYSTEM.md)
