"""Shared JSON envelope for all HTTP responses."""

import json
from typing import Any, Mapping

from flask import Response

from core.http.contracts.response_contract import HttpResponseContract


def json_success_body(data: object | None) -> dict[str, Any]:
    return {"ok": True, "data": data}


def json_error_body(*, code: str, message: str) -> dict[str, Any]:
    return {"ok": False, "error": {"code": code, "message": message}}


def json_ok(data: object | None, *, status: int = 200) -> Response:
    body: Mapping[str, Any] = json_success_body(data)
    return Response(
        json.dumps(body),
        status=status,
        mimetype="application/json; charset=utf-8",
    )


def json_error(*, code: str, message: str, status: int = 400) -> Response:
    body = json_error_body(code=code, message=message)
    return Response(
        json.dumps(body),
        status=status,
        mimetype="application/json; charset=utf-8",
    )


class JsonHttpResponses:
    """Default ``HttpResponseContract`` for composition root wiring."""

    def json_ok(self, data: object | None, *, status: int = 200) -> Response:
        return json_ok(data, status=status)

    def json_error(self, *, code: str, message: str, status: int = 400) -> Response:
        return json_error(code=code, message=message, status=status)


http_responses: HttpResponseContract = JsonHttpResponses()
