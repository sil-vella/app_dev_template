from flask import Flask

from core.http.middleware.service_middleware import register_service_token_guard
from core.http.responses import register_error_handlers
from core.http.routers import authuser_bp, public_bp, service_bp


def create_app() -> Flask:
    app = Flask(__name__)
    register_error_handlers(app)
    register_service_token_guard(service_bp)
    app.register_blueprint(public_bp)
    app.register_blueprint(authuser_bp)
    app.register_blueprint(service_bp)
    return app
