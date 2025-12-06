"""Providers package for Mirror-X.

This package exposes the small async adapter functions that the orchestrator
imports. Keep this file minimal: re-export the canonical adapter entrypoints
so callers can `from providers import summarize_history` style imports.

Providers must keep fallbacks when API keys are not configured so local
development works without external credentials.
"""

from .claude_provider import generate_mirrorback
from .openai_provider import summarize_history
from .gemini_provider import extract_patterns
from .perplexity_provider import get_web_context

__all__ = [
    "generate_mirrorback",
    "summarize_history",
    "extract_patterns",
    "get_web_context",
]
