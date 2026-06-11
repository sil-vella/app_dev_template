"""Wire feature modules into the HTTP layer from ``createHttpHandler`` when you add routes."""

from core.http.response.response import http_responses
from core.http.service.routes import application_routes
from modules.auth.auth_app import register_auth_routes
from modules.example.example_app import register_example_routes
from modules.service.service_app import register_service_routes
from modules.user.user_app import register_user_routes


def register_application_routes() -> None:
    register_user_routes(application_routes, http_responses)
    register_service_routes(application_routes, http_responses)
    register_example_routes(application_routes, http_responses)
    register_auth_routes(application_routes, http_responses)
