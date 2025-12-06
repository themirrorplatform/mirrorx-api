# MirrorX Local Models - Complete Deployment & Architecture Guide

## Architecture Overview

The MirrorX local models layer enables sophisticated role-based LLM provider routing with seamless fallback support.

```
┌─────────────────────────────────────────────────────────────────┐
│                      FastAPI Application                        │
│                         (main.py)                               │
└────────────────────┬────────────────────────────────────────────┘
                     │ offline_only parameter
                     ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Orchestrator                                 │
│               (orchestrator.py)                                 │
│  - Semantic Analysis                                            │
│  - Logic Mapping                                               │
│  - Synthesis                                                    │
│  - Mirrorback Voice                                            │
└────────────────────┬────────────────────────────────────────────┘
                     │ role + messages + offline_only
                     ▼
┌─────────────────────────────────────────────────────────────────┐
│              MirrorxLocalRouter                                 │
│  (local/router.py)                                              │
│                                                                 │
│  1. Pick provider for role (from config)                       │
│  2. If offline_only=true, skip cloud                           │
│  3. Try primary provider                                        │
│  4. Fallback to next in list                                   │
│  5. Return response or error                                    │
└────────┬──────────────────┬──────────────────┬──────────────────┘
         │                  │                  │
    ┌────▼────┐        ┌────▼────┐       ┌────▼──────┐
    │   GGUF  │        │  Ollama │       │   Cloud   │
    │Provider │        │Provider │       │ Provider  │
    └────┬────┘        └────┬────┘       └────┬──────┘
         │                  │                  │
    ┌────▼────┐        ┌────▼────┐       ┌────▼──────┐
    │llama.cpp │        │ HTTP API │       │ OpenAI/  │
    │ models   │        │ local    │       │Anthropic │
    │ (local)  │        │ service  │       │ (cloud)  │
    └──────────┘        └──────────┘       └──────────┘
```

## Component Breakdown

### 1. Configuration System (`config/local_models.yaml`)

**Defines:**
- Which providers are available (GGUF, Ollama, Cloud)
- Default provider selection
- Per-role provider assignment
- Fallback ordering
- Performance parameters

**Example:**
```yaml
default_provider: "cloud"

providers:
  gguf:
    model_path: "/models/mirrorcore-q4_0.gguf"
    gpu_layers: 20

  ollama:
    base_url: "http://localhost:11434"
    model: "llama3:8b"

  cloud:
    openai_model: "gpt-4-turbo-preview"
    anthropic_model: "claude-3-5-sonnet-20241022"

modes:
  semantic_analysis: "gguf"        # Fast local parsing
  mirrorback_synthesis: "gguf"     # Fast local compression
  logic_map: "ollama"              # Capable local logic
  mirrorback_voice: "cloud"        # Best-quality generation
```

### 2. Provider Implementations

#### LLMProvider (Abstract Base)
- `llm_base.py`
- Defines interface: `chat()`, `health_check()`, `model_info()`
- All providers implement this for consistency

#### GGUF Provider
- `local/gguf_provider.py`
- Uses `llama-cpp-python` for llama.cpp models
- Supports GPU acceleration (`gpu_layers`)
- Local file-based inference
- No network latency, full privacy

#### Ollama Provider
- `local/ollama_provider.py`
- Connects to local Ollama HTTP service
- Supports any Ollama model
- Easy setup, managed by Ollama
- Slightly higher latency than GGUF (HTTP overhead)

#### Cloud Providers
- `local/cloud_provider.py`
- OpenAI wrapper (for GPT-4, etc.)
- Anthropic wrapper (for Claude)
- Uses official async clients
- Cloud latency but best quality

### 3. Router (`local/router.py`)

**Core Logic:**
1. Load configuration
2. Initialize all available providers
3. For each request:
   - Determine primary provider for role
   - Check offline_only flag
   - Try primary provider
   - Fallback to next in chain if error
   - Return response or raise error

