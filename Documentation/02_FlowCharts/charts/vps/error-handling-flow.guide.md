# Error handling flow

This chart shows how **wf_template** turns failures into one JSON shape on HTTP and WebSocket, splits **core** vs **module** error codes, and how the Flutter app decides what to do next.

## One envelope everywhere

Success and failure use the same JSON on REST and WebSocket:

```json
{ "ok": false, "error": { "code": "token_expired", "message": "Access token expired" } }
```

HTTP also sets a status code (401, 404, 500, …). WebSocket sends the same body as a **frame** — clients must read `error.code`, not status alone.

## Two tiers of error codes

| Tier | Where defined | Code shape | Example |
|------|---------------|------------|---------|
| **Core** | `core/errors/error_codes.*` | short snake_case | `token_expired`, `not_found` |
| **Module** | `modules/{x}/{x}_errors.*` | `{module}/{reason}` | `ws/demo_room/not_implemented` |

Modules register codes at startup through `ModuleErrorRegistrar` (same moment as routes and WS channels in `module_registry`).

Handlers raise `AppError(spec)` — never inline `"some_random_code"` strings.

## Server flow

1. **HTTP** — `authuser_guard` / `service_guard` call shared `verify_*` helpers → `AppError` → JSON response. Dart wraps the app in `errorMiddleware` for uncaught errors.
2. **WebSocket** — dispatcher runs auth handshake with the same verify helpers; channel handlers raise `AppError`; fatal auth errors close the socket after the error frame.
3. **500** — Flask `@app.errorhandler(500)` and Dart middleware map unknown exceptions to `internal_error`.

Structured logs use `code=` and `reason=` — never JWT or service keys.

## Flutter client

`ApiError.fromEnvelope` parses the wire format. `error_policy.dart` maps **core** codes to actions:

| Code | HTTP action | WebSocket action |
|------|-------------|------------------|
| `token_expired` | refresh token, retry | reconnect with new token |
| `unauthorized` / `invalid_token` | re-login | reconnect / re-auth |
| `internal_error` | retry with backoff | reconnect |
| Module codes (e.g. `ws/demo_room/not_implemented`) | show message | show message |

Full catalog and grep cheat sheet: [ERROR_SYSTEM.md](../../../VPS/ERROR_SYSTEM.md).

## Try it locally

```bash
# Missing Bearer on protected route → unauthorized
curl -s http://127.0.0.1:5000/authuser/user/profile | jq .

# Unknown route → not_found
curl -s http://127.0.0.1:5000/public/does-not-exist | jq .

# WS demo room stub → module code ws/demo_room/not_implemented
# (connect via Flutter /ws-demo screen or wscat to /ws/public)
```

Related: [SECURITY_SYSTEM.md](../../../VPS/SECURITY_SYSTEM.md) (auth codes), [ws-system-flow](ws-system-flow.html) (WebSocket tiers).
