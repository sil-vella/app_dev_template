from flask import g

from core.http.contracts.register_route_contract import ApplicationRouteSink
from core.http.contracts.response_contract import HttpResponseContract


def register_user_routes(
    routes: ApplicationRouteSink,
    res: HttpResponseContract,
) -> None:
    routes.public_get(
        "/",
        lambda: res.json_ok({"message": "python_base_05"}),
    )
    routes.public_get(
        "/health",
        lambda: res.json_ok({"status": "up"}),
    )
    routes.authuser_get(
        "/user/profile",
        lambda: res.json_ok(
            {
                "module": "user",
                "profile": "example",
                "user_id": getattr(g, "auth_user_id", None),
            }
        ),
    )