**Methods:**
```python
router = get_router()

# Main method
response = await router.chat_for_role(
    role="semantic_analysis",
    messages=[...],
    offline_only=False,
)

# Utilities
health = await router.health_check()  # Check all providers
info = router.model_info()             # Get provider info
stats = router.get_stats()             # Usage statistics
```

### 4. Config Loader (`local/config.py`)

**Functions:**
- `load_config(path)` - Load YAML config
- `create_router(path)` - Initialize router
- `get_router()` - Get singleton instance
- `check_provider_health()` - Test providers
- `get_provider_stats()` - Get metrics

**Lazy Loading:**
- Singleton pattern ensures one router instance
- Loads on first call to `get_router()`
- Searches for `local_models.yaml` in standard locations

### 5. Offline Fallback (`local/offline.py`)

**MirrorbackLite:**
- Simplified reflection when cloud unavailable
- Uses local LLM for pattern extraction
- Deterministic template fallback if all fail
- Still maintains reflective quality

## Deployment Patterns

### Pattern 1: Cloud-First (Recommended Production)

**Use Case:** Maximum quality with resilience

```yaml
default_provider: "cloud"
fallback_order: ["cloud", "gguf", "ollama"]

modes:
  semantic_analysis: "cloud"
  mirrorback_synthesis: "cloud"
  logic_map: "cloud"
  mirrorback_voice: "cloud"
```

**Behavior:**
- Primary: Cloud (best quality)
- Fallback 1: GGUF (if cloud down)
- Fallback 2: Ollama (if GGUF unavailable)
- User never sees degradation

**Infrastructure:**
- Cloud API keys configured
- Optional: GGUF model for fallback
- Optional: Ollama for secondary fallback

### Pattern 2: Hybrid (Recommended for Speed)

**Use Case:** Fast parsing + quality generation

```yaml
default_provider: "gguf"

modes:
  semantic_analysis: "gguf"      # ~100ms local
  mirrorback_synthesis: "gguf"   # ~200ms local
  logic_map: "ollama"            # ~500ms local
  mirrorback_voice: "cloud"      # ~2000ms cloud
```

**Behavior:**
- Fast local models for parsing/synthesis
- Cloud only for main reflection
- Reduced total latency (parsing cached)
- Maintained quality

**Infrastructure:**
- GGUF model loaded locally
- Ollama service running (optional, for logic)
- Cloud API keys for mirrorback_voice

### Pattern 3: Fully Local (Offline Mode)

**Use Case:** Privacy, airplane mode, offline access

```yaml
default_provider: "gguf"
fallback_order: ["gguf", "ollama"]

modes:
  semantic_analysis: "gguf"
  mirrorback_synthesis: "gguf"
  logic_map: "gguf"
  mirrorback_voice: "gguf"

providers:
  cloud: {}  # Disabled
```

**Behavior:**
- All inference local
- Zero external network calls
- Full privacy guarantee
- Complete offline capability

**Infrastructure:**
- GGUF models for all roles
- Optional: Ollama for variety
- No cloud dependencies

### Pattern 4: Privacy-Enforced (HIPAA/Regulated)

**Use Case:** User data never leaves device

```yaml
privacy:
  force_local_semantic: true        # Parsing always local
  force_local_processing: true      # Input never to cloud
  no_external_retrieval: true       # No Perplexity

modes:
  semantic_analysis: "gguf"         # Must be local
  mirrorback_synthesis: "gguf"      # Must be local
  logic_map: "gguf"                 # Can be local or Ollama
  mirrorback_voice: "cloud"         # Generation only
```

**Behavior:**
- User text never leaves device
- Semantic analysis always local
- Generation can use cloud
- Compliant with privacy regulations

## Installation & Setup

### Step 1: Install Dependencies

```bash
cd /path/to/mirrorx-api

# Install main dependencies
pip install -r requirements.txt

# Install local model support
pip install llama-cpp-python pyyaml
```

### Step 2: Create Model Directory

