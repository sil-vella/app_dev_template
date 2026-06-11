# wf_template — Security system

Technical guide for authentication, secrets, and route tiers on **python_base_05** (Flask) and **dart_bkend_base_02** (Shelf). For secrets setup in plain language, see [wfsecrets.md](../00_System_Wide/wfsecrets.md). For runtime ops, see [PRODUCTION_SYSTEM.md](PRODUCTION_SYSTEM.md). Auth failure JSON codes (`unauthorized`, `token_expired`, …) are catalogued in [ERROR_SYSTEM.md](ERROR_SYSTEM.md).

## Threat model

| Traffic | Path | Protection |
|---------|------|------------|
| Mobile / web app | nginx → Flask public + `/authuser/*` | TLS at nginx; Bearer JWT on authuser |
| Dart game server | internal → Flask `/service/*` | `X-Service-Key` + not in public nginx |
| Health probes | `GET /health` | Public, no secrets |

Assume anything on **public** tier is internet-facing. **Service** tier must never be exposed on public nginx.

## Route tiers

| Tier | Prefix | Guard |
|------|--------|--------|
| Public | `/` | None |
| Auth user | `/authuser/...` | Valid access JWT (HS256) |
| Service | `/service/...` | `X-Service-Key` matches `SERVICE_KEY` |

Register service paths **without** the `/service` prefix (e.g. `/auth/validate` → `POST /service/auth/validate`).

### Auth endpoints

| Method | Path | Tier | Purpose |
|--------|------|------|---------|
| POST | `/public/auth/dev-login` | public | Local only (`WF_TEMPLATE_ALLOW_DEV_LOGIN=true`) |
| POST | `/public/auth/refresh` | public | Exchange refresh JWT for access JWT |
| POST | `/service/auth/validate` | service | Dart validates a user access token |

**Never cache:** `/health`, `/service/health`, `/service/auth/validate`, auth POSTs.

## JWT

- Algorithm: **HS256**
- Access: `JWT_SECRET`, `typ=access`, claim `sub` = user id
- Refresh: `JWT_REFRESH_SECRET`, `typ=refresh`
- Expiry: `JWT_ACCESS_EXPIRES_SECONDS`, `JWT_REFRESH_EXPIRES_SECONDS`

Guards set `g.auth_user_id` (Flask) or `Request.context` (Dart) after verification.

## Environment variables

| Variable | Local (`.env.local`) | Prod (`.env.prod`) |
|----------|----------------------|---------------------|
| `WF_TEMPLATE_ENV` | `local` | `production` |
| `JWT_SECRET` | dev placeholder | strong random |
| `JWT_REFRESH_SECRET` | dev placeholder | different strong random |
| `SERVICE_KEY` | dev shared key | strong random |
| `WF_TEMPLATE_ALLOW_DEV_LOGIN` | `true` | `false` |
| `CORS_ALLOWED_ORIGINS` | localhost origins | your HTTPS origin(s) |
| `FLASK_DEBUG` | `0` | `0` (required) |

Copy from [`.env.local.sample`](../../.env.local.sample) / [`.env.prod.sample`](../../.env.prod.sample). **Never commit** `.env.local` or `.env.prod`.

## Fail-closed startup

When `WF_TEMPLATE_ENV=production`:

- App refuses to start if `JWT_SECRET`, `JWT_REFRESH_SECRET`, or `SERVICE_KEY` is missing or still a placeholder (`change-me`, `REPLACE_WITH`).
- `FLASK_DEBUG=1` is rejected.

## Docker

[`docker/docker-compose.yml`](../../docker/docker-compose.yml) loads `../.env.prod` for `wf_template_flask`. Copy `.env.prod.sample` → `.env.prod` on the VPS before `docker compose up`.

For production, do not publish Mongo/Redis ports on the public host; use internal Docker network only (override in your VPS compose profile).

## CORS and headers (Flask)

- `CORS_ALLOWED_ORIGINS`: comma-separated list; preflight `OPTIONS` supported when origin matches.
- Response headers: `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`.

## Secret rotation

1. Generate new `JWT_SECRET` / `JWT_REFRESH_SECRET` / `SERVICE_KEY`.
2. Update `.env.prod` on VPS and Dart/Flask containers.
3. Redeploy; existing tokens become invalid (users re-login / refresh fails).
4. Coordinate `SERVICE_KEY` with Dart container env.

## Incident debugging

```bash
docker compose -f docker/docker-compose.yml logs wf_template_flask 2>&1 | grep -E 'auth_failure|invalid_token|token_expired|invalid_service_key'
```

Never log or paste raw tokens in tickets or chat.

## Charts

- [Security auth flow — diagram](../02_FlowCharts/charts/vps/security-auth-flow.html) · [plain English guide](../02_FlowCharts/charts/vps/security-auth-flow.guide.html)
- Run `python3 automation/local/build_nav_and_charts.py` after editing `.mmd` or `.guide.md` sources

## Next (out of scope)

- Google Sign-In → JWT exchange (`GOOGLE_CLIENT_ID` in Flutter env)
- Email/password login
- Rate limiting middleware on `/public/auth/*`
- nginx TLS config in repo
