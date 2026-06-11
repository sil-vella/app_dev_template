"""Production runtime helpers: env-driven thresholds and Flask observability hooks."""

from __future__ import annotations

import logging
import os
import time
from typing import TYPE_CHECKING

from flask import g, request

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


def configure_production(app: Flask) -> None:
    """Register slow-request logging and safe 500 handling on [app]."""
    if getattr(app, "_wf_production_configured", False):
        return
    app._wf_production_configured = True  # type: ignore[attr-defined]

    @app.before_request
    def _record_request_start() -> None:
        g._wf_request_start = time.perf_counter()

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

    @app.errorhandler(500)
    def _handle_internal_error(err: Exception) -> Response:
        logger.error(
            "internal_error type=%s path=%s",
            type(err).__name__,
            request.path,
        )
        if log_tracebacks_enabled():
            logger.exception("internal_error traceback")
        return json_error(
            code="internal_error",
            message="Internal server error",
            status=500,
        )
