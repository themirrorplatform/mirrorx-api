"""
In-memory TTL cache using hash-based keys.

Per-process cache with automatic expiration. Good for early low-traffic use.
Scale to Redis later if needed.
"""

import time
import hashlib
import json
from typing import Any, Awaitable, Callable

# Dict[key -> (expires_at, value_json)]
_cache: dict[str, tuple[float, str]] = {}


def _make_key(prefix: str, payload: Any) -> str:
    """Generate cache key by hashing payload."""
    raw = json.dumps(payload, sort_keys=True, default=str)
    h = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    return f"{prefix}:{h}"


async def cached_call(
    prefix: str,
    payload: Any,
    ttl_seconds: int,
    call: Callable[[], Awaitable[Any]],
) -> Any:
    """
    Execute an async function with caching.
    
    If result exists and hasn't expired, return cached value.
    Otherwise, call the function, cache the result, and return it.
    
    Args:
        prefix: Cache key prefix (e.g., "mirrorback")
        payload: Request payload to hash for cache key
        ttl_seconds: Time-to-live for cache entry
        call: Async function to call if cache miss
        
    Returns:
        Cached or freshly computed result
    """
    now = time.time()
    key = _make_key(prefix, payload)

    entry = _cache.get(key)
    if entry is not None:
        expires_at, value_json = entry
        if expires_at > now:
            return json.loads(value_json)

    # Cache miss or expired; call the function
    result = await call()
    _cache[key] = (now + ttl_seconds, json.dumps(result, default=str))
    return result
