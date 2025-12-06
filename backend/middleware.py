"""
Request logging middleware with request IDs.

Attaches a unique request ID to each incoming request and logs metadata
about the request (path, method, status, duration).
"""

import time
import uuid
import logging
from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware

logger = logging.getLogger("mirrorx.request")


class RequestLoggingMiddleware(BaseHTTPMiddleware):
    """Log incoming requests with request ID, status, and duration."""

    async def dispatch(self, request: Request, call_next):
        """Process request and log metadata."""
        request_id = request.headers.get("X-Request-ID", str(uuid.uuid4()))
        start = time.time()
        
        try:
            response = await call_next(request)
        except Exception:
            logger.exception("Request failed", extra={"request_id": request_id})
            raise

        duration_ms = int((time.time() - start) * 1000)
        logger.info(
            "request",
            extra={
                "request_id": request_id,
                "path": request.url.path,
                "method": request.method,
                "status_code": response.status_code,
                "duration_ms": duration_ms,
            },
        )
        response.headers["X-Request-ID"] = request_id
        return response
