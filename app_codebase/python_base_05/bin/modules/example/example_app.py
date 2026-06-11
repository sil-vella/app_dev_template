from core.http.contracts.register_route_contract import ApplicationRouteSink
from core.http.contracts.response_contract import HttpResponseContract
from modules.example.example_service import get_cached_demo_payload


def register_example_routes(
    routes: ApplicationRouteSink,
    res: HttpResponseContract,
) -> None:
    routes.public_get(
        "/example/cached",
        lambda: res.json_ok(get_cached_demo_payload()),
    )
