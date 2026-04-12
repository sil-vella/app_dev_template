"""HTTP JSON response surface for feature modules (implementation lives under ``core/http/response/``)."""

from typing import Protocol

from flask import Response


class HttpResponseContract(Protocol):
    """Build JSON envelope responses; wired by composition root, not imported from ``response``."""

    def json_ok(self, data: object | None, *, status: int = 200) -> Response: ...

    def json_error(self, *, code: str, message: str, status: int = 400) -> Response: ...
