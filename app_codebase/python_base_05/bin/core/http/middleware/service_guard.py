"""Wrap handlers registered through ``service_*`` on :class:`~core.http.contracts.register_route_contract.ApplicationRouteSink`.

Before the inner handler runs, we require a non-empty ``X-Service-Key`` header (for calls from
other backends or internal jobs). If it is missing, we return JSON with HTTP 403 and skip the
handler. Otherwise the inner handler runs as usual.
"""

from typing import Callable

from flask import Response, request

from core.http.response.response import json_error


def service_guard(inner: Callable[[], Response]) -> Callable[[], Response]:
    def wrapped() -> Response:
        key = request.headers.get("X-Service-Key")
        if key is None or key == "":
            return json_error(
                code="forbidden",
                message="Service key required",
                status=403,
            )
        return inner()

    return wrapped
