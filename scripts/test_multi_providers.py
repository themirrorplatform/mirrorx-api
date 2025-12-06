import asyncio
import os
import json
from dotenv import load_dotenv

load_dotenv()

from providers.openai_provider import summarize_history
from providers.gemini_provider import extract_patterns
from providers.perplexity_provider import get_web_context
from orchestrator import process_reflection_orchestrated


async def main():
    print("Running multi-provider integration test for Mirror-X\n")

    # Check envs
    print("Environment check:")
    for k in [
        "OPENAI_API_KEY",
        "ANTHROPIC_API_KEY",
        "PERPLEXITY_API_KEY",
        "GEMINI_API_KEY",
        "GOOGLE_APPLICATION_CREDENTIALS",
    ]:
        print(f"  {k}:", bool(os.getenv(k)))

    # 1. OpenAI summary test
    print("\n1) OpenAI summarize_history() test")
    sample_reflections = [
        "I keep feeling stuck at work and like I'm not progressing.",
        "I want to change roles but I'm afraid of losing stability.",
        "I notice I'm tired all the time and cancelling social plans.",
    ]
    try:
        summary = await summarize_history(sample_reflections)
        print(json.dumps({"openai_summary": summary}, indent=2, ensure_ascii=False))
    except Exception as exc:
        print("OpenAI summarize_history failed:", exc)

    # 2. Gemini pattern extraction test
    print("\n2) Gemini extract_patterns() test")
    sample_reflection = (
        "I've been working late and feel torn between wanting recognition and wanting time with family."
    )
    try:
        gemini = await extract_patterns(sample_reflection)
        print(json.dumps({"gemini_patterns": gemini}, indent=2, ensure_ascii=False))
    except Exception as exc:
        print("Gemini extract_patterns failed:", exc)

    # 3. Perplexity web context test
    print("\n3) Perplexity get_web_context() test")
    sample_question = "What are common frameworks for burnout?"
    try:
        web_ctx = await get_web_context(sample_question)
        print(json.dumps({"perplexity_summary": web_ctx}, indent=2, ensure_ascii=False))
    except Exception as exc:
        print("Perplexity get_web_context failed:", exc)

    # 4. Full orchestrator test (this will call Claude via the provider wrapper)
    print("\n4) Orchestrator end-to-end test")
    from uuid import uuid4

    user_id = os.getenv("TEST_USER_ID") or str(uuid4())
    reflection_text = (
        "Lately I keep saying yes to extra work even though I'm exhausted. I want change but fear instability."
    )
    try:
        result = await process_reflection_orchestrated(user_id=user_id, reflection_text=reflection_text, maybe_external_question=sample_question)
        print(json.dumps({"orchestrator_result": result}, indent=2, ensure_ascii=False))
    except Exception as exc:
        print("Orchestrator process_reflection_orchestrated failed:", exc)


if __name__ == "__main__":
    asyncio.run(main())
