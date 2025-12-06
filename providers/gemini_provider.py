import os
import logging
import httpx
import json
from typing import Dict

logger = logging.getLogger("mirrorx.providers.gemini")

# Defaults for the Vertex Generative Language HTTP endpoint; keep configurable
GEMINI_URL = os.getenv(
    "GEMINI_URL",
    "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent",
)

# Accept either an API key (GEMINI_API_KEY) or use Application Default Credentials
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
GOOGLE_APPLICATION_CREDENTIALS = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")


def _get_auth_headers() -> Dict[str, str]:
    """Return headers for authenticating to the Gemini REST endpoint.

    Priority:
      1. If `GOOGLE_APPLICATION_CREDENTIALS` is set, use service account creds
         to obtain an access token and return `Authorization: Bearer <token>`.
      2. Else if `GEMINI_API_KEY` is set, callers may send it as a query param
         instead (handled by the caller). This function then returns default
         headers.
    """
    headers = {"Content-Type": "application/json"}

    if GOOGLE_APPLICATION_CREDENTIALS:
        try:
            # Use google-auth to load service account and fetch an access token
            from google.oauth2 import service_account
            from google.auth.transport.requests import Request

            scopes = ["https://www.googleapis.com/auth/cloud-platform"]
            creds = service_account.Credentials.from_service_account_file(
                GOOGLE_APPLICATION_CREDENTIALS, scopes=scopes
            )
            creds.refresh(Request())
            token = creds.token
            if token:
                headers["Authorization"] = f"Bearer {token}"
        except Exception as exc:  # pragma: no cover - runtime environment
            logger.exception("Failed to load google application credentials: %s", exc)

    return headers


async def extract_patterns(reflection: str) -> Dict:
    """Call Gemini (Vertex) to extract tensions, emotional color, implicit questions.

    Returns a dict, e.g. {"tensions": [...], "emotional_color": "...", "implicit_questions": [...]}
    If the response cannot be parsed, returns a `{"raw": <text>}` dict.
    """
    if not reflection:
        return {}

    body = {
        "contents": [
            {
                "parts": [
                    {
                        "text": f"""
You are an internal analytic tool for Mirror-X (a reflection engine).

Given this reflection, DO NOT give advice. DO NOT speak to the user.

Return a short JSON with:
- "tensions": list of short phrases describing any contradictions or pulls
- "emotional_color": 3–4 word phrase
- "implicit_questions": list of 1–2 questions the user seems to be holding

Reflection:
{reflection}
""",
                    }
                ]
            }
        ]
    }

    params = {}
    headers = _get_auth_headers()
    if not headers.get("Authorization") and GEMINI_API_KEY:
        # If we don't have an OAuth bearer token, use API key param
        params["key"] = GEMINI_API_KEY

    try:
        async with httpx.AsyncClient(timeout=30) as client:
            resp = await client.post(GEMINI_URL, params=params, json=body, headers=headers)
            resp.raise_for_status()
            data = resp.json()
    except Exception as exc:
        logger.exception("Gemini call failed: %s", exc)
        # fallback simple heuristic
        return {"raw": reflection[:400]}

    # The response shape may vary; attempt to extract text safely
    try:
        # Try response_schema-style extraction
        candidates = data.get("candidates") or data.get("predictions") or []
        text = ""
        if candidates:
            first = candidates[0]
            content = first.get("content") or {}
            parts = content.get("parts") or []
            if parts:
                text = parts[0].get("text") or ""
            else:
                text = content.get("text") or ""
        else:
            text = data.get("outputText") or json.dumps(data)

        # Try to parse JSON from text
        try:
            parsed = json.loads(text)
            return parsed
        except Exception:
            # Not JSON — return raw text under 'raw'
            return {"raw": text}
    except Exception:
        return {"raw": data}
