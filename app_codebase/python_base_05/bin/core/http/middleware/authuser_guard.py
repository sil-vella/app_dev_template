"""Wrap handlers registered through ``authuser_*`` on :class:`~core.http.contracts.register_route_contract.ApplicationRouteSink`.

Before the inner handler runs, we require an ``Authorization`` header that starts with
``Bearer `` (case-insensitive). If it is missing or malformed, we return JSON with HTTP 401 and do
not call the route. If it passes, the request continues unchanged to the inner handler.
"""

from typing import Callable

from flask import Response, request

from core.http.response.response import json_error


def authuser_guard(inner: Callable[[], Response]) -> Callable[[], Response]:
    def wrapped() -> Response:
        auth = request.headers.get("Authorization")
        if auth is None or not auth.lower().startswith("bearer "):
            return json_error(
                code="unauthorized",
                message="Bearer token required",
                status=401,
            )
        return inner()

    return wrapped
