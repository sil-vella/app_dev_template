"""Requires ``Authorization: Bearer <token>`` for authuser routes."""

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
