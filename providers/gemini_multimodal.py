"""Gemini multimodal integration (images, PDFs, docs)

This module exposes small helpers that accept raw bytes or text and return
compact structured summaries. For local development, if `GEMINI_API_KEY` is
missing the functions return a short placeholder.

Update the HTTP calls when you wire a real Gemini/Google AI Studio key.
"""

import os
import logging
from typing import Dict, Any

import httpx

logger = logging.getLogger("mirrorx.gemini")

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")


async def analyze_image(image_bytes: bytes) -> Dict[str, Any]:
    """Analyze an image and return a structured summary.

    Returns a dict containing short `summary` and optional `themes` list.
    """
    if not GEMINI_API_KEY:
        logger.info("Gemini key not configured — returning placeholder summary")
        return {"summary": "(gemini not configured) image analysis not available", "themes": []}

    # Placeholder HTTP call: replace with real Gemini/Google API usage.
    try:
        async with httpx.AsyncClient(timeout=20.0) as client:
            # Example endpoint (update to actual):
            url = "https://api.generativeai.googleapis.com/v1/images:analyze"
            headers = {"Authorization": f"Bearer {GEMINI_API_KEY}"}
            files = {"file": ("image.jpg", image_bytes)}
            resp = await client.post(url, files=files, headers=headers)
            resp.raise_for_status()
            data = resp.json()

        # Adapt parsing to the real response shape
        summary = data.get("summary") or data.get("description")
        themes = data.get("themes") or []
        return {"summary": summary or "", "themes": themes}
    except Exception as exc:  # pragma: no cover - network
        logger.exception("Gemini image analysis failed: %s", exc)
        return {"summary": "(gemini error) analysis failed", "themes": []}


async def analyze_pdf(text: str) -> Dict[str, Any]:
    """Analyze PDF-extracted text and return structured themes/summary."""
    if not GEMINI_API_KEY:
        return {"summary": "(gemini not configured) pdf analysis not available", "themes": []}

    # For now, just return a short trimmed summary; replace with model call.
    try:
        snippet = text[:1000]
        return {"summary": snippet + ("..." if len(text) > 1000 else ""), "themes": []}
    except Exception as exc:  # pragma: no cover - defensive
        logger.exception("Gemini pdf analysis failed: %s", exc)
        return {"summary": "(gemini error) analysis failed", "themes": []}