```bash
mkdir -p ./models/mirrorx
```

### Step 3: Setup GGUF Model (Optional)

```bash
# Download quantized model
cd ./models/mirrorx
wget https://huggingface.co/.../model.gguf

# Verify
ls -lh model.gguf  # Should be ~4-7GB
```

### Step 4: Setup Ollama (Optional)

```bash
# Install from https://ollama.ai
# Then pull a model
ollama pull llama3:8b
ollama pull mistral:7b

# Start service
ollama serve  # Runs on http://localhost:11434
```

### Step 5: Configure

```yaml
# config/local_models.yaml
providers:
  gguf:
    model_path: "./models/mirrorx/model.gguf"
  ollama:
    base_url: "http://localhost:11434"
  cloud:
    openai_model: "gpt-4-turbo-preview"
    anthropic_model: "claude-3-5-sonnet-20241022"

modes:
  semantic_analysis: "gguf"
  mirrorback_voice: "cloud"
```

### Step 6: Test

```bash
# Check provider health
python -c "
import asyncio
from local.config import check_provider_health

async def test():
    health = await check_provider_health()
    print('Providers:', health)

asyncio.run(test())
"

# Should output: Providers: {'gguf': True, 'ollama': True, 'openai': True, 'anthropic': True}
```

## Integration with FastAPI

### Option 1: Add to main.py

```python
from local.config import get_router, check_provider_health
from typing import Optional

app = FastAPI()

@app.on_event("startup")
async def startup():
    global local_router
    local_router = get_router()
    health = await check_provider_health()
    logger.info(f"Local models: {health}")

@app.get("/api/health/local-models")
async def local_health():
    health = await local_router.health_check()
    stats = local_router.get_stats()
    return {"providers": health, "stats": stats}

@app.post("/api/reflect")
async def reflect(
    req: ReflectionRequest,
    x_offline: Optional[str] = Header(None),
):
    offline_only = x_offline == "1"
    # Pass to orchestrator
    result = await orchestrator.process_reflection(
        user_text=req.text,
        offline_only=offline_only,
    )
    return result
```

### Option 2: Update orchestrator.py

```python
from local.config import get_router

async def process_reflection(
    user_text: str,
    offline_only: bool = False,
    use_local_models: bool = True,
):
    if not use_local_models:
        return await legacy_process_reflection(user_text)
    
    router = get_router()
    
    # Step 1: Semantic analysis
    semantic = await router.chat_for_role(
        role="semantic_analysis",
        messages=[
            {"role": "system", "content": "Extract beliefs, questions..."},
            {"role": "user", "content": user_text},
        ],
        offline_only=offline_only,
    )
    
    # Step 2: Logic mapping
    logic = await router.chat_for_role(
        role="logic_map",
        messages=[...],
        offline_only=offline_only,
    )
    
    # Step 3-4: Synthesis and voice
    # ... (similar pattern)
    
    return response
```

## Monitoring & Observability

### Health Check Endpoint

```bash
curl http://localhost:8000/api/health/local-models
```

Response:
```json
{
  "status": "ok",
  "providers": {
    "gguf": true,
    "ollama": true,
    "openai": true,
    "anthropic": true
  },
  "models": {
    "gguf": {"provider": "gguf", "model_path": "...", ...},
    "ollama": {"provider": "ollama", "model": "llama3:8b", ...}
  },
  "stats": {
    "gguf": {"calls": 42, "errors": 0},
    "openai": {"calls": 15, "errors": 0}
  }
}
```

### Logging

```yaml
# In config/local_models.yaml
monitoring:
  log_llm_calls: true        # Log all requests
  track_provider_stats: true # Track usage
  log_fallbacks: true        # Log fallback events
```

### Metrics Collection

```python
stats = router.get_stats()
for provider, data in stats.items():
    print(f"{provider}: {data['calls']} calls, {data['errors']} errors")
```

## Performance Optimization

### GGUF Model Selection

