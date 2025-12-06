"""
MirrorX LLM Base Interface

Abstract base class for all LLM providers (GGUF, Ollama, Cloud).
Ensures consistent chat completion interface across all backends.
"""

from abc import ABC, abstractmethod
from typing import List, Dict, Optional


class LLMProvider(ABC):
    """
    Abstract base class for LLM providers.
    
    All providers (GGUF, Ollama, OpenAI, Anthropic) must implement this interface
    to be compatible with MirrorX's local router and orchestrator.
    """

    @abstractmethod
    async def chat(
        self,
        messages: List[Dict[str, str]],
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        top_p: Optional[float] = None,
        timeout: Optional[int] = None,
    ) -> str:
        """
        Generate a chat completion response.

        Args:
            messages: List of message dicts with 'role' (system/user/assistant) and 'content' keys.
                     Example: [
                         {"role": "system", "content": "You are a reflective AI..."},
                         {"role": "user", "content": "I'm feeling stuck..."}
                     ]
            max_tokens: Maximum tokens to generate (None = provider default).
            temperature: Sampling temperature (0.0=deterministic, 1.0=max variability).
                        None = provider default.
            top_p: Nucleus sampling parameter (0.0-1.0). None = provider default.
            timeout: Request timeout in seconds. None = provider default.

        Returns:
            The assistant's response text (str).

        Raises:
            RuntimeError: If the provider fails or is unavailable.
            TimeoutError: If the request exceeds the timeout.
            ValueError: If input validation fails.
        """
        pass

    @abstractmethod
    async def health_check(self) -> bool:
        """
        Quick check to see if the provider is available.

        Returns:
            True if provider is ready, False otherwise.
        """
        pass

    @abstractmethod
    def model_info(self) -> Dict[str, any]:
        """
        Return metadata about the loaded model.

        Returns:
            Dict with keys like 'name', 'context_window', 'parameters', etc.
        """
        pass
