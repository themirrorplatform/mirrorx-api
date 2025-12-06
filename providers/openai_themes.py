"""OpenAI themes helper

Small wrapper to reuse the local JS runner or an OpenAI-based theme extractor.
For now this module provides a tiny Python fallback that mirrors the simple
local extractor from `main.py`. You can later replace this with a direct
Python/OpenAI implementation if desired.
"""

from typing import List
import logging
from collections import Counter
import re

logger = logging.getLogger("mirrorx.openai_themes")


def extract_themes_from_text(text: str, max_themes: int = 5) -> List[str]:
    stopwords = {
        "the",
        "and",
        "that",
        "this",
        "with",
        "for",
        "you",
        "your",
        "from",
        "have",
        "not",
        "are",
        "but",
        "was",
        "what",
        "when",
        "which",
        "them",
        "they",
        "their",
        "will",
        "would",
    }

    tokens = re.findall(r"\b[a-zA-Z][a-zA-Z']+\b", text.lower())
    filtered = [t for t in tokens if t not in stopwords and len(t) > 3]
    counts = Counter(filtered)
    return [w for w, _ in counts.most_common(max_themes)]
