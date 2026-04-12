from flask import Flask, Response

from modules.module_registry import register_feature_routes


def createHttpHandler() -> Flask:
    """Placeholder Flask app — extend routing in ``core/http/http_app.py``."""
    app = Flask(__name__)
    register_feature_routes(app)

    @app.route("/", methods=["GET"])
    def _root() -> Response:
        return Response(
            "HTTP placeholder — implement routing in core/http/http_app.py\n",
            mimetype="text/plain; charset=utf-8",
        )

    return app
