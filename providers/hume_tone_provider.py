import os
import asyncio
import logging
from typing import Optional

from tone_models import ToneSnapshot

logger = logging.getLogger("mirrorx.providers.hume_tone")

HUME_API_KEY = os.getenv("HUME_API_KEY")
try:
    from hume import HumeClient
    from hume.models.config import LanguageConfig
except Exception:
    HumeClient = None
    LanguageConfig = None

hume_client = HumeClient(HUME_API_KEY) if (HUME_API_KEY and HumeClient) else None


async def analyze_text_with_hume(text: str) -> Optional[ToneSnapshot]:
    if not hume_client or not text or LanguageConfig is None:
        return None

    def _sync_call(t: str):
        try:
            config = LanguageConfig()
            resp = hume_client.language.batch.analyze_text(texts=[t], config=config)
            return resp
        except Exception as e:
            logger.exception("Hume analyze_text failed: %s", e)
            return None

    resp = await asyncio.to_thread(_sync_call, text)
    try:
        if not resp:
            return None
        result = resp["results"][0]
        emotions = result.get("emotions") or []
        if not emotions:
            return None
        top = max(emotions, key=lambda e: e.get("score", 0))
        primary = top.get("name", "mixed").lower()
        intensity = float(top.get("score", 0.0))
        POSITIVE = {"joy", "admiration", "hope", "relief", "excitement"}
        NEGATIVE = {"sadness", "anxiety", "fear", "anger", "disgust", "shame", "guilt"}
        if primary in POSITIVE:
            valence = min(1.0, intensity)
        elif primary in NEGATIVE:
            valence = -min(1.0, intensity)
        else:
            valence = 0.0
        arousal = intensity

        snap = ToneSnapshot(
            primary_emotion=primary,
            valence=valence,
            arousal=arousal,
            style="neutral",
            intensity=intensity,
            provider_details={"hume": {"emotions": emotions}},
        )
        return snap
    except Exception as e:
        logger.exception("Failed to parse Hume response: %s", e)
        return None
