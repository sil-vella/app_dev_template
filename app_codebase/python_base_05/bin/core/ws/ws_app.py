"""Attach WebSocket routes to the Flask app via Flask-Sock."""

from __future__ import annotations

from flask import Flask
from flask_sock import Sock

from core.errors.module_error_registry import reset_module_error_registry
from core.ws.service.channel_registry import reset_channel_registry
from core.ws.ws_dispatcher import run_ws_connection
from modules.module_registry import register_application_channels, register_application_errors

sock = Sock()


def configure_websockets(app: Flask) -> None:
    """Register WS channel modules and mount /ws/* routes on ``app``."""
    reset_module_error_registry()
    register_application_errors()
    reset_channel_registry()
    register_application_channels()
    sock.init_app(app)


@sock.route("/ws/public")
def ws_public(ws: object) -> None:
    run_ws_connection(ws, tier="public")


@sock.route("/ws/authuser")
def ws_authuser(ws: object) -> None:
    run_ws_connection(ws, tier="authuser")


@sock.route("/ws/service")
def ws_service(ws: object) -> None:
    run_ws_connection(ws, tier="service")
