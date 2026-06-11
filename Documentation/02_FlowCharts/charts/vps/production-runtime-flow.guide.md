# Production runtime flow

This chart shows how **python_base_05** runs on a VPS or in Docker: Gunicorn workers, health checks, optional Redis cache, and how clients reach Flask.

## Who talks to whom

- **Flutter app** → nginx (HTTPS) → Flask on port **5001**
- **Dart server** → Flask **directly** on internal `/service/*` routes (not through public nginx)
- **Docker** pings `GET /health` to know the container is alive

## Gunicorn and the Flask app

Production does **not** use `flask run`. Instead:

1. **Gunicorn** starts worker processes (`GUNICORN_WORKERS`, `GUNICORN_THREADS`).
2. Each worker loads `wsgi:app`, which calls `createHttpHandler()`.
3. `configure_production()` adds slow-request logging and a safe JSON 500 handler.

Tune workers and timeouts in `.env.prod` — see [PRODUCTION_SYSTEM.md](../../../VPS/PRODUCTION_SYSTEM.md).

## Health endpoints

| URL | Tier | Use |
|-----|------|-----|
| `GET /health` | Public | Load balancers, Docker `HEALTHCHECK` |
| `GET /service/health` | Service | Dart / internal checks with `X-Service-Key` |

```bash
curl -s http://127.0.0.1:5001/health | jq .
```

## Redis read cache (optional)

When `WF_TEMPLATE_REDIS_READ_CACHE_ENABLED=true`, Flask can cache **read-only** GET responses in Redis. The demo route is `GET /example/cached`.

```bash
# First call — may miss cache
curl -s http://127.0.0.1:5001/example/cached | jq .

# Second call within TTL — same generated_at when cache is on
curl -s http://127.0.0.1:5001/example/cached | jq .
```

Locally, leave cache **off** unless Redis is running (`WF_TEMPLATE_REDIS_READ_CACHE_ENABLED=false` in `.env.local`).

## Docker quick start

```bash
cp .env.prod.sample .env.prod
# Edit secrets, then:
docker compose -f docker/docker-compose.yml up -d wf_template_flask
docker compose -f docker/docker-compose.yml logs -f wf_template_flask
```

Flask compose service loads `../.env.prod` via `env_file`.

## Logs to watch

```bash
# Slow requests (default ≥ 5000 ms)
docker compose logs wf_template_flask 2>&1 | grep slow_request

# Auth issues (never log raw tokens)
docker compose logs wf_template_flask 2>&1 | grep auth_failure
```
