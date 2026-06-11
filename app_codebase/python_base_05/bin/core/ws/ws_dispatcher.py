"""WebSocket connection loop: auth handshake, channel routing, JSON envelopes."""

from __future__ import annotations

import logging
from typing import Any

from core.auth.verify_access import verify_access_or_raise
from core.auth.verify_service_key import verify_service_key_or_raise
from core.errors.app_error import AppError
from core.errors.error_codes import INTERNAL_ERROR, NOT_FOUND, UNAUTHORIZED
from core.ws.contracts.ws_message_contract import WsClientMessage, WsConnectionContext
from core.ws.response.ws_response import encode_error, encode_ok, parse_incoming
from core.ws.service.channel_registry import get_channel_handler

logger = logging.getLogger(__name__)

_TIER_PUBLIC = "public"
_TIER_AUTHUSER = "authuser"
_TIER_SERVICE = "service"


def _handle_authuser_auth(ctx: WsConnectionContext, data: dict[str, Any]) -> tuple[bool, str | None]:
    payload = data.get("payload")
    if not isinstance(payload, dict):
        payload = {}
    token = str(payload.get("access_token", "")).strip()
    try:
        auth_ctx = verify_access_or_raise(token or None)
    except AppError as err:
        logger.info("ws_error tier=authuser code=%s reason=auth", err.code)
        return False, err.to_ws_frame()
    ctx.user_id = auth_ctx.user_id
    ctx.claims = auth_ctx.claims
    ctx.authenticated = True
    return True, encode_ok({"type": "connected", "channel": "system", "user_id": ctx.user_id})


def _handle_service_auth(ctx: WsConnectionContext, data: dict[str, Any]) -> tuple[bool, str | None]:
    payload = data.get("payload")
    if not isinstance(payload, dict):
        payload = {}
    provided = str(payload.get("service_key", "")).strip()
    try:
        verify_service_key_or_raise(provided or None)
    except AppError as err:
        logger.info("ws_error tier=service code=%s reason=auth", err.code)
        return False, err.to_ws_frame()
    ctx.authenticated = True
    return True, encode_ok({"type": "connected", "channel": "system"})


def run_ws_connection(ws: Any, *, tier: str) -> None:
    """Flask-Sock connection entry — ``ws`` is a simple-websocket Server object."""
    ctx = WsConnectionContext(tier=tier)
    needs_auth = tier in (_TIER_AUTHUSER, _TIER_SERVICE)

    if tier == _TIER_PUBLIC:
        ctx.authenticated = True
        ws.send(encode_ok({"type": "connected", "channel": "system"}))

    while True:
        try:
            text = ws.receive()
        except Exception:
            break
        if text is None:
            break

        data, parse_err = parse_incoming(text)
        if parse_err is not None:
            logger.info(
                "ws_error tier=%s code=%s reason=parse",
                tier,
                parse_err["code"],
            )
            ws.send(encode_error(code=parse_err["code"], message=parse_err["message"]))
            continue
        assert data is not None

        msg = WsClientMessage.from_data(data)
        if msg is None:
            logger.info("ws_error tier=%s code=invalid_message reason=shape", tier)
            ws.send(encode_error(code="invalid_message", message="type and channel required"))
            continue

        if needs_auth and not ctx.authenticated:
            if msg.msg_type != "auth":
                err = AppError(UNAUTHORIZED, message="First message must be type auth")
                logger.info("ws_error tier=%s code=%s reason=auth_order", tier, err.code)
                ws.send(err.to_ws_frame())
                ws.close()
                return
            if tier == _TIER_AUTHUSER:
                ok, frame = _handle_authuser_auth(ctx, data)
            else:
                ok, frame = _handle_service_auth(ctx, data)
            if frame:
                ws.send(frame)
            if not ok:
                ws.close()
                return
            continue

        handler = get_channel_handler(tier, msg.channel)
        if handler is None:
            err = AppError(NOT_FOUND, message=f"No handler for channel {msg.channel}")
            logger.info(
                "ws_error tier=%s channel=%s code=%s reason=unknown_channel",
                tier,
                msg.channel,
                err.code,
            )
            ws.send(err.to_ws_frame())
            continue

        try:
            result = handler(ctx, msg)
        except AppError as err:
            logger.info(
                "ws_error tier=%s channel=%s code=%s reason=handler",
                tier,
                msg.channel,
                err.code,
            )
            ws.send(err.to_ws_frame())
            if err.spec.fatal_ws:
                ws.close()
                return
            continue
        except Exception:
            logger.exception("ws_handler_error tier=%s channel=%s", tier, msg.channel)
            err = AppError(INTERNAL_ERROR, message="Handler failed")
            ws.send(err.to_ws_frame())
            continue

        if result is not None:
            ws.send(encode_ok(result))
