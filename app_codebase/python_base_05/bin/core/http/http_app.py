from flask import Flask

from core.http.core_routes import register_core_routes
from core.http.middleware.authuser_middleware import register_auth_user_guard
from core.http.middleware.service_middleware import register_service_token_guard
from core.http.responses import register_error_handlers
from core.http.routers import authuser_bp, public_bp, service_bp
from modules.module_registry import register_feature_routes


def create_app() -> Flask:
    """Wire the HTTP stack: errors → tier guards → routes → mount blueprints."""
    app = Flask(__name__)
    register_error_handlers(app)
    register_auth_user_guard(authuser_bp)
    register_service_token_guard(service_bp)
    register_core_routes(public_bp, authuser_bp, service_bp)
    register_feature_routes(public_bp, authuser_bp, service_bp)
    app.register_blueprint(public_bp)
    app.register_blueprint(authuser_bp)
    app.register_blueprint(service_bp)
    return app
