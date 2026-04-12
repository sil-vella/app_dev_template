"""Requires ``X-Service-Key`` for service-to-service routes."""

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
