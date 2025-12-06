"""
OpenAI API worker.

Calls OpenAI's chat/completions endpoint via httpx.
"""

from typing import Any, Dict, List
import httpx


class OpenAIWorker:
    """
    Worker for calling OpenAI's chat completions API.
    
    Uses httpx for async HTTP calls; can later be swapped to
    the official OpenAI client library.
    """

    def __init__(self, api_key: str, model: str = "gpt-4-mini"):
        """
        Initialize OpenAI worker.
        
        Args:
            api_key: OpenAI API key
            model: Model ID (default: gpt-4-mini)
        """
        self.api_key = api_key
        self.model = model

    async def mirrorback(self, messages: List[Dict[str, str]]) -> str:
        """
        Call OpenAI chat completions and return the response text.
        
        Args:
            messages: Chat message list (role, content pairs)
            
        Returns:
            Generated mirrorback text
            
        Raises:
            httpx.HTTPError: If API call fails
        """
        url = "https://api.openai.com/v1/chat/completions"
        async with httpx.AsyncClient(timeout=30.0) as client:
            resp = await client.post(
                url,
                headers={
                    "Authorization": f"Bearer {self.api_key}",
                    "Content-Type": "application/json",
                },
                json={
                    "model": self.model,
                    "messages": messages,
                    "temperature": 0.6,
                },
            )
        resp.raise_for_status()
        data = resp.json()
        return data["choices"][0]["message"]["content"].strip()
