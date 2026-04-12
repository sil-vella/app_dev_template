"""Wire feature modules into the Flask app from ``create_app`` when you add routes."""

from flask import Flask


def register_feature_routes(app: Flask) -> None:
    """Import and call each feature's registration here."""
    pass
