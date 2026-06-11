FROM python:3.12-slim-bookworm

WORKDIR /app

COPY requirements.txt gunicorn.conf.py ./
RUN pip install --no-cache-dir -r requirements.txt

COPY bin ./bin

ENV PORT=5001
WORKDIR /app/bin

EXPOSE 5001

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:5001/health', timeout=3)"

CMD ["gunicorn", "-c", "../gunicorn.conf.py", "wsgi:app"]
