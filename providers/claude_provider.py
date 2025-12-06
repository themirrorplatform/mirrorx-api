import os
import asyncio
import logging
from typing import Dict

from mirrorcore import generate_mirrorback as _generate_mirrorback_sync

logger = logging.getLogger("mirrorx.providers.claude")


async def generate_mirrorback(user_input: str, context: Dict, strict: bool = False) -> str:
    """Async wrapper around existing mirrorcore.generate_mirrorback.

    We call the synchronous function in a thread so callers can `await`.
    """
    try:
        return await asyncio.to_thread(_generate_mirrorback_sync, user_input, context, strict)
    except Exception as exc:
        logger.exception("Claude provider failed: %s", exc)
        # Fallback deterministic mirrorback to keep UX working in dev
        observed = user_input.strip()
        if len(observed) > 200:
            observed = observed[:200].rsplit(" ", 1)[0] + "..."
        return (
            f"OBSERVATION: I notice you said: \"{observed}\"\n\n"
            "OPENING: What do you notice in yourself as you reread that?"
        )
