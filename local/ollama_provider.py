"""
MirrorX Ollama Provider

Connects to local Ollama service via HTTP API.
Supports any model available through Ollama (Llama, Mistral, Neural Chat, etc.).

Install Ollama: https://ollama.ai
Pull model: ollama pull llama3:8b
"""

from typing import List, Dict, Optional
import logging

logger = logging.getLogger(__name__)


class OllamaProvider:
    """
    Ollama model provider via HTTP API.
    
    Connects to a running Ollama service and runs chat completions.
    Supports any model available through `ollama pull`.
    """

    def __init__(
        self,
        base_url: str = "http://localhost:11434",
        model: str = "llama3:8b",
        temperature: float = 0.7,
        num_ctx: int = 4096,
        timeout: int = 30,
    ):
        """
        Initialize Ollama provider.

        Args:
            base_url: Base URL of Ollama service
            model: Model name (must be pulled with `ollama pull MODEL_NAME`)
            temperature: Default sampling temperature
            num_ctx: Context window size
            timeout: Request timeout in seconds
        """
        self.base_url = base_url.rstrip("/")
        self.model = model
        self.temperature = temperature
        self.num_ctx = num_ctx
        self.timeout = timeout

        logger.info(f"Ollama provider initialized: {self.base_url}, model={model}")

    async def chat(
        self,
        messages: List[Dict[str, str]],
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        top_p: Optional[float] = None,
        timeout: Optional[int] = None,
    ) -> str:
        """
        Generate a chat completion using Ollama.

        Args:
            messages: List of message dicts
            max_tokens: Max tokens to generate
            temperature: Sampling temperature
            top_p: Nucleus sampling (not all Ollama models support this)
            timeout: Request timeout in seconds

        Returns:
            Assistant response text
        """
        try:
            import httpx
        except ImportError:
            raise RuntimeError("httpx not installed. Install with: pip install httpx")

        t = temperature if temperature is not None else self.temperature
        to = timeout if timeout is not None else self.timeout

        payload = {
            "model": self.model,
            "messages": messages,
            "options": {
                "temperature": t,
                "num_ctx": self.num_ctx,
            },
            "stream": False,
        }

        try:
            async with httpx.AsyncClient(timeout=to) as client:
                response = await client.post(
                    f"{self.base_url}/api/chat",
                    json=payload,
                )
                response.raise_for_status()
                data = response.json()

                if "message" in data:
                    content = data["message"]["content"]
                else:
                    content = data.get("response", "")

                logger.debug(f"Ollama response ({len(content)} chars)")
                return content

        except httpx.TimeoutException:
            logger.error(f"Ollama request timed out after {to}s")
            raise TimeoutError(f"Ollama provider timeout after {to}s")
        except httpx.ConnectError as e:
            logger.error(f"Cannot connect to Ollama at {self.base_url}: {e}")
            raise RuntimeError(f"Ollama service unavailable at {self.base_url}")
        except Exception as e:
            logger.error(f"Ollama chat completion failed: {e}")
            raise RuntimeError(f"Ollama provider error: {e}")

    async def health_check(self) -> bool:
        """
        Check if Ollama service is running and model is available.

        Returns:
            True if Ollama is ready
        """
        try:
            import httpx
        except ImportError:
            return False

        try:
            async with httpx.AsyncClient(timeout=5) as client:
                response = await client.get(f"{self.base_url}/api/tags")
                response.raise_for_status()
                data = response.json()

                # Check if our model is in the list
                models = [m.get("name", "") for m in data.get("models", [])]
                model_available = any(self.model in m for m in models)

                if not model_available:
                    logger.warning(f"Model {self.model} not found in Ollama. Available: {models}")

                return model_available

        except Exception as e:
            logger.error(f"Ollama health check failed: {e}")
            return False

    def model_info(self) -> Dict[str, any]:
        """
        Return Ollama model metadata.

        Returns:
            Dict with model info
        """
        return {
            "provider": "ollama",
            "base_url": self.base_url,
            "model": self.model,
            "temperature": self.temperature,
            "num_ctx": self.num_ctx,
            "timeout": self.timeout,
        }
