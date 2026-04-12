"""Wire **feature** modules into the HTTP blueprints (under ``modules/``).

Core routes are registered in :func:`core.http.http_app.create_app` via
:func:`core.http.core_routes.register_core_routes` — not here.

**Path ownership:** each feature module should register only under its own path
prefix per tier, e.g. ``@authuser.get('/users/...')`` for the ``users`` feature,
not loose verbs at the blueprint root. See ``core.http.route_registry``.
"""
from flask import Blueprint


def register_feature_routes(
    public: Blueprint,
    authuser: Blueprint,
    service: Blueprint,
) -> None:
    """Import and call each feature's ``register_*_routes`` here."""
    # from modules.user_app import register_user_routes
    # register_user_routes(public, authuser, service)
    pass
