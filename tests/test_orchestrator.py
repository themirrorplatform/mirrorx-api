import asyncio

import orchestrator


def test_safety_bypass(monkeypatch):
    """When safety_check signals bypass_reflection, the orchestrator must
    return the crisis response and not call providers."""

    monkeypatch.setattr(orchestrator, "safety_check", lambda text: {"bypass_reflection": True, "response": "CRISIS"})

    result = asyncio.run(orchestrator.process_reflection_orchestrated("uid", "any text"))

    assert result["mirrorback"] == "CRISIS"
    assert result["tone"] == "crisis"
    assert result["lint_passed"] is True


def test_full_flow_with_mocks(monkeypatch):
    """Simulate the full orchestration with provider stubs to ensure the
    orchestration glue (context pulls, provider calls, lint) works."""

    # Safety: allow normal flow
    monkeypatch.setattr(orchestrator, "safety_check", lambda text: {"bypass_reflection": False})

    async def fake_summarize(reflections):
        return {"summary": "short", "themes": ["theme1", "theme2"]}

    async def fake_gemini(reflection):
        return {"tensions": ["A vs B"], "emotional_color": "muted"}

    async def fake_web(q):
        return "web context"

    async def fake_mirrorback(user_input, context):
        return "OBSERVATION: something\n\nOPENING: what do you notice?"

    # Prevent real DB calls in tests by stubbing recent/belief retrieval
    monkeypatch.setattr(orchestrator, "retrieve_recent_reflections", lambda user_id, limit=5: [])
    monkeypatch.setattr(orchestrator, "retrieve_belief_states", lambda user_id: [])

    monkeypatch.setattr(orchestrator, "openai_summarize_history", fake_summarize)
    monkeypatch.setattr(orchestrator, "gemini_extract_patterns", fake_gemini)
    monkeypatch.setattr(orchestrator, "perplexity_get_web_context", fake_web)
    monkeypatch.setattr(orchestrator, "claude_generate_mirrorback", fake_mirrorback)
    monkeypatch.setattr(orchestrator, "mirrorcore_lint", lambda text: {"passed": True, "violations": []})

    result = asyncio.run(orchestrator.process_reflection_orchestrated("uid", "my reflection"))

    assert "OBSERVATION:" in result["mirrorback"]
    assert result["lint_passed"] is True
    assert isinstance(result.get("lint_violations"), list)
