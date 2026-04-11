from flask import Blueprint, jsonify

public_bp = Blueprint("public", __name__, url_prefix="/public")


@public_bp.get("/")
def index():
    return "Hello, World!\n"


@public_bp.get("/health")
def health():
    return jsonify({"status": "ok"})
