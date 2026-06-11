"""Wrap handlers registered through ``authuser_*`` on :class:`~core.http.contracts.register_route_contract.ApplicationRouteSink`.

Before the inner handler runs, we require a valid Bearer access JWT. On success we set
``g.auth_user_id`` and ``g.auth_claims``. On failure we return JSON 401 and do not call the route.
"""

from __future__ import annotations

import logging
from typing import Callable

from flask import Response, g, request
from jwt.exceptions import ExpiredSignatureError, InvalidTokenError

from core.auth import token_service
from core.http.response.response import json_error

logger = logging.getLogger(__name__)


def _extract_bearer_token() -> str | None:
    auth = request.headers.get("Authorization")
    if auth is None or not auth.lower().startswith("bearer "):
        return None
    token = auth[7:].strip()
    return token or None


def authuser_guard(inner: Callable[[], Response]) -> Callable[[], Response]:
    def wrapped() -> Response:
        token = _extract_bearer_token()
        if token is None:
            logger.info("auth_failure reason=missing_bearer path=%s", request.path)
            return json_error(
                code="unauthorized",
                message="Bearer token required",
                status=401,
            )
        try:
            ctx = token_service.verify_access(token)
        except ExpiredSignatureError:
            return json_error(
                code="token_expired",
                message="Access token expired",
                status=401,
            )
        except InvalidTokenError:
            return json_error(
                code="invalid_token",
                message="Invalid access token",
                status=401,
            )

        g.auth_user_id = ctx.user_id
        g.auth_claims = ctx.claims
        return inner()

    return wrapped
