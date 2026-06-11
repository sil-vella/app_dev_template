"""Production runtime helpers: env-driven thresholds and Flask observability hooks."""

from __future__ import annotations

import logging
import os
import time
from typing import TYPE_CHECKING

from flask import Response, g, request

from core.auth.auth_config import cors_allowed_origins
from core.errors.app_error import AppError
from core.errors.error_codes import INTERNAL_ERROR
from core.http.response.response import json_error

if TYPE_CHECKING:
    from flask import Flask, Response

logger = logging.getLogger(__name__)


def slow_request_threshold_ms() -> int:
    """Log a warning when a request exceeds this duration (default 5s)."""
    return int(os.environ.get("SLOW_REQUEST_THRESHOLD_MS", "5000"))


def log_tracebacks_enabled() -> bool:
    """When true, 500 handlers emit full tracebacks (break-glass debugging)."""
    return os.environ.get("LOG_TRACEBACKS", "").lower() in ("1", "true", "yes")


def metrics_allowed_cidrs() -> tuple[str, ...]:
    """CIDR allowlist for /metrics when exposed (future use)."""
    raw = os.environ.get("METRICS_ALLOWED_CIDRS", "127.0.0.1,172.16.0.0/12")
    return tuple(part.strip() for part in raw.split(",") if part.strip())


def _matching_cors_origin() -> str | None:
    origin = request.headers.get("Origin")
    if not origin:
        return None
    allowed = cors_allowed_origins()
    if origin in allowed:
        return origin
    return None


def _apply_cors_headers(response: Response) -> Response:
    origin = _matching_cors_origin()
    if origin:
        response.headers["Access-Control-Allow-Origin"] = origin
        response.headers["Vary"] = "Origin"
        response.headers["Access-Control-Allow-Headers"] = (
            "Authorization, Content-Type, X-Service-Key"
        )
        response.headers["Access-Control-Allow-Methods"] = (
            "GET, POST, PUT, DELETE, OPTIONS"
        )
    return response


def configure_production(app: Flask) -> None:
    """Register slow-request logging and safe 500 handling on [app]."""
    if getattr(app, "_wf_production_configured", False):
        return
    app._wf_production_configured = True  # type: ignore[attr-defined]

    @app.before_request
    def _handle_cors_preflight() -> Response | None:
        if request.method != "OPTIONS":
            return None
        origin = _matching_cors_origin()
        if not origin:
            return None
        response = Response(status=204)
        return _apply_cors_headers(response)

    @app.before_request
    def _record_request_start() -> None:
        g._wf_request_start = time.perf_counter()

    @app.after_request
    def _security_headers(response: Response) -> Response:
        response.headers["X-Content-Type-Options"] = "nosniff"
        response.headers["X-Frame-Options"] = "DENY"
        response.headers["Referrer-Policy"] = "strict-origin-when-cross-origin"
        return _apply_cors_headers(response)

    @app.after_request
    def _log_slow_request(response: Response) -> Response:
        start = getattr(g, "_wf_request_start", None)
        if start is not None:
            elapsed_ms = (time.perf_counter() - start) * 1000.0
            threshold = slow_request_threshold_ms()
            if elapsed_ms >= threshold:
                logger.warning(
                    "slow_request method=%s path=%s status=%s duration_ms=%.2f",
                    request.method,
                    request.path,
                    response.status_code,
                    elapsed_ms,
                )
        return response

    @app.errorhandler(AppError)
    def _handle_app_error(err: AppError) -> Response:
        logger.info("app_error code=%s path=%s", err.code, request.path)
        return err.to_http_response()

    @app.errorhandler(500)
    def _handle_internal_error(err: Exception) -> Response:
        logger.error(
            "internal_error type=%s path=%s",
            type(err).__name__,
            request.path,
        )
        if log_tracebacks_enabled():
            logger.exception("internal_error traceback")
        return AppError(INTERNAL_ERROR).to_http_response()
