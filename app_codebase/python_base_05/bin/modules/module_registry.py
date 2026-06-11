"""Wire feature modules into the HTTP layer from ``createHttpHandler`` when you add routes."""

from core.errors.module_error_registry import module_error_registrar, reset_module_error_registry
from core.http.response.response import http_responses
from core.http.service.routes import application_routes
from core.ws.service.channel_registry import application_ws_sink
from modules.auth.auth_app import register_auth_routes
from modules.example.example_app import register_example_routes
from modules.service.service_app import register_service_routes
from modules.user.user_app import register_user_routes
from modules.ws.demo_errors import register_demo_errors
from modules.ws.demo_ws_app import register_demo_ws_channels


def register_application_routes() -> None:
    register_user_routes(application_routes, http_responses)
    register_service_routes(application_routes, http_responses)
    register_example_routes(application_routes, http_responses)
    register_auth_routes(application_routes, http_responses)


def register_application_errors() -> None:
    register_demo_errors(module_error_registrar)


def register_application_channels() -> None:
    register_demo_ws_channels(application_ws_sink)
