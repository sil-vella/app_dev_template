"""Enforce that ``/authuser/*`` requests carry a user session token (Bearer).

This is the tier contract: the authuser surface is not anonymous. Replace or
extend the inner check later (e.g. JWT signature verification, revocation)
without changing how feature modules register routes.
"""
from flask import Blueprint, request

from core.http.responses import api_error


def register_auth_user_guard(bp: Blueprint) -> None:
    """Require ``Authorization: Bearer <token>`` on every ``/authuser/*`` route."""

    @bp.before_request
    def _require_bearer():
        auth = request.headers.get("Authorization", "")
        if not auth.startswith("Bearer "):
            return api_error(
                "unauthorized",
                'Expected "Authorization: Bearer <token>".',
                status=401,
            )
        token = auth[7:].strip()
        if not token:
            return api_error(
                "unauthorized",
                "Bearer token is empty.",
                status=401,
            )
        return None
