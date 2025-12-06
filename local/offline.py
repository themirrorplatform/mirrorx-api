"""
MirrorX Offline Inference Layer

"Mirrorback Lite" - a simplified but still reflective fallback mode
for when cloud providers are unavailable or offline_only mode is enabled.

This combines local LLM inference with deterministic pattern matching
to provide a coherent reflection without external services.
"""

from typing import Optional, List, Dict, Any
import logging

logger = logging.getLogger(__name__)


class MirrorbackLite:
    """
    Simplified mirrorback generation using local models only.
    
    When Claude (cloud) is unavailable but a local model is running,
    this generates a coherent (though less nuanced) reflection by:
    1. Using local LLM for semantic/synthesis
    2. Applying deterministic mirrorback structure
    3. Ensuring guardrails compliance
    """

    def __init__(self, local_router):
        """
        Initialize Mirrorback Lite.

        Args:
            local_router: MirrorxLocalRouter instance
        """
        self.router = local_router

    async def generate_offline_reflection(
        self,
        user_text: str,
        synthesis: Optional[Dict[str, Any]] = None,
        bundle: Optional[Dict[str, Any]] = None,
    ) -> str:
        """
        Generate a reflection using only local/offline resources.

        Args:
            user_text: User's input text
            synthesis: Synthesis bundle (from local synthesis LLM)
            bundle: Full orchestrator bundle (if available)

        Returns:
            Offline mirrorback reflection
        """
        try:
            # Extract key signals from available data
            emotional_state = self._extract_emotional_state(synthesis, bundle)
            core_question = self._extract_core_question(synthesis, bundle, user_text)
            themes = self._extract_themes(synthesis, bundle)
            tensions = self._extract_tensions(synthesis, bundle)

            # Build offline reflection using local LLM
            reflection = await self._generate_reflection_with_local_llm(
                user_text=user_text,
                emotional_state=emotional_state,
                core_question=core_question,
                themes=themes,
                tensions=tensions,
            )

            logger.info("Generated offline reflection using Mirrorback Lite")
            return reflection

        except Exception as e:
            logger.error(f"Mirrorback Lite generation failed: {e}")
            # Fallback to deterministic template
            return self._deterministic_fallback(user_text)

    async def _generate_reflection_with_local_llm(
        self,
        user_text: str,
        emotional_state: str,
        core_question: str,
        themes: List[str],
        tensions: List[str],
    ) -> str:
        """
        Use local LLM to generate reflection based on extracted patterns.

        Args:
            user_text: Original user text
            emotional_state: Detected emotional state
            core_question: Core question user is asking
            themes: Identified themes
            tensions: Identified tensions

        Returns:
            Local LLM-generated reflection
        """
        # Build system prompt for local mirror model
        system_prompt = """You are an offline reflective mirror. Your role is to:
1. Name what you notice in the user's words
2. Reflect back patterns without prescribing
3. Open gentle questions
4. Avoid advice, diagnosis, or guarantees

Keep reflections to 200-300 words. Be warm and present."""

        # Build user prompt with extracted signals
        themes_text = ", ".join(themes[:3]) if themes else "(implicit)"
        tensions_text = ", ".join(tensions[:2]) if tensions else "(implicit)"

        user_prompt = f"""User said: "{user_text}"

I notice:
- Emotional state: {emotional_state}
- Core question: {core_question}
- Themes: {themes_text}
- Tensions: {tensions_text}

Reflect back what you see here. What patterns emerge? What might be worth exploring?"""

        messages = [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": user_prompt},
        ]

        try:
            reflection = await self.router.chat_for_role(
                role="mirrorback_voice",
                messages=messages,
                max_tokens=300,
                temperature=0.7,
                offline_only=True,
            )
            return reflection

        except Exception as e:
            logger.warning(f"Local LLM generation failed: {e}. Using deterministic fallback.")
            return self._deterministic_fallback(user_text)

    def _extract_emotional_state(
        self, synthesis: Optional[Dict], bundle: Optional[Dict]
    ) -> str:
        """Extract emotional state from synthesis or bundle."""
        if synthesis and "summary" in synthesis:
            return synthesis["summary"].get("emotional_state", "thoughtful")

        if bundle and "emotion" in bundle:
            intensity = bundle["emotion"].get("intensity", 0.5)
            if intensity > 0.7:
                return "activated"
            elif intensity < 0.3:
                return "subdued"
            return "present"

        return "thoughtful"

    def _extract_core_question(
        self, synthesis: Optional[Dict], bundle: Optional[Dict], user_text: str
    ) -> str:
        """Extract core question being asked."""
        if synthesis and "summary" in synthesis:
            return synthesis["summary"].get("surface_question", "What's really here?")

        if bundle and "semantic" in bundle:
            return bundle["semantic"].get("core_question", "What's really here?")

        # Fallback: look for question in user text
        if "?" in user_text:
            questions = [s.strip() for s in user_text.split("?") if s.strip()]
            return questions[0] if questions else "What's really here?"

        return "What's really here?"

    def _extract_themes(self, synthesis: Optional[Dict], bundle: Optional[Dict]) -> List[str]:
        """Extract themes/patterns."""
        if synthesis and "threading" in synthesis:
            return synthesis["threading"].get("themes", [])

        if bundle and "identity" in bundle:
            return bundle["identity"].get("themes", [])

        return []

    def _extract_tensions(self, synthesis: Optional[Dict], bundle: Optional[Dict]) -> List[str]:
        """Extract identified tensions."""
        if synthesis and "threading" in synthesis:
            return synthesis["threading"].get("relevant_tensions", [])

        if bundle and "identity" in bundle:
            return bundle["identity"].get("tensions", [])

        return []

    def _deterministic_fallback(self, user_text: str) -> str:
        """
        Deterministic template-based reflection when all LLMs fail.

        Args:
            user_text: Original user text

        Returns:
            Template-based reflection
        """
        # Simple template that's still reflective
        patterns = [
            "I notice you're bringing something here that matters.",
            "There's texture to what you're describing.",
            "Your words carry weight.",
            "Something real is in motion here.",
            "You're sitting with something that doesn't have easy answers.",
        ]

        opening = patterns[hash(user_text) % len(patterns)]

        question_fragments = [
            "What part of this feels most true?",
            "Where does this live in you?",
            "What would it mean to sit with this without resolving it?",
            "What wants to be seen here?",
            "What's underneath what you're saying?",
        ]

        question = question_fragments[hash(user_text[:50]) % len(question_fragments)]

        return f"{opening}\n\n{question}"


# Singleton instance
_lite_instance = None


def get_mirrorback_lite(local_router):
    """Get or create MirrorbackLite instance."""
    global _lite_instance
    if _lite_instance is None:
        _lite_instance = MirrorbackLite(local_router)
    return _lite_instance
