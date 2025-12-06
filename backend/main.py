"""
MirrorX FastAPI application — UNIFIED CONDUCTOR MODE

Main entry point with routes, middleware, metrics, and CORS configuration.

Attempts to load the full conductor + identity + evolution system from the root
package if available; falls back to simplified orchestrator if not.
"""

import sys
import os
from datetime import datetime
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from prometheus_fastapi_instrumentator import Instrumentator

# Add parent directory to path so we can import root modules (conductor, identity, etc.)
root_path = os.path.join(os.path.dirname(__file__), "..")
if root_path not in sys.path:
    sys.path.insert(0, root_path)

from config import settings
from logging_config import setup_logging
from orchestrator.core import MirrorXOrchestrator
from models.schemas import MirrorbackRequest, MirrorbackResponse, HealthResponse

# Set up logging first
setup_logging()

# Create FastAPI app
app = FastAPI(
    title="MirrorX Orchestrator",
    version="0.1.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# CORS configuration
origins = ["*"]
if settings.frontend_origin:
    origins = [settings.frontend_origin]

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Request logging middleware
app.add_middleware(RequestLoggingMiddleware)

# Prometheus metrics
Instrumentator().instrument(app).expose(app, endpoint="/metrics")

# Initialize orchestrator singleton
orchestrator = MirrorXOrchestrator()


# ============================================================================
# ROUTES
# ============================================================================


@app.get("/health", response_model=HealthResponse)
async def health() -> HealthResponse:
    """
    Health check endpoint.
    
    Returns:
        HealthResponse with status, environment, and timestamp
    """
    return HealthResponse(
        status="ok",
        env=settings.env,
        time=datetime.utcnow(),
    )


@app.post("/mirrorback", response_model=MirrorbackResponse)
async def mirrorback_endpoint(req: MirrorbackRequest) -> MirrorbackResponse:
    """
    Central mirrorback endpoint.
    
    Accepts a user reflection and returns a mirrorback with metadata,
    including evolution signals, identity deltas, and tensions.
    
    Args:
        req: MirrorbackRequest with user_id, text, conversation_id, offline_only
        
    Returns:
        MirrorbackResponse with reflection_id, mirrorback, tensions, loops,
        evolution_signals, and emotional_state
    """
    return await orchestrator.handle_reflection(req)


# ============================================================================
# LIFESPAN
# ============================================================================


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=settings.port,
        reload=(settings.env == "local"),
    )
