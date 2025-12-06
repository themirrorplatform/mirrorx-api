"""
MirrorX Local Model Router

Central orchestrator for selecting between local and cloud providers.
Handles role-based routing, fallback logic, and offline-only mode.
"""

from typing import Dict, List, Optional, Any
import logging

from .llm_base import LLMProvider
from .gguf_provider import GGUFProvider
from .ollama_provider import OllamaProvider
from .cloud_provider import OpenAIProvider, AnthropicProvider

logger = logging.getLogger(__name__)


class MirrorxLocalRouter:
    """
    Routes LLM requests to appropriate providers based on:
    - Role (semantic_analysis, mirrorback_synthesis, etc.)
    - User offline_only preference
    - Provider availability and fallback logic
    """

    def __init__(self, config: Dict[str, Any]):
        """
        Initialize router from config dict.

        Args:
            config: Configuration dict (typically loaded from YAML)
                   Should have 'providers', 'modes', 'fallback_order' keys
        """
        self.config = config
        self.providers: Dict[str, LLMProvider] = {}
        self.stats = {
            "gguf": {"calls": 0, "errors": 0},
            "ollama": {"calls": 0, "errors": 0},
            "openai": {"calls": 0, "errors": 0},
            "anthropic": {"calls": 0, "errors": 0},
        }

        self._init_providers()

    def _init_providers(self):
        """Initialize all configured providers."""
        prov_cfg = self.config.get("providers", {})

        # --- GGUF Provider ---
        if "gguf" in prov_cfg:
            try:
                gg = prov_cfg["gguf"]
                self.providers["gguf"] = GGUFProvider(
                    model_path=gg["model_path"],
                    context_window=gg.get("context_window", 4096),
                    threads=gg.get("threads", 4),
                    gpu_layers=gg.get("gpu_layers", 0),
                    temperature=gg.get("temperature", 0.7),
                    top_p=gg.get("top_p", 0.9),
                    verbose=gg.get("verbose", False),
                )
                logger.info("GGUF provider initialized")
            except Exception as e:
                logger.warning(f"Failed to initialize GGUF provider: {e}")

        # --- Ollama Provider ---
        if "ollama" in prov_cfg:
            try:
                ol = prov_cfg["ollama"]
                self.providers["ollama"] = OllamaProvider(
                    base_url=ol.get("base_url", "http://localhost:11434"),
                    model=ol.get("model", "llama3:8b"),
                    temperature=ol.get("temperature", 0.7),
                    num_ctx=ol.get("num_ctx", 4096),
                    timeout=ol.get("timeout", 30),
                )
                logger.info("Ollama provider initialized")
            except Exception as e:
                logger.warning(f"Failed to initialize Ollama provider: {e}")

        # --- OpenAI Provider ---
        if "cloud" in prov_cfg and prov_cfg["cloud"].get("openai_model"):
            try:
                cl = prov_cfg["cloud"]
                self.providers["openai"] = OpenAIProvider(
                    model=cl.get("openai_model", "gpt-4-turbo-preview"),
                    api_key=cl.get("api_key"),
                )
                logger.info("OpenAI provider initialized")
            except Exception as e:
                logger.warning(f"Failed to initialize OpenAI provider: {e}")

        # --- Anthropic Provider ---
        if "cloud" in prov_cfg and prov_cfg["cloud"].get("anthropic_model"):
            try:
                cl = prov_cfg["cloud"]
                self.providers["anthropic"] = AnthropicProvider(
                    model=cl.get("anthropic_model", "claude-3-5-sonnet-20241022"),
                    api_key=cl.get("anthropic_api_key"),
                )
                logger.info("Anthropic provider initialized")
            except Exception as e:
                logger.warning(f"Failed to initialize Anthropic provider: {e}")

    def _pick_provider_key_for_role(self, role: str) -> str:
        """
        Determine which provider to use for a given role.

        Args:
            role: Role name (semantic_analysis, mirrorback_synthesis, etc.)

        Returns:
            Provider key (gguf, ollama, openai, anthropic)
        """
        modes = self.config.get("modes", {})
        default = self.config.get("default_provider", "cloud")

        # Try role-specific mode first
        mode = modes.get(role, default)

        # Map mode to provider key
        # "cloud" could be "openai" or "anthropic" depending on role
        if mode == "cloud":
            # For mirrorback_voice, prefer Anthropic (Claude)
            if role == "mirrorback_voice" and "anthropic" in self.providers:
                return "anthropic"
            # Default cloud to OpenAI
            return "openai" if "openai" in self.providers else "anthropic"

        return mode

    def _get_fallback_order(self, primary: str, offline_only: bool) -> List[str]:
        """
        Determine fallback order for providers.

        Args:
            primary: Primary provider key
            offline_only: If True, never include cloud providers

        Returns:
            List of provider keys in fallback order
        """
        fallback = self.config.get("fallback_order", ["gguf", "ollama", "cloud"])
        order = [primary]

        # Add other providers in fallback_order
        for pk in fallback:
            if pk != primary and pk in self.providers:
                # Skip cloud providers if offline_only
                if offline_only and pk in ["openai", "anthropic", "cloud"]:
                    continue
                order.append(pk)

        return order

    async def chat_for_role(
        self,
        role: str,
        messages: List[Dict[str, str]],
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        offline_only: bool = False,
    ) -> str:
        """
        Generate a response for a specific role using appropriate provider.

        Args:
            role: Role (semantic_analysis, mirrorback_synthesis, mirrorback_voice, etc.)
            messages: List of message dicts
            max_tokens: Max tokens to generate
            temperature: Sampling temperature
            offline_only: If True, never call cloud providers

        Returns:
            Response text

        Raises:
            RuntimeError: If all providers fail or no provider available
        """
        primary_key = self._pick_provider_key_for_role(role)

        # If offline_only and primary is cloud, switch to local
        if offline_only and primary_key in ["openai", "anthropic"]:
            primary_key = "gguf" if "gguf" in self.providers else "ollama"

        fallback_order = self._get_fallback_order(primary_key, offline_only)

        if not fallback_order:
            raise RuntimeError(
                f"No providers available for role={role}. "
                f"offline_only={offline_only}, available={list(self.providers.keys())}"
            )

        last_error = None

        for provider_key in fallback_order:
            provider = self.providers.get(provider_key)

            if not provider:
                continue

            try:
                logger.debug(f"Trying provider={provider_key} for role={role}")

                response = await provider.chat(
                    messages=messages,
                    max_tokens=max_tokens,
                    temperature=temperature,
                )

                # Update stats
                self.stats[provider_key]["calls"] += 1

                logger.debug(f"Success with {provider_key} for role={role}")
                return response

            except Exception as e:
                last_error = e
                self.stats[provider_key]["errors"] += 1

                if self.config.get("monitoring", {}).get("log_fallbacks"):
                    logger.warning(
                        f"Provider {provider_key} failed for role={role}: {e}. "
                        f"Trying next in fallback order."
                    )

                continue

        # All providers failed
        raise RuntimeError(
            f"All providers failed for role={role} (tried {fallback_order}). "
            f"Last error: {last_error}"
        )

    async def health_check(self) -> Dict[str, bool]:
        """
        Check health of all configured providers.

        Returns:
            Dict with provider key -> health status
        """
        results = {}

        for key, provider in self.providers.items():
            try:
                results[key] = await provider.health_check()
            except Exception as e:
                logger.warning(f"Health check failed for {key}: {e}")
                results[key] = False

        return results

    def model_info(self) -> Dict[str, Any]:
        """
        Get metadata about all initialized providers.

        Returns:
            Dict with provider info
        """
        return {key: provider.model_info() for key, provider in self.providers.items()}

    def get_stats(self) -> Dict[str, Any]:
        """
        Get usage statistics.

        Returns:
            Dict with call counts and error counts per provider
        """
        return self.stats