| Model | Size (Q4) | Speed | Quality |
|-------|-----------|-------|---------|
| Mistral 7B | 4GB | Very Fast | Good |
| Llama 2 7B | 4GB | Very Fast | Good |
| Llama 3 8B | 5GB | Fast | Better |
| Llama 3 70B | 40GB | Slow | Excellent |

**Recommendation:** Start with Llama 3 8B (good balance)

### GPU Acceleration

```bash
# NVIDIA
pip install llama-cpp-python[cuda]
export CUDA_VISIBLE_DEVICES=0

# Apple Silicon
pip install llama-cpp-python[metal]

# AMD
pip install llama-cpp-python[rocm]
```

In config:
```yaml
providers:
  gguf:
    gpu_layers: -1  # Offload all layers
```

### Caching

```yaml
performance:
  semantic_cache_ttl: 300    # Cache semantic for 5min
  batch_local_requests: true # Batch requests
  local_max_tokens: 512      # Limit output
```

## Troubleshooting

### Provider Not Loading

```
WARNING: Failed to initialize GGUF provider: ...
```

Check:
1. Model file path exists
2. File is readable (permissions)
3. Sufficient disk space
4. llama-cpp-python installed

### All Providers Failed

```
RuntimeError: All providers failed for role=semantic_analysis
```

Check:
1. `await router.health_check()` - which providers available?
2. API keys set (OPENAI_API_KEY, ANTHROPIC_API_KEY)
3. Network connectivity to cloud services
4. Ollama service running (`curl http://localhost:11434/api/tags`)

### Slow Responses

**GGUF:** Enable GPU acceleration (`gpu_layers: -1`)
**Ollama:** Check network latency to Ollama service
**Cloud:** Check API rate limits and network

### Out of Memory

**GGUF:** Switch to smaller quantization (Q3 vs Q4)
**Ollama:** Reduce num_ctx or model size
**Cloud:** No issue (offloaded)

## Future: MirrorCore Fine-Tuned Model

When you train MirrorCore on your reflection data:

1. **Export as GGUF:**
   ```bash
   # After training
   python export_to_gguf.py --model mirrorcore-ft --output mirrorcore-ft-q4_0.gguf
   ```

2. **Deploy:**
   ```bash
   mkdir -p ./models/mirrorx/ft
   cp mirrorcore-ft-q4_0.gguf ./models/mirrorx/ft/
   ```

3. **Configure:**
   ```yaml
   providers:
     gguf:
       model_path: "./models/mirrorx/ft/mirrorcore-ft-q4_0.gguf"

   modes:
     mirrorback_voice: "gguf"  # Now using fine-tuned model!
   ```

4. **No code changes required** - config-driven

## Production Checklist

- [ ] `config/local_models.yaml` configured
- [ ] Dependencies installed: `pip install -r requirements.txt`
- [ ] GGUF models downloaded (if using GGUF)
- [ ] Ollama running and models pulled (if using Ollama)
- [ ] Cloud API keys set (OPENAI_API_KEY, ANTHROPIC_API_KEY)
- [ ] Health check passing: `await check_provider_health()`
- [ ] FastAPI endpoints updated with offline support
- [ ] Orchestrator integrated with router
- [ ] Monitoring enabled in config
- [ ] Tested all provider fallback paths
- [ ] Load tested with expected volume
- [ ] Logging configured for debugging

## Support & Debugging

Run examples:
```bash
cd local
python examples.py
```

Test individual providers:
```bash
python -c "
import asyncio
from local.config import get_router

async def test():
    router = get_router()
    
    # Test specific role
    resp = await router.chat_for_role(
        role='semantic_analysis',
        messages=[{'role': 'user', 'content': 'Hello'}],
        offline_only=True,
    )
    print(resp)

asyncio.run(test())
"
```

Check detailed logs:
```yaml
monitoring:
  log_llm_calls: true  # Logs all requests
```

Then run and check logs for:
- Provider selection logic
- Fallback events
- Error messages with context
