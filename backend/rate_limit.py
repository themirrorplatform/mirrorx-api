"""
In-memory rate limiting per (user_id, service).

Fixed-window rate limiting using a per-process dictionary.
Good for early low-traffic use. Scale to Redis later if needed.
"""

import time
from collections import defaultdict
from fastapi import HTTPException

# Dict[(user_id, service) -> list[timestamps]]
_rate_state: dict[tuple[str, str], list[int]] = defaultdict(list)


def check_rate_limit(
    user_id: str,
    service: str,
    limit_per_window: int,
    window_seconds: int = 60,
) -> None:
    """
    Check if request is within rate limit.
    
    Raises HTTPException 429 if limit exceeded.
    
    Args:
        user_id: Unique user identifier
        service: Service name (e.g., "openai", "claude", "gemini")
        limit_per_window: Max requests allowed in window
        window_seconds: Time window in seconds (default 60)
    """
    now = int(time.time())
    key = (user_id, service)
    window_start = now - window_seconds

    timestamps = _rate_state[key]
    # Keep only recent timestamps (within window)
    recent = [t for t in timestamps if t >= window_start]
    _rate_state[key] = recent

    if len(recent) >= limit_per_window:
        raise HTTPException(
            status_code=429,
            detail=f"Rate limit exceeded for {service}. Try again soon.",
        )

    recent.append(now)
