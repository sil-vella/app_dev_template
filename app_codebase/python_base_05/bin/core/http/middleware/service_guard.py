"""Wrap handlers registered through ``service_*`` on :class:`~core.http.contracts.register_route_contract.ApplicationRouteSink`.

Before the inner handler runs, we require ``X-Service-Key`` to match ``SERVICE_KEY`` from the
environment (constant-time compare). If it is missing or wrong, we return JSON 403.
"""

from __future__ import annotations

import logging
from typing import Callable

from flask import Response, request

from core.auth.auth_config import is_production, service_key
from core.auth.secret_compare import secrets_equal
from core.http.response.response import json_error

logger = logging.getLogger(__name__)


def service_guard(inner: Callable[[], Response]) -> Callable[[], Response]:
    def wrapped() -> Response:
        provided = request.headers.get("X-Service-Key") or ""
        expected = service_key()
        if is_production() and not expected:
            logger.error("auth_failure reason=service_key_not_configured path=%s", request.path)
            return json_error(
                code="forbidden",
                message="Service authentication unavailable",
                status=403,
            )
        if not provided or not expected or not secrets_equal(provided, expected):
            logger.info("auth_failure reason=invalid_service_key path=%s", request.path)
            return json_error(
                code="forbidden",
                message="Service key required",
                status=403,
            )
        return inner()

    return wrapped
