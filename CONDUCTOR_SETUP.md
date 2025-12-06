# Conductor Setup Guide

Quick guide to get the Conductor running in your MirrorX installation.

## 1. Install Dependencies

```bash
pip install -r requirements.txt
```

New dependencies added:
- `openai` - For semantic parsing and identity merging
- `google-generativeai` - For logic mapping with Gemini
- `hume` - For emotional sensing

## 2. Set Environment Variables

Add these to your `.env` file:

```bash
# ============================================================================
# CONDUCTOR CONFIGURATION
# ============================================================================

# Feature flag (set to "false" to use legacy orchestrator)
USE_CONDUCTOR=true

# ============================================================================
# AI PROVIDER API KEYS
# ============================================================================

# Required: Claude for mirrorback generation
ANTHROPIC_API_KEY=your_anthropic_key_here

# Required: OpenAI for semantic parsing, identity merge, safety filter
OPENAI_API_KEY=your_openai_key_here

# Optional: Google Gemini for logic mapping (gracefully degrades if missing)
GOOGLE_API_KEY=your_google_key_here

# Optional: Perplexity for grounding (only used when external facts needed)
PERPLEXITY_API_KEY=your_perplexity_key_here

# Optional: Hume for rich emotion detection (falls back to tone detection)
HUME_API_KEY=your_hume_key_here

# ============================================================================
# MODEL SELECTION
# ============================================================================

ANTHROPIC_MODEL=claude-3-5-sonnet-20241022
OPENAI_MODEL=gpt-4-turbo-preview
GEMINI_MODEL=gemini-1.5-pro

# ============================================================================
# MIRRORCORE PROMPT
# ============================================================================

MIRRORCORE_PROMPT_FILE=mirrorcore_system_prompt.txt
```

## 3. Run Database Migrations

### Option A: Supabase Dashboard

1. Go to your Supabase project
2. Navigate to SQL Editor
3. Copy contents of `migrations/001_conductor_tables.sql`
4. Run the migration

### Option B: psql Command Line

```bash
psql $DATABASE_URL -f migrations/001_conductor_tables.sql
```

This creates:
- `mx_identity_snapshots` - Stores evolving identity state
- `mx_conductor_bundles` - Stores full analysis bundles

## 4. Test the Installation

### Quick Health Check

```bash
curl http://localhost:8000/health
```

### Test Reflection Endpoint

```bash
curl -X POST http://localhost:8000/api/reflect \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "test-user-123",
    "reflection_text": "I feel stuck in the same patterns again."
  }'
```

You should see a response with:
- `mirrorback`: The reflective response
- `tone`: Detected emotion
- `lint_passed`: Whether it passed MirrorCore linting
- `reflection_id`: UUID of stored reflection

### Test with Python

```python
import httpx

async with httpx.AsyncClient() as client:
    response = await client.post(
        "http://localhost:8000/api/reflect",
        json={
            "user_id": "test-user-123",
            "reflection_text": "I keep saying I want change but never do anything."
        }
    )
    result = response.json()
    print(result["mirrorback"])
```

## 5. Monitor Logs

Watch for conductor activity:

```bash
# Start server with verbose logging
uvicorn main:app --reload --log-level debug
```

Look for log lines like:
```
INFO: Starting conductor orchestration for user abc-123
INFO: Step 1: Analyzing emotion
INFO: Emotion detected: frustrated (valence: -0.3, intensity: 0.7)
INFO: Step 2: Semantic analysis
...
INFO: Conductor orchestration complete
```

## 6. Verify Identity Tracking

After a few reflections, check that identity is being tracked:

```python
from database import get_identity_snapshot

snapshot = get_identity_snapshot("test-user-123")
print(f"Tensions: {snapshot.tensions}")
print(f"Paradoxes: {snapshot.paradoxes}")
print(f"Loops: {snapshot.recurring_loops}")
```

## Troubleshooting

### Issue: "OpenAI API key not set"

**Solution**: Make sure `OPENAI_API_KEY` is in your `.env` file and the file is loaded.

```python
from dotenv import load_dotenv
load_dotenv()
```

### Issue: Conductor falls back to empty responses

**Cause**: API keys missing or providers failing

**Check**:
```bash
# Test individual providers
python -c "
from conductor_providers import analyze_emotion
import asyncio
result = asyncio.run(analyze_emotion('test'))
print(result)
"
```

### Issue: Database errors about missing tables

**Solution**: Run the migration:
```bash
psql $DATABASE_URL -f migrations/001_conductor_tables.sql
```

### Issue: High latency

The conductor makes multiple API calls. Latency is ~3-8 seconds depending on providers.

**Optimizations**:
- Set `GOOGLE_API_KEY=""` to skip Gemini logic mapping
- Set `PERPLEXITY_API_KEY=""` to skip grounding
- Use faster models: `OPENAI_MODEL=gpt-3.5-turbo`

### Issue: Want to use legacy orchestrator

Set in `.env`:
```bash
USE_CONDUCTOR=false
```

## Feature Flags

### Gradual Rollout

You can enable conductor for specific users:

```python
# In main.py
use_conductor = os.getenv("USE_CONDUCTOR", "true").lower() == "true"

# Or per-user:
use_conductor = user_id in CONDUCTOR_BETA_USERS
```

### A/B Testing

```python
import hashlib

def should_use_conductor(user_id: str) -> bool:
    """50% of users get conductor"""
    hash_val = int(hashlib.md5(user_id.encode()).hexdigest(), 16)
    return hash_val % 2 == 0
```

## Next Steps

1. Review `CONDUCTOR.md` for full architecture documentation
2. Check logs to see the 8-step pipeline in action
3. Query `mx_identity_snapshots` to see identity evolution
4. Query `mx_conductor_bundles` to analyze orchestrator output
5. Adjust tone decision matrix in `conductor_tone.py` if needed

## Getting Help

- Architecture questions: See `CONDUCTOR.md`
- API errors: Check logs with `--log-level debug`
- Database issues: Verify migrations ran successfully
- Provider issues: Test each provider individually

## Advanced Configuration

### Custom Tone Matrix

Edit `conductor_tone.py` to adjust how MirrorX responds to different emotional states.

### Custom Identity Delta Logic

Edit `conductor_providers.py` → `compute_identity_delta()` to change how identity evolves.

### Adding New Providers

1. Add functions to `conductor_providers.py`
2. Add steps to `conductor.py`
3. Update `OrchestratorBundle` in `conductor_models.py`
4. Update documentation
