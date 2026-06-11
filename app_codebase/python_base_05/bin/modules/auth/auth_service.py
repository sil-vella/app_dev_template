"""Auth business logic: dev login, refresh, validate."""

from __future__ import annotations

from typing import Any

from flask import request
from jwt.exceptions import ExpiredSignatureError, InvalidTokenError

from core.auth import token_service
from core.auth.auth_config import dev_login_allowed


def dev_login(user_id: str) -> dict[str, Any] | None:
    if not dev_login_allowed():
        return None
    user_id = user_id.strip()
    if not user_id:
        return None
    access_token = token_service.issue_access(user_id)
    refresh_token = token_service.issue_refresh(user_id)
    return {
        "user_id": user_id,
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "Bearer",
    }


def refresh_access_token(refresh_token: str) -> dict[str, Any] | None:
    refresh_token = refresh_token.strip()
    if not refresh_token:
        return None
    try:
        ctx = token_service.verify_refresh(refresh_token)
    except (ExpiredSignatureError, InvalidTokenError):
        return None
    access_token = token_service.issue_access(ctx.user_id)
    return {
        "user_id": ctx.user_id,
        "access_token": access_token,
        "token_type": "Bearer",
    }


def validate_access_token(access_token: str) -> dict[str, Any] | None:
    access_token = access_token.strip()
    if not access_token:
        return None
    try:
        ctx = token_service.verify_access(access_token)
    except (ExpiredSignatureError, InvalidTokenError):
        return None
    return {
        "user_id": ctx.user_id,
        "claims": ctx.claims,
        "valid": True,
    }


def parse_json_body() -> dict[str, Any]:
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return {}
    return data
