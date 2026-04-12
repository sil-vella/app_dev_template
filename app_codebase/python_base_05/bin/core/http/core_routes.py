"""Core HTTP routes for the template (owned by ``core.http``, not feature modules).

**Path prefix:** ``core`` uses only the blueprint roots (no extra URL segment).
Full paths: ``GET /public/``, ``GET /public/health``, ``GET /authuser/health``,
``GET /service/health`` (service tier also requires ``X-Service-Token``).
"""
from flask import Blueprint

from core.http.responses import api_success


def register_core_routes(
    public: Blueprint,
    authuser: Blueprint,
    service: Blueprint,
) -> None:
    @public.get("/")
    def public_index():
        return api_success({"message": "Hello, World!"})

    @public.get("/health")
    def public_health():
        return api_success({"status": "ok"})

    @authuser.get("/health")
    def authuser_health():
        return api_success({"status": "ok"})

    @service.get("/health")
    def service_health():
        return api_success({"status": "ok"})
