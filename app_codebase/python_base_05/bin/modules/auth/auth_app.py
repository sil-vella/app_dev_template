"""Auth routes: dev-login (local), refresh, service validate.

Do not cache these endpoints. Google Sign-In exchange will be added later.
"""

from core.http.contracts.register_route_contract import ApplicationRouteSink
from core.http.contracts.response_contract import HttpResponseContract
from modules.auth.auth_service import (
    dev_login,
    parse_json_body,
    refresh_access_token,
    validate_access_token,
)


def register_auth_routes(
    routes: ApplicationRouteSink,
    res: HttpResponseContract,
) -> None:
    routes.public_post(
        "/public/auth/dev-login",
        lambda: _handle_dev_login(res),
    )
    routes.public_post(
        "/public/auth/refresh",
        lambda: _handle_refresh(res),
    )
    routes.service_post(
        "/auth/validate",
        lambda: _handle_validate(res),
    )


def _handle_dev_login(res: HttpResponseContract):
    body = parse_json_body()
    user_id = str(body.get("user_id", ""))
    payload = dev_login(user_id)
    if payload is None:
        return res.json_error(
            code="forbidden",
            message="Dev login is not available",
            status=403,
        )
    return res.json_ok(payload)


def _handle_refresh(res: HttpResponseContract):
    body = parse_json_body()
    refresh_token = str(body.get("refresh_token", ""))
    payload = refresh_access_token(refresh_token)
    if payload is None:
        return res.json_error(
            code="invalid_token",
            message="Invalid or expired refresh token",
            status=401,
        )
    return res.json_ok(payload)


def _handle_validate(res: HttpResponseContract):
    body = parse_json_body()
    access_token = str(body.get("access_token", ""))
    payload = validate_access_token(access_token)
    if payload is None:
        return res.json_error(
            code="invalid_token",
            message="Invalid or expired access token",
            status=401,
        )
    return res.json_ok(payload)
