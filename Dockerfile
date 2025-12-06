# Unified MirrorX Backend — Full Conductor + Identity + Evolution
# Builds from root/ with main.py (the actual brain), not backend/ (stub)

FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    LOG_LEVEL=INFO

WORKDIR /app

# Install production dependencies (exclude local-only llama-cpp-python and pytest)
COPY requirements.txt ./
RUN grep -vE "llama-cpp-python|pytest" requirements.txt > requirements-cloud.txt && \
    python -m pip install --upgrade pip && \
    python -m pip install --no-cache-dir -r requirements-cloud.txt && \
    python -m pip install gunicorn

# Copy entire root (conductor, identity, evolution, all modules)
# .dockerignore handles exclusions (tests, docs, local/, frontend, etc.)
COPY . .

# Create non-root user
RUN adduser --disabled-password --gecos "" appuser && chown -R appuser /app

# Cloud Run expects $PORT (default 8080)
ENV PORT=8080
EXPOSE 8080

USER appuser

# Run root main.py with conductor orchestration
# Higher timeout for multi-provider conductor pipeline
CMD ["sh", "-c", "gunicorn -k uvicorn.workers.UvicornWorker main:app --bind 0.0.0.0:$PORT --timeout 120 --workers 2"]
