# syntax=docker/dockerfile:1

# ---------- Stage 1: builder ----------
# Installs the Python packages into a virtual environment.
# Nothing from this stage except /opt/venv reaches the final image.
FROM python:3.12-alpine AS builder
ENV PIP_NO_CACHE_DIR=1 PIP_DISABLE_PIP_VERSION_CHECK=1
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
WORKDIR /build
# requirements.txt is copied BEFORE the code, so Docker re-uses the
# cached "pip install" layer unless the dependencies actually change.
COPY requirements.txt .
RUN pip install -r requirements.txt

# ---------- Stage 2: runner (what we ship) ----------
FROM python:3.12-alpine AS runner
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH="/opt/venv/bin:$PATH"

# Least privilege: run as a normal user, never as root.
RUN addgroup -S app && adduser -S -G app app

WORKDIR /app
COPY --from=builder /opt/venv /opt/venv
COPY --chown=app:app app.py .
USER app

EXPOSE 8000

# Alpine has no curl, so we use Python itself to call /health.
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD python -c "import urllib.request,sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/health', timeout=2).status == 200 else 1)"

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "app:app"]
