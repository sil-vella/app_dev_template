# wfsecrets — Environment files and secrets

A plain-language guide to **where secrets live** and **how to use them** with `wfrun`, Flask debug, and Docker.

## Two files, two environments

| File | When | Used by |
|------|------|---------|
| **`.env.local`** | Development on your machine | `wfrun` (local), VS Code Flask debug, local Dart runs |
| **`.env.prod`** | VPS / production | `wfrun` (prod), Docker Compose (`wf_template_flask`) |

**Never commit** `.env.local` or `.env.prod`. They are gitignored.

**Do commit** the samples:

- [`.env.local.sample`](../../.env.local.sample) — copy to `.env.local`
- [`.env.prod.sample`](../../.env.prod.sample) — copy to `.env.prod` on the server

## Setup (first time)

```bash
cd /path/to/app_dev
cp .env.local.sample .env.local
# Edit .env.local — keep dev placeholders or set your own dev secrets
```

On the VPS:

```bash
cp .env.prod.sample .env.prod
# Fill every REPLACE_WITH_* value with strong random strings
```

Generate random secrets:

```bash
openssl rand -hex 32
```

## What each secret does

| Variable | One-line purpose |
|----------|------------------|
| `WF_TEMPLATE_ENV` | `local` vs `production` — production turns on strict checks |
| `JWT_SECRET` | Signs **access** tokens (mobile app sends these as `Bearer …`) |
| `JWT_REFRESH_SECRET` | Signs **refresh** tokens (get a new access token) |
| `SERVICE_KEY` | Shared password between **Dart** and Flask for `/service/*` routes |
| `WF_TEMPLATE_ALLOW_DEV_LOGIN` | `true` only on local — enables test login without Google |
| `REDIS_PASSWORD` | Redis password on production (optional locally) |
| `CORS_ALLOWED_ORIGINS` | Which web origins may call the API from a browser |

## Test login locally (until Google Sign-In ships)

With `WF_TEMPLATE_ALLOW_DEV_LOGIN=true` in `.env.local`:

```bash
# Start Flask (VS Code "Flask Local Debug" or python app.py with env loaded)
curl -s -X POST http://127.0.0.1:5000/public/auth/dev-login \
  -H 'Content-Type: application/json' \
  -d '{"user_id":"test-user-1"}' | jq .
```

Use the returned `access_token`:

```bash
curl -s http://127.0.0.1:5000/authuser/user/profile \
  -H "Authorization: Bearer <access_token>" | jq .
```

## Rules

- Do **not** paste secrets in chat, email, or tickets.
- Do **not** use prod secrets on your laptop.
- Do **not** set `WF_TEMPLATE_ALLOW_DEV_LOGIN=true` on the VPS.
- Do **not** set `FLASK_DEBUG=1` when `WF_TEMPLATE_ENV=production`.

## More detail

- Technical security doc: [SECURITY_SYSTEM.md](../VPS/SECURITY_SYSTEM.md)
- Production runtime: [PRODUCTION_SYSTEM.md](../VPS/PRODUCTION_SYSTEM.md)
- Flowchart: [security-auth-flow.html](../02_FlowCharts/charts/vps/security-auth-flow.html) (or run **`wfcharts`**)
