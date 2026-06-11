# Security and auth flow

This chart shows how **wf_template** checks who is calling the API: mobile app users (JWT), internal Dart services (service key), and public health checks.

## The three route tiers

| Tier | Who uses it | What you send |
|------|-------------|---------------|
| **Public** | Anyone on the internet (via nginx) | No auth for `/health`; dev login only on your laptop |
| **Auth user** | Logged-in Flutter app | `Authorization: Bearer <access_token>` |
| **Service** | Dart game server → Flask | `X-Service-Key: <SERVICE_KEY>` |

Full URLs always include the tier prefix, for example `/authuser/user/profile` or `/service/auth/validate`.

## Secrets live in env files

Copy [`.env.local.sample`](../../../../.env.local.sample) to `.env.local` for development. On the VPS use `.env.prod` from [`.env.prod.sample`](../../../../.env.prod.sample).

| Variable | Plain English |
|----------|---------------|
| `WF_TEMPLATE_ENV` | `local` on your machine, `production` on the server |
| `JWT_SECRET` | Signs short-lived **access** tokens |
| `JWT_REFRESH_SECRET` | Signs longer **refresh** tokens |
| `SERVICE_KEY` | Shared password between Dart and Flask for `/service/*` |
| `WF_TEMPLATE_ALLOW_DEV_LOGIN` | `true` only locally — fake login without Google |

More detail: [wfsecrets.md](../../../00_System_Wide/wfsecrets.md) and [SECURITY_SYSTEM.md](../../../VPS/SECURITY_SYSTEM.md).

## Example: test login on your machine

Start Flask with `.env.local` loaded, then:

```bash
# 1. Get tokens (local only)
curl -s -X POST http://127.0.0.1:5000/public/auth/dev-login \
  -H 'Content-Type: application/json' \
  -d '{"user_id":"test-user-1"}' | jq .

# 2. Call a protected route — paste access_token from step 1
curl -s http://127.0.0.1:5000/authuser/user/profile \
  -H "Authorization: Bearer <access_token>" | jq .

# 3. Refresh access token
curl -s -X POST http://127.0.0.1:5000/public/auth/refresh \
  -H 'Content-Type: application/json' \
  -d '{"refresh_token":"<refresh_token>"}' | jq .
```

## Example: Dart validates a user token

```bash
curl -s -X POST http://127.0.0.1:5000/service/auth/validate \
  -H 'Content-Type: application/json' \
  -H 'X-Service-Key: dev-local-service-key-change-me' \
  -d '{"access_token":"<access_token>"}' | jq .
```

Wrong service key → **403**. Bad or expired JWT → **401**.

## What is not built yet

Google Sign-In → JWT exchange is planned next. Until then, use `dev-login` locally only.
