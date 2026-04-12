"""Build the Flask application the process will serve.

Call order matters: we clear any previous route list so tests and restarts do not stack duplicate
routes; then ``register_application_routes`` (from ``modules.module_registry``) runs so each
feature registers its endpoints on ``application_routes``; finally we return the Flask app built
from that list. The server should call ``createHttpHandler`` as the one place to obtain that app.
"""

from flask import Flask

from modules.module_registry import register_application_routes
from core.http.service.routes import build_application_handler, reset_route_registry


def createHttpHandler() -> Flask:
    reset_route_registry()
    register_application_routes()
    return build_application_handler()
