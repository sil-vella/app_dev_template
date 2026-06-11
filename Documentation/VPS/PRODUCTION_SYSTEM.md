# wf_template — Production system (Flask)

Operational guide for running **python_base_05** behind Gunicorn on a VPS or in Docker. For authentication and secrets, see [SECURITY_SYSTEM.md](SECURITY_SYSTEM.md) and [wfsecrets.md](../00_System_Wide/wfsecrets.md). For error envelopes and 500 handling, see [ERROR_SYSTEM.md](ERROR_SYSTEM.md). For the visual overview, open the flowchart (see [Charts](#charts) below) or run **`wfcharts`** from the project root.

## Architecture

```text
Flutter (wf_template)  →  nginx  →  Flask :5001  (REST + /ws/* WebSocket)
                         └──→  Dart :8080  (REST + /ws/* — primary game realtime)
Dart container           →  Flask :5001  (internal /service/* — not in public nginx logs)
```

Flask is the **REST, WebSocket (app-wide), and service-tier API**. Dart is a separate process with the same WS protocol; production hardening in this doc targets Flask worker capacity, health checks, WebSocket upgrades, and request observability.

## Code layout

| Piece | Path |
|--------|------|
| WSGI entry | `app_codebase/python_base_05/bin/wsgi.py` |
| Gunicorn config | `app_codebase/python_base_05/gunicorn.conf.py` |
| Production hooks | `app_codebase/python_base_05/bin/core/utils/prod_runtime.py` |
| Error catalog | `app_codebase/python_base_05/bin/core/errors/` — see [ERROR_SYSTEM.md](ERROR_SYSTEM.md) |
| Read-through cache | `app_codebase/python_base_05/bin/core/cache/` (`ReadCacheContract`, `read_cache` singleton) |
| Example cached route | `GET /example/cached` → `modules/example/example_service.py` |
| WebSocket core | `app_codebase/python_base_05/bin/core/ws/` (Flask-Sock, `/ws/public`, `/ws/authuser`, `/ws/service`) |
| WS demo channels | `app_codebase/python_base_05/bin/modules/ws/` |
| Docker image | `app_codebase/python_base_05/Dockerfile` |
| Compose service | `docker/docker-compose.yml` → `wf_template_flask` |

## Health endpoints

| URL | Tier | Purpose |
|-----|------|---------|
| `GET /health` | public | Docker `HEALTHCHECK`, deploy gates, load balancers |
| `GET /service/health` | service (`X-Service-Key`) | Internal checks from Dart or ops |

Register service routes with path **`/health`** only; the framework mounts them under **`/service`**.

## Gunicorn defaults

| Setting | Default | Env override |
|---------|---------|----------------|
| Workers | 2 | `GUNICORN_WORKERS` |
| Threads per worker | 4 | `GUNICORN_THREADS` |
| Worker class | `gevent` | `GUNICORN_WORKER_CLASS` (use `gevent` for WebSocket; `gthread` is REST-only) |
| Timeout | 60s | `GUNICORN_TIMEOUT` |
| Worker recycle | 1000 ± jitter | `GUNICORN_MAX_REQUESTS`, `GUNICORN_MAX_REQUESTS_JITTER` |
| Bind | `0.0.0.0:$PORT` | `PORT` (default **5001** in Docker) |
| `preload_app` | `false` | Safer with multiple workers |

Container command:

```bash
gunicorn -c ../gunicorn.conf.py wsgi:app
```

(run with `WORKDIR` = `bin/`)

Access logs go to **stdout** with `duration_us=%(D)s` per request.

## WebSocket (Flask)

| URL | Tier | Notes |
|-----|------|-------|
| `/ws/public` | public | Auto-connected; demo `ping`/`pong` |
| `/ws/authuser` | authuser | First JSON frame: `{type: "auth", channel: "system", payload: {access_token}}` |
| `/ws/service` | service | First frame: `service_key` in payload |

Requires **gevent** Gunicorn workers (default in `gunicorn.conf.py`). nginx must pass `Upgrade` and `Connection` headers on `/ws/*` with a long read timeout (e.g. 3600s).

See [ws-system active plan](../00_Active_Plans/ws-system.md) and [WS flowchart guide](../02_FlowCharts/charts/vps/ws-system-flow.guide.html).

## Observability

| Signal | Mechanism |
|--------|-----------|
| Slow requests | `[WARNING] slow_request …` when duration ≥ `SLOW_REQUEST_THRESHOLD_MS` (default **5000**) |
| HTTP 500 | Logs error type + path; full traceback only if `LOG_TRACEBACKS=true` |
| Worker hangs | Gunicorn `WORKER TIMEOUT` in container logs |
| Metrics CIDR | `METRICS_ALLOWED_CIDRS` reserved for a future `/metrics` route |
| Redis cache miss / errors | `redis_read_cache_fail_open` WARNING; handler still returns data via loader |

## Redis read-through cache

Shared across all Gunicorn workers via `wf_template_redis`. Feature code uses `read_cache.get_or_load(key, ttl_seconds, loader)` from service modules — not the HTTP router.

| Variable | Default | Purpose |
|----------|---------|---------|
| `WF_TEMPLATE_REDIS_READ_CACHE_ENABLED` | `false` | `true` → `RedisReadCache`; `false` → `NoOpReadCache` |
| `REDIS_HOST` | `127.0.0.1` | Docker: `wf_template_redis` |
| `REDIS_PORT` | `6379` | Host via compose map: `6380` |
| `WF_TEMPLATE_REDIS_KEY_PREFIX` | `wf_template:cache:` | Prepended to every logical key |
| `WF_TEMPLATE_CACHE_EXAMPLE_TTL` | `60` | TTL for `GET /example/cached` only |
| `REDIS_PASSWORD` | (unset) | Optional |

**Fail-open:** if Redis is down, the loader runs and the request succeeds (warning logged).

**Do not cache:** `/health`, `/service/health`, and future auth-validation POSTs.

### Example route

```bash
curl -s http://127.0.0.1:5001/example/cached | jq .
```

Call twice within `WF_TEMPLATE_CACHE_EXAMPLE_TTL`: `generated_at` should match when cache is enabled. With `WF_TEMPLATE_REDIS_READ_CACHE_ENABLED=false`, `generated_at` changes every request and `cache_enabled` is `false`.

### Adding a new cache

1. Add a service function under `modules/<feature>/`.
2. Call `read_cache.get_or_load("your:logical:key", ttl_seconds, loader)`.
3. Call `read_cache.delete("your:logical:key")` when source data changes.

## Tuning (VPS / compose env)

```env
PORT=5001
GUNICORN_WORKERS=2
GUNICORN_THREADS=4
GUNICORN_TIMEOUT=60
SLOW_REQUEST_THRESHOLD_MS=5000
LOG_TRACEBACKS=false
METRICS_ALLOWED_CIDRS=127.0.0.1,172.16.0.0/12
WF_TEMPLATE_REDIS_READ_CACHE_ENABLED=true
REDIS_HOST=wf_template_redis
REDIS_PORT=6379
WF_TEMPLATE_REDIS_KEY_PREFIX=wf_template:cache:
WF_TEMPLATE_CACHE_EXAMPLE_TTL=60
```

## Local development vs production

| Mode | How to run |
|------|------------|
| **Debug (VS Code)** | `Flask Local Debug` in `.vscode/launch.json` → `app.py` / `app.run()` |
| **Production-like** | `docker compose -f docker/docker-compose.yml up wf_template_flask --build` |

Dev server does **not** use Gunicorn; production hooks (`slow_request`, 500 handler) still apply whenever `createHttpHandler()` runs (including `wsgi:app`).

## Incident debugging (cheat sheet)

From the host or VPS:

```bash
docker compose -f docker/docker-compose.yml logs wf_template_flask
```

Useful greps:

```bash
docker compose -f docker/docker-compose.yml logs wf_template_flask 2>&1 | grep -E 'WORKER TIMEOUT|slow_request|internal_error'
docker compose -f docker/docker-compose.yml logs wf_template_flask 2>&1 | grep '/health'
```

If health checks fail, confirm `GET /health` returns JSON `{"ok":true,"data":{"status":"up"}}` inside the container.

## Charts

This repo documents system flows as **Mermaid** sources under `Documentation/02_FlowCharts/charts/`. HTML is generated by:

```bash
python3 automation/local/build_nav_and_charts.py
```

Then open the index (or use **`wfcharts`** when CWD is the project root):

- **WebSocket system flow:** [diagram](../02_FlowCharts/charts/vps/ws-system-flow.html) · [plain English guide](../02_FlowCharts/charts/vps/ws-system-flow.guide.html)
- **Production runtime flow:** [diagram](../02_FlowCharts/charts/vps/production-runtime-flow.html) · [plain English guide](../02_FlowCharts/charts/vps/production-runtime-flow.guide.html)
- **Security auth flow:** [diagram](../02_FlowCharts/charts/vps/security-auth-flow.html) · [plain English guide](../02_FlowCharts/charts/vps/security-auth-flow.guide.html)
- **Index:** [02_FlowCharts/index.html](../02_FlowCharts/index.html)

After adding or editing `.mmd` files, re-run the build script so nav and HTML stay in sync.

## Not in this template yet

Bring these from a hardened product fork when you need them:

- Versioned image tags + deploy playbooks with post-deploy health assert
- App `/metrics` endpoint with CIDR restriction
- Catalog hot-reload and game-specific `/service/*` routes
