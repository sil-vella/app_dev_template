"""Shared-secret check for server-to-server calls on ``/service/*``.

Other services (e.g. your Dart backend) send the same secret you put in
``SERVICE_TOKEN`` using the ``X-Service-Token`` header. No JWT, no DB — just
one string compared in constant time.
"""
import hmac
import os

from flask import Blueprint, jsonify, request

_ENV = "SERVICE_TOKEN"
_HEADER = "X-Service-Token"


def register_service_token_guard(bp: Blueprint) -> None:
    """Attach a ``before_request`` hook so every route on *bp* needs a valid token."""

    @bp.before_request
    def _require_service_token():
        expected = os.environ.get(_ENV, "").strip()
        if not expected:
            return (
                jsonify(
                    error="service_token_not_configured",
                    message=f"Set {_ENV} in the environment.",
                ),
                503,
            )

        got = (request.headers.get(_HEADER) or "").encode()
        want = expected.encode()
        if len(got) != len(want) or not hmac.compare_digest(got, want):
            return (
                jsonify(
                    error="unauthorized",
                    message="Invalid or missing service token.",
                ),
                401,
            )

        return None
