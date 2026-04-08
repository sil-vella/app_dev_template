from flask import Flask, jsonify


def create_app() -> Flask:
    app = Flask(__name__)

    @app.get("/")
    def index():
        return "Hello, World!\n"

    @app.get("/health")
    def health():
        return jsonify({"status": "ok"})

    return app
