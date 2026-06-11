# Active plan — WebSocket system

**Status:** Implemented (Phase 1 — infrastructure + demo channels)  
**Related:** [SECURITY_SYSTEM.md](../VPS/SECURITY_SYSTEM.md), [auth-match-session-coordination.md](auth-match-session-coordination.md)

## Summary

Shared JSON WebSocket protocol on **Flask** (`:5001`) and **Dart** (`:8080`), plus **Flutter** `core/ws` client and `/ws-demo` screen. No game logic yet.

## Endpoints

| Tier | Path | Auth |
|------|------|------|
| public | `/ws/public` | Auto-connected |
| authuser | `/ws/authuser` | First message `{type: "auth", channel: "system", payload: {access_token}}` |
| service | `/ws/service` | First message with `service_key` in payload |

## Demo channels

| Channel | Client | Server |
|---------|--------|--------|
| `system` | `ping` | `pong` + timestamp |
| `demo/echo` | `event` + `{text}` | `{echo: text}` |
| `demo/room` | `subscribe` / `unsubscribe` | `not_implemented` error |

## Code layout

| Stack | Path |
|-------|------|
| Python core | `app_codebase/python_base_05/bin/core/ws/` |
| Python demo | `app_codebase/python_base_05/bin/modules/ws/` |
| Dart core | `app_codebase/dart_bkend_base_02/bin/core/ws/` |
| Flutter client | `app_codebase/flutter_base_06/lib/core/ws/` |
| Flutter demo | `app_codebase/flutter_base_06/lib/modules/ws_demo/` |

## Production notes

- Flask Gunicorn: `GUNICORN_WORKER_CLASS=gevent` (default in `gunicorn.conf.py`)
- nginx: WebSocket upgrade on `/ws/*`, long read timeout
- Dart: primary game-facing WS in compose (`wf_template_dart_server :8080`)

## Next phases

- Game room channels + match session credential (see auth-match plan)
- Redis pub/sub for multi-instance WS
- Refresh during match stays REST-only (client coordinator)
