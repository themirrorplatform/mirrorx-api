"""
MirrorX central orchestrator — UNIFIED CONDUCTOR + IDENTITY + EVOLUTION

This is the main orchestration layer that coordinates all AI providers
to create layered, reflective intelligence.

Flow:
  0. Safety check
  1. Emotional scan (Hume)
  2. Semantic parse (OpenAI)
  3. Identity merge (OpenAI)
  4. Logic & paradox map (Gemini)
  5. Conditional grounding (Perplexity)
  6. Tone decision
  7. Mirrorback draft (Claude)
  8. Safety & style filter + identity delta (OpenAI)
  9. Evolution detection
  10. Graph layer updates
"""

import uuid
import logging
import json
import sys
import os
from datetime import datetime
from typing import Any, Dict, Optional, List

from config import settings
from models.schemas import MirrorbackRequest, MirrorbackResponse
from rate_limit import check_rate_limit
from cache import cached_call
from orchestrator.workers.openai_worker import OpenAIWorker

# Import root-level sophisticated modules (conductor, identity, evolution)
# These are in the parent directory; sys.path is set up in main.py
conductor_handle_reflection = None
apply_identity_delta_to_db = None
detect_and_record_evolution = None

try:
    from conductor import handle_reflection as conductor_handle_reflection
    from conductor_models import ConductorResult
    from identity_graph import apply_identity_delta_to_db
    from evolution_engine import detect_and_record_evolution
    logger_init = logging.getLogger("mirrorx.orchestrator")
    logger_init.info("✅ Loaded full conductor + identity + evolution system")
except ImportError as e:
    logger_init = logging.getLogger("mirrorx.orchestrator")
    logger_init.warning(f"⚠️ Full conductor unavailable, using simplified mode: {e}")

# Optional local llama worker (only available on machines with llama-cpp-python)
try:
    from orchestrator.workers.local_llama_worker import LocalLlamaWorker
except Exception:
    LocalLlamaWorker = None  # type: ignore

logger = logging.getLogger("mirrorx.orchestrator")


