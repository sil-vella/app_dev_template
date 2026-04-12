"""Root HTTP handler: registers module routes, then serves the composed router."""

from flask import Flask

from modules.module_registry import register_application_routes
from core.http.service.routes import build_application_handler, reset_route_registry


def createHttpHandler() -> Flask:
    reset_route_registry()
    register_application_routes()
    return build_application_handler()
