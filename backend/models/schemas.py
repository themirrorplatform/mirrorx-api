"""
Pydantic schemas for MirrorX backend.
"""

from datetime import datetime
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any


class MirrorbackRequest(BaseModel):
    """Request to generate a mirrorback reflection."""

    user_id: str = Field(..., description="Unique user identifier")
    text: str = Field(..., description="User reflection text")
    conversation_id: Optional[str] = Field(
        None, description="Thread / conversation ID"
    )
    offline_only: bool = False


class TensionSummary(BaseModel):
    """Summary of a tension detected in reflections."""

    label: str
    strength: float
    type: str


class LoopMarker(BaseModel):
    """Marker of a loop or recurring pattern."""

    loop: str
    last_seen: Optional[datetime] = None


class EvolutionSignal(BaseModel):
    """Signal of growth, regression, or other evolution."""

    type: str
    label: str
    severity: float


class MirrorbackResponse(BaseModel):
    """Response with mirrorback and metadata."""

    reflection_id: str
    conversation_id: str
    mirrorback: str
    created_at: datetime

    tensions: List[TensionSummary] = []
    loops: List[LoopMarker] = []
    evolution_signals: List[EvolutionSignal] = []
    emotional_state: Dict[str, Any] = {}


class HealthResponse(BaseModel):
    """Health check response."""

    status: str
    env: str
    time: datetime
