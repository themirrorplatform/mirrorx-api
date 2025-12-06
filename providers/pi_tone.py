"""Pi / Inflection tone analyzer (emotion & nuance extractor)

This module exposes `analyze_tone(reflection_text)` which returns a small
JSON-like dict:

{
  "emotional_state": "...",
  "tone": "...",
  "nuances": ["..." ...]
}

If `INFLECTION_API_KEY` is not configured, a tiny local heuristic analyzer is
used so the pipeline can be exercised without external access.
"""

import os
import re
import logging
from typing import Dict, Any, List

import httpx

logger = logging.getLogger("mirrorx.pi")

INFLECTION_API_KEY = os.getenv("INFLECTION_API_KEY")


def _local_heuristic_tone(text: str) -> Dict[str, Any]:
    t = text.lower()
    nuances: List[str] = []
    if re.search(r"\b(overwhelm|overwhelmed|overwhelming)\b", t):
        nuances.append("overwhelm")
    if re.search(r"\b(tired|fatigue|exhaust)\b", t):
        nuances.append("fatigue")
    if re.search(r"\b(guilt|blame|shame)\b", t):
        nuances.append("self-blame")
    if re.search(r"\b(angry|frustrat)\b", t):
        nuances.append("anger")
    if re.search(r"\b(happy|relief|grateful)\b", t):
        nuances.append("positive")

    emotional_state = "; ".join(nuances) or "neutral"
    tone = "raw" if len(nuances) >= 1 else "neutral"
    return {"emotional_state": emotional_state, "tone": tone, "nuances": nuances}


async def analyze_tone(reflection_text: str) -> Dict[str, Any]:
    """Analyze a short reflection and return tone/emotional tags.

    Uses Inflection/Pi API when `INFLECTION_API_KEY` is present; otherwise
    uses a local heuristic that detects common emotion tokens.
    """
    if not INFLECTION_API_KEY:
        logger.info("Inflection API key missing — using local heuristic tone analyzer")
        return _local_heuristic_tone(reflection_text)

    # Placeholder for real Inflection API call. Update endpoint/params
    # according to Inflection/Pi docs.
    url = "https://api.inflection.ai/v1/analyze"
    headers = {"Authorization": f"Bearer {INFLECTION_API_KEY}", "Content-Type": "application/json"}
    payload = {"text": reflection_text}

    try:
        async with httpx.AsyncClient(timeout=10.0) as client:
            resp = await client.post(url, json=payload, headers=headers)
            resp.raise_for_status()
            data = resp.json()

        # Adapt parsing to the real API response
        return {
            "emotional_state": data.get("emotional_state") or "",
            "tone": data.get("tone") or "",
            "nuances": data.get("nuances") or [],
        }
    except Exception as exc:  # pragma: no cover - network
        logger.exception("Inflection Pi tone analysis failed: %s", exc)
        return _local_heuristic_tone(reflection_text)
