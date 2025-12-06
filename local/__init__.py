"""
MirrorX Local Models Package

Provides local LLM inference capabilities via:
- GGUF models (llama.cpp)
- Ollama service
- Future MirrorCore fine-tuned models

Main API:
- get_router() - Get the LocalModelRouter instance
- check_provider_health() - Check which providers are available
- get_provider_stats() - Get usage statistics
"""

from .config import (
    get_router,
    create_router,
    load_config,
    check_provider_health,
    get_provider_stats,
)
from .router import MirrorxLocalRouter
from .llm_base import LLMProvider
from .gguf_provider import GGUFProvider
from .ollama_provider import OllamaProvider
from .cloud_provider import OpenAIProvider, AnthropicProvider

__all__ = [
    "get_router",
    "create_router",
    "load_config",
    "check_provider_health",
    "get_provider_stats",
    "MirrorxLocalRouter",
    "LLMProvider",
    "GGUFProvider",
    "OllamaProvider",
    "OpenAIProvider",
    "AnthropicProvider",
]
