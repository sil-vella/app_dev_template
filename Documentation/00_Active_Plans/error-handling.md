# Error handling — implementation checklist

Living plan for system-wide error handling. Canonical doc: [ERROR_SYSTEM.md](../VPS/ERROR_SYSTEM.md). Chart: [error-handling-flow](../02_FlowCharts/charts/vps/error-handling-flow.html).

## Done

- [x] Core `ErrorSpec` + catalog in Python, Dart, Flutter parse layer
- [x] `ModuleErrorRegistrar` + `register_application_errors()` in `module_registry`
- [x] `AppError` → HTTP response / WS frame helpers
- [x] `verify_access` / `verify_service_key` shared by HTTP guards and WS auth
- [x] Dart `errorMiddleware`; Flask `@app.errorhandler(AppError)`
- [x] WS dispatcher: `AppError` from handlers; removed `_ws_send_error` hack
- [x] Demo module: `ws/demo_room/not_implemented`
- [x] Flutter `ApiError`, `error_policy`, `WsClient` wired
- [x] Unit tests (Python, Dart, Flutter)
- [x] ERROR_SYSTEM.md + flow chart + guide

## Deferred

- [ ] Full HTTP client interceptor + token refresh (auth-match / session coordinator plan)
- [ ] Module-specific Flutter UI handlers for namespaced codes
- [ ] Rate-limit code `rate_limited` when flask-limiter lands
- [ ] i18n for user-facing messages
- [ ] Optional JSON manifest export of registered module codes in dev
- [ ] WS max parse violations before close (v2)

## Out of scope

- Problem Details RFC 7807
- Sentry/OpenTelemetry hooks (add at infrastructure layer later)
