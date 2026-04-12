from flask import Blueprint

from core.http.responses import api_success

public_bp = Blueprint("public", __name__, url_prefix="/public")


@public_bp.get("/")
def index():
    return api_success({"message": "Hello, World!"})


@public_bp.get("/health")
def health():
    return api_success({"status": "ok"})
