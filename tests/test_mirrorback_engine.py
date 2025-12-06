"""
Test suite for the Mirrorback Engine - Complete ceremony verification
"""

import asyncio
from mirrorback_models import (
    OrchestratorBundle,
    EmotionSnapshot,
    IdentitySnapshot,
    SemanticSnapshot,
    LogicSnapshot,
    GroundingSnapshot,
    ToneDecision,
    EvolutionSnapshot,
)
from guardrails import lint_for_guardrails


def build_test_bundle() -> OrchestratorBundle:
    """Build a test bundle with realistic data."""
    return OrchestratorBundle(
        user_text="I keep trying to make progress on this project, but nothing seems to stick. Every time I think I'm moving forward, I hit a wall. Part of me believes if I just try harder, everything will work out, but another part of me knows that effort alone isn't enough. What does persistence actually mean if it's not producing results?",
        emotion=EmotionSnapshot(
            primary_emotion="frustrated",
            secondary_emotion="hopeful",
            valence=-0.3,
            arousal=0.7,
            intensity=0.6,
        ),
        identity=IdentitySnapshot(
            tensions_summary=[
                {
                    "label": "control vs surrender",
                    "pole_a": "needing to control the outcome",
                    "pole_b": "trusting what I can't control",
                }
            ],
            themes=["effort", "progress", "identity"],
            emotional_signature="striving",
            openness_level=0.6,
            regression_markers=["feeling like a failure"],
            progression_markers=["questioning my assumptions about effort"],
        ),
        semantic=SemanticSnapshot(
            core_question="What does persistence actually mean if it's not producing results?",
            hidden_question="Does my effort mean anything about who I am?",
            explicit_beliefs=["If I try hard enough, I can make anything work", "Real change should feel linear"],
            implicit_beliefs=["I am failing because of my effort", "Effort should always produce measurable results"],
            self_stories=["I'm someone who keeps trying no matter what"],
        ),
        logic=LogicSnapshot(
            claims=[
                "I keep trying",
                "Nothing sticks",
                "I hit walls",
            ],
            contradictions=[
                ("I believe effort will work out", "I know effort alone isn't enough"),
            ],
            paradoxes=[
                "Wanting certainty about outcomes while taking action despite uncertainty",
            ],
        ),
        grounding=GroundingSnapshot(
            needed=True,
            retrieved_facts=["Most meaningful changes are non-linear", "Invisible progress happens before visible results"],
        ),
        tone_decision=ToneDecision(
            mirror_tone="soft",
            intensity="medium",
            focus="story",
        ),
        evolution=EvolutionSnapshot(
            growth_score=0.5,
            stagnation_score=0.4,
            loop_score=0.6,
            regression_score=0.3,
            breakthrough_score=0.2,
            blindspot_score=0.5,
        ),
    )


def test_guardrails_linting():
    """Test that guardrails linting works."""
    print("\n=== Test: Guardrails Linting ===")

    # Bad text (violates guardrails)
    bad_text = "You should try harder and follow these steps: first, you need to set goals. This will definitely work."
    passed, violations = lint_for_guardrails(bad_text)
    assert not passed, "Bad text should fail linting"
    assert len(violations) > 0, "Should detect violations"
    print(f"✓ Bad text correctly flagged {len(violations)} violations")

    # Good text (passes guardrails)
    good_text = "I notice you're circling a familiar question: how does effort connect to identity? There's something tender here about whether trying means anything about who you are."
    passed, violations = lint_for_guardrails(good_text)
    assert passed, "Good text should pass linting"
    print("✓ Good text correctly passed linting")


async def test_synthesis_generation():
    """Test GPT synthesis generation."""
    print("\n=== Test: Synthesis Generation ===")
    from gpt_synthesis import synthesize_for_mirrorback

    bundle = build_test_bundle()
    synthesis = await synthesize_for_mirrorback(bundle)

    assert synthesis.summary.emotional_state, "Should have emotional state"
    assert synthesis.summary.surface_question, "Should have surface question"
    assert synthesis.threading.relevant_tensions, "Should have tensions"
    print(f"✓ Synthesis generated successfully")
    print(f"  - Emotional state: {synthesis.summary.emotional_state}")
    print(f"  - Surface question: {synthesis.summary.surface_question}")
    print(f"  - Tensions: {len(synthesis.threading.relevant_tensions)}")
    print(f"  - Question type: {synthesis.return_step.question_type}")


async def test_full_ceremony():
    """Test complete mirrorback ceremony."""
    print("\n=== Test: Full Mirrorback Ceremony ===")
    from mirrorback_engine import orchestrate_mirrorback

    bundle = build_test_bundle()
    response = await orchestrate_mirrorback(
        user_id="test_user_123",
        user_text=bundle.user_text,
        bundle=bundle,
    )

    assert response.text, "Should generate mirrorback text"
    assert len(response.text) > 100, "Mirrorback should be substantive"
    print(f"✓ Mirrorback generated ({len(response.text)} characters)")
    print(f"  - Lint passed: {response.lint_passed}")
    print(f"  - Violations: {len(response.lint_violations)}")

    # Sample output
    print(f"\n--- Mirrorback Output (first 500 chars) ---")
    print(response.text[:500] + "...")


async def run_all_tests():
    """Run all tests."""
    print("=" * 70)
    print("MIRRORBACK ENGINE TEST SUITE")
    print("=" * 70)

    try:
        test_guardrails_linting()
        await test_synthesis_generation()
        await test_full_ceremony()

        print("\n" + "=" * 70)
        print("ALL TESTS PASSED ✓")
        print("=" * 70)
    except Exception as e:
        print(f"\n❌ TEST FAILED: {e}")
        import traceback
        traceback.print_exc()


if __name__ == "__main__":
    asyncio.run(run_all_tests())
