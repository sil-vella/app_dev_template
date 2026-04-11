from flask import Blueprint, jsonify

service_bp = Blueprint("service", __name__, url_prefix="/service")


@service_bp.get("/health")
def health():
    return jsonify({"status": "ok"})
