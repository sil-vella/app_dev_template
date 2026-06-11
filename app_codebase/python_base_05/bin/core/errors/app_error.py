"""AppError — raise in handlers; convert to HTTP or WS envelope."""

from __future__ import annotations

from flask import Response

from core.errors.error_spec import ErrorSpec
from core.http.response.response import json_error
from core.ws.response.ws_response import encode_error


class AppError(Exception):
    def __init__(self, spec: ErrorSpec, *, message: str | None = None) -> None:
        self.spec = spec
        self.message = message or spec.message
        super().__init__(self.message)

    @property
    def code(self) -> str:
        return self.spec.code

    def to_http_response(self) -> Response:
        return json_error(
            code=self.code,
            message=self.message,
            status=self.spec.http_status,
        )

    def to_ws_frame(self) -> str:
        return encode_error(code=self.code, message=self.message)
