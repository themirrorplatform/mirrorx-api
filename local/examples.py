"""
MirrorX Local Models - Usage Examples and Tests

Demonstrates how to use the LocalModelRouter for:
- Role-based provider selection
- Offline-only inference
- Provider fallback
- Health checks
"""

import asyncio
import logging
from typing import Optional

# Setup logging
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
)
logger = logging.getLogger(__name__)


async def example_basic_usage():
    """
    Example 1: Basic usage with automatic provider selection.
    """
    print("\n" + "=" * 70)
    print("Example 1: Basic Usage")
    print("=" * 70)

    try:
        from local.config import get_router

        router = get_router()

        # Chat for semantic analysis (will use configured provider for that role)
        messages = [
            {
                "role": "system",
                "content": "You are a semantic analyzer. Extract the core question and beliefs.",
            },
            {"role": "user", "content": "I feel stuck because I'm trying hard but not seeing results."},
        ]

        response = await router.chat_for_role(
            role="semantic_analysis",
            messages=messages,
            max_tokens=200,
        )

        print("Semantic Analysis Response:")
        print(response)

    except Exception as e:
        print(f"Error: {e}")


async def example_offline_mode():
    """
    Example 2: Force offline-only inference (no cloud providers).
    """
    print("\n" + "=" * 70)
    print("Example 2: Offline-Only Mode")
    print("=" * 70)

    try:
        from local.config import get_router

        router = get_router()

        messages = [
            {
                "role": "system",
                "content": "You are a helpful assistant.",
            },
            {"role": "user", "content": "What is 2 + 2?"},
        ]

        # Force offline - will only use GGUF or Ollama
        response = await router.chat_for_role(
            role="semantic_analysis",
            messages=messages,
            max_tokens=50,
            offline_only=True,  # ← Key: no cloud providers allowed
        )

        print("Offline Response (local model only):")
        print(response)

    except Exception as e:
        print(f"Error (expected if no local models configured): {e}")


async def example_health_check():
    """
    Example 3: Check which providers are available.
    """
    print("\n" + "=" * 70)
    print("Example 3: Provider Health Check")
    print("=" * 70)

    try:
        from local.config import check_provider_health, get_router

        health = await check_provider_health()

        print("Provider Health Status:")
        for provider, is_healthy in health.items():
            status = "✓ Available" if is_healthy else "✗ Unavailable"
            print(f"  {provider}: {status}")

        # Also show model info
        router = get_router()
        info = router.model_info()

        print("\nConfigured Models:")
        for provider, details in info.items():
            print(f"  {provider}: {details}")

    except Exception as e:
        print(f"Error: {e}")


async def example_fallback_logic():
    """
    Example 4: Demonstrate fallback when primary provider fails.
    """
    print("\n" + "=" * 70)
    print("Example 4: Provider Fallback")
    print("=" * 70)

    try:
        from local.config import get_router

        router = get_router()

        # Make a request - will try primary provider, fallback to others if it fails
        messages = [
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": "Hello!"},
        ]

        response = await router.chat_for_role(
            role="mirrorback_synthesis",
            messages=messages,
            max_tokens=100,
        )

        print("Response (fallback may have occurred):")
        print(response)

        # Show which provider actually handled it
        stats = router.get_stats()
        print("\nProvider Usage Stats:")
        for provider, stats_data in stats.items():
            calls = stats_data.get("calls", 0)
            errors = stats_data.get("errors", 0)
            if calls > 0 or errors > 0:
                print(f"  {provider}: {calls} calls, {errors} errors")

    except Exception as e:
        print(f"Error: {e}")


async def example_mirrorback_voice():
    """
    Example 5: Use appropriate provider for mirrorback voice (main reflection).
    """
    print("\n" + "=" * 70)
    print("Example 5: Mirrorback Voice (Final Reflection)")
    print("=" * 70)

    try:
        from local.config import get_router

        router = get_router()

        system_prompt = """You are MirrorX, a reflective intelligence.
Your role is to reflect back what you notice without prescribing solutions.
Be warm, present, and respectful of the user's autonomy."""

        user_input = "I've been trying to be more disciplined but I keep falling back into old patterns."

        messages = [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_input},
        ]

        response = await router.chat_for_role(
            role="mirrorback_voice",  # Config determines if this is Claude or local
            messages=messages,
            max_tokens=300,
            temperature=0.7,
        )

        print("Mirrorback Voice Response:")
        print(response)

    except Exception as e:
        print(f"Error: {e}")


async def example_multiple_roles():
    """
    Example 6: Multi-step pipeline using different providers for different roles.
    """
    print("\n" + "=" * 70)
    print("Example 6: Multi-Role Pipeline")
    print("=" * 70)

    try:
        from local.config import get_router

        router = get_router()

        user_text = "I'm frustrated with my creative work. It feels stale."

        # Step 1: Semantic analysis (often runs locally)
        print("\n1. Semantic Analysis...")
        semantic_resp = await router.chat_for_role(
            role="semantic_analysis",
            messages=[
                {
                    "role": "system",
                    "content": "Extract: core question, beliefs, emotional state.",
                },
                {"role": "user", "content": user_text},
            ],
            max_tokens=150,
        )
        print(f"   → {semantic_resp[:100]}...")

        # Step 2: Logic mapping (identify contradictions)
        print("\n2. Logic Mapping...")
        logic_resp = await router.chat_for_role(
            role="logic_map",
            messages=[
                {
                    "role": "system",
                    "content": "Identify claims, contradictions, paradoxes.",
                },
                {"role": "user", "content": user_text},
            ],
            max_tokens=150,
        )
        print(f"   → {logic_resp[:100]}...")

        # Step 3: Synthesis (compress into plan)
        print("\n3. Synthesis...")
        synthesis_resp = await router.chat_for_role(
            role="mirrorback_synthesis",
            messages=[
                {
                    "role": "system",
                    "content": "Create a compressed mirrorback plan.",
                },
                {"role": "user", "content": user_text},
            ],
            max_tokens=150,
        )
        print(f"   → {synthesis_resp[:100]}...")

        # Step 4: Mirrorback voice (final reflection)
        print("\n4. Mirrorback Voice...")
        voice_resp = await router.chat_for_role(
            role="mirrorback_voice",
            messages=[
                {
                    "role": "system",
                    "content": "Generate a warm, reflective response.",
                },
                {"role": "user", "content": user_text},
            ],
            max_tokens=250,
        )
        print(f"   → {voice_resp[:150]}...")

        print("\n✓ Multi-role pipeline complete")

    except Exception as e:
        print(f"Error: {e}")


async def main():
    """Run all examples."""
    print("\n" + "=" * 70)
    print("MirrorX LOCAL MODELS - USAGE EXAMPLES")
    print("=" * 70)

    examples = [
        ("Basic Usage", example_basic_usage),
        ("Health Check", example_health_check),
        ("Multi-Role Pipeline", example_multiple_roles),
        ("Offline Mode", example_offline_mode),
        ("Fallback Logic", example_fallback_logic),
        ("Mirrorback Voice", example_mirrorback_voice),
    ]

    for name, example_func in examples:
        try:
            await example_func()
        except Exception as e:
            print(f"\n✗ {name} failed: {e}")

    print("\n" + "=" * 70)
    print("Examples complete!")
    print("=" * 70)


if __name__ == "__main__":
    asyncio.run(main())
