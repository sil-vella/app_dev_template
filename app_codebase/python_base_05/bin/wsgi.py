"""WSGI entry for Gunicorn: ``gunicorn -c gunicorn.conf.py wsgi:app`` (cwd = ``bin/``)."""

from core.http.http_app import createHttpHandler

app = createHttpHandler()
