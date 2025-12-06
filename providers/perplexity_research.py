"""Perplexity research client (web-search brain)

Purpose:
- Provide `research(query: str) -> str` that returns a concise, grounded
  summary suitable for feeding into MirrorCore context.

Design decisions:
- If `PERPLEXITY_API_KEY` is not set, return a short local stub so local dev
  can proceed without network calls.
- If the key is present, attempt a single HTTP request to Perplexity's API
  (this file uses a simple, generic HTTP call; consult Perplexity docs and
  update the endpoint/response parsing as needed).
"""

import os
import logging
import json
import asyncio
import time
from typing import Dict, Any, List
from dotenv import load_dotenv

load_dotenv()

logger = logging.getLogger("mirrorx.perplexity")

# Read configuration after loading .env
PERPLEXITY_API_KEY = os.getenv("PERPLEXITY_API_KEY")
PERPLEXITY_CACHE_TTL = int(os.getenv("PERPLEXITY_CACHE_TTL", "3600"))
PERPLEXITY_RATE_LIMIT_PER_MIN = int(os.getenv("PERPLEXITY_RATE_LIMIT_PER_MIN", "60"))
_CACHE_PATH = os.path.join(os.path.dirname(__file__), "..", ".cache", "perplexity_cache.json")

# In-process rate-limiter state (simple fixed window)
_rate_window_start = 0
_rate_count = 0


def _ensure_cache_dir():
  cache_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".cache"))
  if not os.path.isdir(cache_dir):
    try:
      os.makedirs(cache_dir, exist_ok=True)
    except Exception:
      pass


def _load_cache() -> Dict[str, Any]:
  _ensure_cache_dir()
  try:
    with open(_CACHE_PATH, "r", encoding="utf-8") as fh:
      return json.load(fh)
  except Exception:
    return {}


def _save_cache(cache: Dict[str, Any]) -> None:
  _ensure_cache_dir()
  tmp = _CACHE_PATH + ".tmp"
  with open(tmp, "w", encoding="utf-8") as fh:
    json.dump(cache, fh, ensure_ascii=False, indent=2)
  try:
    os.replace(tmp, _CACHE_PATH)
  except Exception:
    try:
      os.remove(_CACHE_PATH)
    except Exception:
      pass
    os.replace(tmp, _CACHE_PATH)


def _in_rate_limit() -> bool:
  """Simple fixed-window per-process rate limiter."""
  global _rate_window_start, _rate_count
  now = int(time.time())
  window = 60
  if _rate_window_start == 0 or now - _rate_window_start >= window:
    _rate_window_start = now
    _rate_count = 0
  if _rate_count >= PERPLEXITY_RATE_LIMIT_PER_MIN:
    return False
  _rate_count += 1
  return True


def _synth_summary_from_snippets(snippets: List[str]) -> str:
  # Very small heuristic synth: take first 2 snippets and their first sentences
  pieces = []
  for s in snippets[:3]:
    s = s.strip()
    if not s:
      continue
    # split into sentences by period
    first_sent = s.split(".")
    if first_sent:
      pieces.append(first_sent[0].strip())
  if not pieces:
    return ""
  # join into a 2-3 sentence summary
  return ". ".join(pieces[:3]) + ("." if not pieces[0].endswith(".") else "")


async def research(query: str) -> Dict[str, Any]:
  """Run a brief web research pass and return structured JSON.

  Returns a dict of the form:
    { summary: str, sources: [{title,url,snippet}], raw: <raw-sdk-response-or-string> }

  Uses a file-backed cache with TTL and a simple per-process rate limiter.
  """
  key = query.strip().lower()

  # check cache
  cache = _load_cache()
  entry = cache.get(key)
  if entry:
    age = int(time.time()) - int(entry.get("ts", 0))
    if age <= PERPLEXITY_CACHE_TTL:
      logger.debug("Perplexity cache hit for query: %s (age=%s)", query, age)
      return entry.get("value")

  if not PERPLEXITY_API_KEY:
    logger.info("Perplexity API key not set — returning local stub summary")
    value = {"summary": f"(no Perplexity key) Quick summary: {query[:140]}...", "sources": [], "raw": None}
    cache[key] = {"ts": int(time.time()), "value": value}
    _save_cache(cache)
    return value

  if not _in_rate_limit():
    logger.warning("Perplexity rate limit exceeded locally — returning cached or error stub")
    if entry and "value" in entry:
      return entry["value"]
    return {"summary": "(rate-limited) Try again later", "sources": [], "raw": None}

  try:
    from perplexity import Perplexity  # type: ignore

    def _sync_search(q: str):
      client = Perplexity(api_key=PERPLEXITY_API_KEY)
      search = client.search.create(query=q, max_results=6, max_tokens_per_page=1024)
      results_list = []
      raw = []
      for r in getattr(search, "results", [])[:6]:
        title = getattr(r, "title", None) or getattr(r, "source_title", None)
        url = getattr(r, "url", None) or getattr(r, "source_url", None)
        snippet = getattr(r, "snippet", None) or getattr(r, "summary", None) or getattr(r, "text", None)
        raw.append({"title": title, "url": url, "snippet": snippet, "raw_obj": repr(r)})
        results_list.append({"title": title, "url": url, "snippet": snippet})
      # build a concise synthesized summary
      snippets = [r.get("snippet", "") or "" for r in results_list]
      summary = _synth_summary_from_snippets(snippets)
      if not summary:
        # fallback: join first 512 chars of snippets
        summary = " ".join(snippets)[:512]
      return {"summary": summary, "sources": results_list, "raw": raw}

    value = await asyncio.to_thread(_sync_search, query)

    # cache it
    cache[key] = {"ts": int(time.time()), "value": value}
    try:
      _save_cache(cache)
    except Exception:
      logger.debug("Failed saving Perplexity cache")
    return value
  except ModuleNotFoundError:
    logger.info("Perplexity SDK not installed; please pip install perplexityai")
    value = {"summary": f"(perplexity-sdk-missing) Quick summary: {query[:140]}...", "sources": [], "raw": None}
    cache[key] = {"ts": int(time.time()), "value": value}
    _save_cache(cache)
    return value
  except Exception as exc:  # pragma: no cover - network/failure
    logger.exception("Perplexity research failed: %s", exc)
    value = {"summary": f"(perplexity-error) Quick summary: {query[:200]}", "sources": [], "raw": None}
    cache[key] = {"ts": int(time.time()), "value": value}
    try:
      _save_cache(cache)
    except Exception:
      pass
    return value
