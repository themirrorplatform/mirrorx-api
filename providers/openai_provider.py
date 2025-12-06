import os
import logging
import httpx
from typing import List, Dict

OPENAI_API_KEY = os.getenv("OPENAI_API_KEY")
OPENAI_API_URL = os.getenv("OPENAI_API_URL", "https://api.openai.com/v1/chat/completions")
OPENAI_MODEL = os.getenv("OPENAI_MODEL", "gpt-4.1-mini")

logger = logging.getLogger("mirrorx.providers.openai")


async def summarize_history(reflections: List[str]) -> Dict:
    """Summarize recent reflections and return a short summary + themes.

    Returns: {"summary": str, "themes": [str,...]}
    """
    if not reflections:
        return {"summary": "", "themes": []}

    joined = "\n\n".join(reflections)

    prompt = f"""
You are an internal analysis engine for Mirror-X.

Given these reflections from one person, do NOT give advice.
Return ONLY:

- a 2–3 sentence neutral summary
- a list of 3 recurring themes (short phrases)

Text:
{joined}
"""

    headers = {"Content-Type": "application/json"}
    if OPENAI_API_KEY:
        headers["Authorization"] = f"Bearer {OPENAI_API_KEY}"

    payload = {
        "model": OPENAI_MODEL,
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.2,
        "max_tokens": 512,
    }

    try:
        async with httpx.AsyncClient(timeout=30) as client:
            resp = await client.post(OPENAI_API_URL, headers=headers, json=payload)
            resp.raise_for_status()
            data = resp.json()
    except Exception as exc:
        logger.exception("OpenAI summarize_history failed: %s", exc)
        return {"summary": "", "themes": []}

    # Parse response defensively
    try:
        text = data["choices"][0]["message"]["content"]
    except Exception:
        # Some APIs return slightly different shapes; try alternatives
        text = data.get("choices", [{}])[0].get("text", "")

    # Basic parse: split on 'Themes' or 'Themes:'
    parts = text.split("Themes:", 1)
    summary = parts[0].strip()
    themes_block = parts[1] if len(parts) > 1 else ""
    themes = [line.strip("-• \n\r ") for line in themes_block.splitlines() if line.strip()]

    return {"summary": summary, "themes": themes[:3]}