class MirrorXOrchestrator:
    """
    Central orchestrator for MirrorX reflections.
    
    V1: OpenAI worker with rate limiting + caching.
    Later: extend with Claude, Gemini, Perplexity, Hume, local models.
    """

    def __init__(self) -> None:
        """Initialize orchestrator with API workers.

        The local Llama worker is optional and only created when
        `settings.local_llama_model_path` is set and the local worker
        import succeeded. This keeps the Cloud Run image free of
        llama-cpp-python.
        """
        # Cloud worker (OpenAI) may or may not be configured
        if settings.openai_api_key:
            self.openai_worker = OpenAIWorker(api_key=settings.openai_api_key)
        else:
            self.openai_worker = None

        # Local worker (optional)
        self.local_llama_worker = None
        if settings.local_llama_model_path and LocalLlamaWorker is not None:
            self.local_llama_worker = LocalLlamaWorker(
                model_path=settings.local_llama_model_path
            )

    async def _choose_worker(self, req: MirrorbackRequest):
        """
        Decide which worker to use.

        Strategy:
        - If offline_only=True and local_llama exists -> use local
        - Else use default_provider (openai or local_llama) if available
        """
        provider = settings.default_provider

        if req.offline_only and self.local_llama_worker is not None:
            return "local_llama", self.local_llama_worker

        if provider == "local_llama" and self.local_llama_worker is not None:
            return "local_llama", self.local_llama_worker

        # Fallback to openai
        if self.openai_worker is None:
            raise RuntimeError("No available worker (OpenAI key missing?)")

        return "openai", self.openai_worker

    async def handle_reflection(self, req: MirrorbackRequest) -> MirrorbackResponse:
        """
        Main entrypoint: given a user reflection, return a mirrorback.
        
        Runs the full 8+ stage conductor pipeline with identity delta computation
        and evolution detection.
        
        Args:
            req: MirrorbackRequest with user_id, text, conversation_id, offline_only
            
        Returns:
            MirrorbackResponse with reflection_id, mirrorback, evolution signals, etc.
        """
        reflection_id = str(uuid.uuid4())
        conversation_id = req.conversation_id or reflection_id
        created_at = datetime.utcnow()

        logger.info(f"Processing reflection {reflection_id} for user {req.user_id}")

        # Initialize response data
        mirrorback_text = ""
        evolution_signals = []
        tensions = []
        loops = []
        emotional_state = {}

        try:
            # Try to run full conductor pipeline if available
            if conductor_handle_reflection is not None:
                logger.info("🧠 Using FULL conductor pipeline (identity + evolution + multi-AI)")
                
                try:
                    # Run the full conductor (8+ stages) — NOTE: it's async
                    result = await conductor_handle_reflection(
                        user_id=req.user_id,
                        text=req.text,
                    )
                    
                    # Extract response data from ConductorResult object
                    mirrorback_text = result.mirrorback
                    tensions = result.identity_updated.tensions if result.identity_updated else []
                    loops = result.identity_updated.recurring_loops if result.identity_updated else []
                    evolution_signals = []  # Not available in ConductorResult yet
                    emotional_state = {
                        "primary": result.bundle.emotion.primary if result.bundle and result.bundle.emotion else "",
                        "valence": result.bundle.emotion.valence if result.bundle and result.bundle.emotion else 0.0,
                        "arousal": result.bundle.emotion.arousal if result.bundle and result.bundle.emotion else 0.0,
                    } if result.bundle else {}
                    
                    logger.info(f"✅ Conductor pipeline completed: {reflection_id} with {len(evolution_signals)} signals")
                    
                except Exception as e:
                    logger.error(f"Conductor pipeline failed: {e}, falling back to simple mode", exc_info=True)
                    conductor_handle_reflection = None  # Disable for future calls
            
            # Fallback: simplified single-worker orchestrator
            if conductor_handle_reflection is None or not mirrorback_text:
                logger.info("⚠️  Using SIMPLIFIED orchestrator (single worker, no identity/evolution)")
                
                # Simple system prompt for single-worker fallback
                system_prompt = (
                    "You are MirrorX, a reflective AI. "
                    "You do not give advice. You observe, name tensions, and open space."
                )
                
                messages = [
                    {"role": "system", "content": system_prompt},
                    {
                        "role": "user",
                        "content": f"User reflection (conversation {conversation_id}):\n{req.text}",
                    },
                ]
                
                provider_name, worker = await self._choose_worker(req)
                
                # Rate limit only cloud calls
                if provider_name == "openai":
                    check_rate_limit(
                        user_id=req.user_id,
                        service="openai",
                        limit_per_window=settings.default_rate_limit_per_minute,
                        window_seconds=60,
                    )
                
                # Simple caching
                payload_for_cache: Dict[str, Any] = {
                    "user_id": req.user_id,
                    "conversation_id": conversation_id,
                    "text": req.text,
                    "provider": provider_name,
                }
                
                async def _call():
                    mirrorback_text_result = await worker.mirrorback(messages)
                    return {"mirrorback": mirrorback_text_result}
                
                result = await cached_call(
                    prefix=f"mirrorback:{provider_name}",
                    payload=payload_for_cache,
                    ttl_seconds=settings.cache_ttl_seconds,
                    call=_call,
                )
                
                mirrorback_text = result["mirrorback"]
        
        except Exception as e:
            logger.error(f"❌ Error processing reflection: {e}", exc_info=True)
            # Return a safe fallback response
            return MirrorbackResponse(
                reflection_id=reflection_id,
                conversation_id=conversation_id,
                mirrorback="An error occurred processing your reflection. Please try again.",
                created_at=created_at,
                tensions=[],
                loops=[],
                evolution_signals=[],
                emotional_state={},
            )
        
        # Apply identity delta to database (if conductor provided updates)
        if conductor_handle_reflection is not None and 'result' in locals():
            try:
                if apply_identity_delta_to_db is not None and hasattr(result, 'identity_delta'):
                    await apply_identity_delta_to_db(
                        user_id=req.user_id,
                        identity_delta=result.identity_delta,
                        reflection_id=reflection_id,
                    )
                    logger.info(f"✅ Identity delta persisted for {req.user_id}")
            except Exception as e:
                logger.error(f"⚠️ Failed to persist identity delta: {e}", exc_info=True)
        
        # Detect and record evolution signals (if conductor provided identity updates)
        if conductor_handle_reflection is not None and 'result' in locals():
            try:
                if detect_and_record_evolution is not None and hasattr(result, 'identity_updated'):
                    evolution_events = await detect_and_record_evolution(
                        user_id=req.user_id,
                        current_identity=result.identity_updated,
                        reflection_id=reflection_id,
                        mirrorback_text=mirrorback_text,
                    )
                    if evolution_events:
                        evolution_signals = [event.get("type", "unknown") for event in evolution_events]
                        logger.info(f"🌱 Evolution detected: {evolution_signals}")
            except Exception as e:
                logger.error(f"⚠️ Failed to detect evolution: {e}", exc_info=True)
        
        # Build response with all detected signals
        resp = MirrorbackResponse(
            reflection_id=reflection_id,
            conversation_id=conversation_id,
            mirrorback=mirrorback_text,
            created_at=created_at,
            tensions=tensions,
            loops=loops,
            evolution_signals=evolution_signals,
            emotional_state=emotional_state,
        )
        
        logger.info(f"Reflection {reflection_id} complete with {len(evolution_signals)} signals")
        return resp
