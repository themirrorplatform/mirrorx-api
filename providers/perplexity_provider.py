from typing import Any
from .perplexity_research import research as _research


async def get_web_context(question: str) -> str:
    """Return a short factual context paragraph for a given question.

    This wraps the `perplexity_research.research` function which returns
    structured JSON. We return the synthesized `summary` string for
    convenience to callers.
    """
    result = await _research(question)
    if not result:
        return ""
    # `result` is expected to be a dict {summary, sources, raw}
    return result.get("summary") or ""
