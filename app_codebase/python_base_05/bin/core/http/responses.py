"""Single JSON envelope for every HTTP API response.

Shape::

    Success: { "ok": true,  "data": <any|null>, "error": null }
    Failure: { "ok": false, "data": null,       "error": { "code": str, "message": str [, "details": any] } }

All feature modules and routers should return :func:`api_success` / :func:`api_error`
(or rely on :func:`register_error_handlers` for uncaught and Werkzeug HTTP errors).
"""
from __future__ import annotations

from typing import Any

from flask import Flask, Response, jsonify
from werkzeug.exceptions import HTTPException

_HTTP_CODE_TO_ERROR = {
    400: "bad_request",
    401: "unauthorized",
    403: "forbidden",
    404: "not_found",
    405: "method_not_allowed",
    408: "request_timeout",
    409: "conflict",
    422: "unprocessable_entity",
    429: "too_many_requests",
    500: "internal_error",
    502: "bad_gateway",
    503: "service_unavailable",
    504: "gateway_timeout",
}


def api_success(data: Any = None, *, status: int = 200) -> tuple[Response, int]:
    """Return a successful JSON response with the shared envelope."""
    return (
        jsonify({"ok": True, "data": data, "error": None}),
        status,
    )


def api_error(
    code: str,
    message: str,
    *,
    status: int = 400,
    details: Any = None,
) -> tuple[Response, int]:
    """Return an error JSON response with the shared envelope."""
    err: dict[str, Any] = {"code": code, "message": message}
    if details is not None:
        err["details"] = details
    return (
        jsonify({"ok": False, "data": None, "error": err}),
        status,
    )


def register_error_handlers(app: Flask) -> None:
    """Map Werkzeug/Flask HTTP errors and uncaught exceptions to :func:`api_error`."""

    @app.errorhandler(HTTPException)
    def _http_exception(e: HTTPException) -> tuple[Response, int]:
        code_str = _HTTP_CODE_TO_ERROR.get(e.code or 500, "http_error")
        msg = (e.description or e.name or "").strip()
        return api_error(code_str, msg, status=e.code or 500)

    @app.errorhandler(Exception)
    def _unexpected(_e: Exception) -> tuple[Response, int]:
        # HTTPException is handled by _http_exception (more specific).
        return api_error(
            "internal_error",
            "An unexpected error occurred.",
            status=500,
        )
