"""
MirrorX Cloud Provider Wrapper

Wraps OpenAI and Anthropic APIs with consistent LLMProvider interface.
Enables cloud providers to be used interchangeably with local providers.
"""

from typing import List, Dict, Optional
import logging
import os

from .llm_base import LLMProvider

logger = logging.getLogger(__name__)


class OpenAIProvider(LLMProvider):
    """
    OpenAI API provider with LLMProvider interface.
    Supports gpt-4, gpt-4-turbo, gpt-3.5-turbo, etc.
    """

    def __init__(self, model: str = "gpt-4-turbo-preview", api_key: Optional[str] = None):
        """
        Initialize OpenAI provider.

        Args:
            model: OpenAI model name
            api_key: OpenAI API key (defaults to OPENAI_API_KEY env var)
        """
        try:
            from openai import AsyncOpenAI
        except ImportError:
            raise RuntimeError("openai not installed. Install with: pip install openai")

        self.model = model
        api_key = api_key or os.getenv("OPENAI_API_KEY")

        if not api_key:
            raise ValueError("OPENAI_API_KEY not provided and not in environment")

        self.client = AsyncOpenAI(api_key=api_key)
        logger.info(f"OpenAI provider initialized: {model}")

    async def chat(
        self,
        messages: List[Dict[str, str]],
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        top_p: Optional[float] = None,
        timeout: Optional[int] = None,
    ) -> str:
        """
        Generate a chat completion using OpenAI.

        Args:
            messages: List of message dicts
            max_tokens: Max tokens to generate
            temperature: Sampling temperature
            top_p: Nucleus sampling
            timeout: Request timeout (OpenAI client handles this)

        Returns:
            Assistant response text
        """
        try:
            kwargs = {
                "model": self.model,
                "messages": messages,
            }
            if max_tokens:
                kwargs["max_tokens"] = max_tokens
            if temperature is not None:
                kwargs["temperature"] = temperature
            if top_p is not None:
                kwargs["top_p"] = top_p

            response = await self.client.chat.completions.create(**kwargs)

            content = response.choices[0].message.content or ""
            logger.debug(f"OpenAI response ({len(content)} chars)")
            return content

        except Exception as e:
            logger.error(f"OpenAI chat completion failed: {e}")
            raise RuntimeError(f"OpenAI provider error: {e}")

    async def health_check(self) -> bool:
        """
        Check if OpenAI API is accessible.

        Returns:
            True if API is reachable (basic check)
        """
        try:
            # Try a minimal completion to verify API access
            await self.client.chat.completions.create(
                model=self.model,
                messages=[{"role": "user", "content": "Hi"}],
                max_tokens=5,
                temperature=0.0,
            )
            return True
        except Exception as e:
            logger.error(f"OpenAI health check failed: {e}")
            return False

    def model_info(self) -> Dict[str, any]:
        """Return OpenAI model metadata."""
        return {
            "provider": "openai",
            "model": self.model,
        }


class AnthropicProvider(LLMProvider):
    """
    Anthropic Claude API provider with LLMProvider interface.
    Supports Claude 3, Claude 3.5, etc.
    """

    def __init__(self, model: str = "claude-3-5-sonnet-20241022", api_key: Optional[str] = None):
        """
        Initialize Anthropic provider.

        Args:
            model: Anthropic model name (claude-3-5-sonnet, claude-3-opus, etc.)
            api_key: Anthropic API key (defaults to ANTHROPIC_API_KEY env var)
        """
        try:
            from anthropic import AsyncAnthropic
        except ImportError:
            raise RuntimeError("anthropic not installed. Install with: pip install anthropic")

        self.model = model
        api_key = api_key or os.getenv("ANTHROPIC_API_KEY")

        if not api_key:
            raise ValueError("ANTHROPIC_API_KEY not provided and not in environment")

        self.client = AsyncAnthropic(api_key=api_key)
        logger.info(f"Anthropic provider initialized: {model}")

    async def chat(
        self,
        messages: List[Dict[str, str]],
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        top_p: Optional[float] = None,
        timeout: Optional[int] = None,
    ) -> str:
        """
        Generate a chat completion using Anthropic Claude.

        Args:
            messages: List of message dicts (first system msg extracted)
            max_tokens: Max tokens to generate
            temperature: Sampling temperature
            top_p: Nucleus sampling
            timeout: Request timeout

        Returns:
            Assistant response text
        """
        try:
            # Anthropic uses system parameter, not a system role message
            system = ""
            user_messages = []

            for msg in messages:
                if msg.get("role") == "system":
                    system = msg.get("content", "")
                else:
                    user_messages.append(msg)

            kwargs = {
                "model": self.model,
                "messages": user_messages,
                "max_tokens": max_tokens or 512,
            }

            if system:
                kwargs["system"] = system

            if temperature is not None:
                kwargs["temperature"] = temperature

            if top_p is not None:
                kwargs["top_p"] = top_p

            response = await self.client.messages.create(**kwargs)

            content = response.content[0].text if response.content else ""
            logger.debug(f"Anthropic response ({len(content)} chars)")
            return content

        except Exception as e:
            logger.error(f"Anthropic chat completion failed: {e}")
            raise RuntimeError(f"Anthropic provider error: {e}")

    async def health_check(self) -> bool:
        """
        Check if Anthropic API is accessible.

        Returns:
            True if API is reachable
        """
        try:
            await self.client.messages.create(
                model=self.model,
                messages=[{"role": "user", "content": "Hi"}],
                max_tokens=5,
            )
            return True
        except Exception as e:
            logger.error(f"Anthropic health check failed: {e}")
            return False

    def model_info(self) -> Dict[str, any]:
        """Return Anthropic model metadata."""
        return {
            "provider": "anthropic",
            "model": self.model,
        }
