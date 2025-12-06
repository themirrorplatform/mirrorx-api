import os
import logging
import asyncio
from typing import Optional, Dict, Any
from openai import OpenAI

from tone_models import ToneSnapshot

logger = logging.getLogger("mirrorx.providers.openai_tone")

OPENAI_API_KEY = os.getenv("OPENAI_API_KEY")
OPENAI_MODEL = os.getenv("OPENAI_TONE_MODEL", "gpt-4.1-mini")

client = OpenAI(api_key=OPENAI_API_KEY) if OPENAI_API_KEY else None

TONE_PROMPT = """
You are an emotional state classifier for a reflection engine.
Given the user's text, return a JSON object with this EXACT schema:

{
  "primary_emotion": "one short word like anxious, sad, hopeful, angry, ashamed, guilty, numb, mixed, calm, curious",
  "valence": -1.0 to 1.0,
  "arousal": 0.0 to 1.0,
  "style": "raw|analytical|philosophical|confused|neutral",
  "intensity": 0.0 to 1.0
}

Rules:
- Be descriptive, not diagnostic.
- If unclear, use "mixed" or "neutral".
"""


async def analyze_text_with_openai(text: str) -> Optional[ToneSnapshot]:
    if not text or not client:
        return None

    def _sync_call(t: str) -> Optional[Dict[str, Any]]:
        try:
            resp = client.responses.create(
                model=OPENAI_MODEL,
                input=f"{TONE_PROMPT}\n\nUser text:\n{t}",
            )
            # Try parsed output
            out = None
            try:
                out = resp.output[0].parsed
            except Exception:
                try:
                    # Fallback to text content
                    cont = resp.output[0].content[0]
                    text_block = cont.get("text") if isinstance(cont, dict) else str(cont)
                    import json

                    out = json.loads(text_block)
                except Exception:
                    out = None
            return out
        except Exception as e:
            logger.exception("OpenAI tone call failed: %s", e)
            return None

    parsed = await asyncio.to_thread(_sync_call, text)
    if not parsed:
        return None

    try:
        snap = ToneSnapshot(
            primary_emotion=str(parsed.get("primary_emotion", "neutral")),
            valence=float(parsed.get("valence", 0.0)),
            arousal=float(parsed.get("arousal", 0.5)),
            style=str(parsed.get("style", "neutral")),
            intensity=float(parsed.get("intensity", 0.5)),
            provider_details={"openai": parsed},
        )
        return snap
    except Exception:
        return None
