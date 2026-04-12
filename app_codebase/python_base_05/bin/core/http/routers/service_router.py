from flask import Blueprint

from core.http.responses import api_success

service_bp = Blueprint("service", __name__, url_prefix="/service")


@service_bp.get("/health")
def health():
    return api_success({"status": "ok"})
