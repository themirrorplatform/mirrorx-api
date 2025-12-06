"""Thin adapter to existing mirrorcore implementation.

This module re-exports the existing `generate_mirrorback` and `mirrorcore_lint`
functions from `mirrorcore.py` so other code can import them from
`providers.claude_mirrorcore` instead of importing `mirrorcore` directly.
"""

from mirrorcore import generate_mirrorback, mirrorcore_lint

__all__ = ["generate_mirrorback", "mirrorcore_lint"]
