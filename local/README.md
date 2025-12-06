# MirrorX Local Models - Setup & Usage Guide

Complete local LLM inference layer for MirrorX with GGUF, Ollama, and offline capabilities.

## Quick Start

### 1. Install Dependencies

```bash
pip install -r requirements.txt
```

Key additions:
- `llama-cpp-python` - GGUF model loading
- `pyyaml` - Configuration management

### 2. Configure Local Models

Edit `config/local_models.yaml`:

```yaml
default_provider: "cloud"  # Options: cloud, gguf, ollama, hybrid

providers:
  gguf:
    model_path: "/models/mirrorx/mirrorcore-q4_0.gguf"
    gpu_layers: 20  # 0 = CPU only, -1 = all to GPU
    
  ollama:
    base_url: "http://localhost:11434"
    model: "llama3:8b"
    
  cloud:
    openai_model: "gpt-4-turbo-preview"
    anthropic_model: "claude-3-5-sonnet-20241022"

modes:
  semantic_analysis: "gguf"        # Local parsing
  mirrorback_synthesis: "gguf"     # Local compression
  logic_map: "ollama"              # Local logic
  mirrorback_voice: "cloud"        # Claude (best quality)
```

### 3. Setup Local Models

#### Option A: GGUF Models (Fastest, CPU/GPU)

1. Download quantized GGUF model:
   ```bash
   # Create models directory
   mkdir -p ./models/mirrorx
   
   # Download (e.g., Llama 2 7B Q4)
   # From: https://huggingface.co/TheBloke/Llama-2-7B-Chat-GGUF
   cd ./models/mirrorx
   wget https://huggingface.co/.../llama-2-7b-chat.Q4_K_M.gguf
   ```

2. Update config:
   ```yaml
   providers:
     gguf:
       model_path: "./models/mirrorx/llama-2-7b-chat.Q4_K_M.gguf"
       gpu_layers: 20  # Adjust based on GPU memory
   ```

#### Option B: Ollama (Easy, Managed)

1. Install Ollama: https://ollama.ai

2. Pull a model:
   ```bash
   ollama pull llama3:8b
   ```

3. Start Ollama service:
   ```bash
   ollama serve
   ```

4. Verify running:
   ```bash
   curl http://localhost:11434/api/tags
   ```

5. Update config:
   ```yaml
   providers:
     ollama:
       base_url: "http://localhost:11434"
       model: "llama3:8b"
   ```

### 4. Test Local Models

```bash
# Run examples
cd local
python -m examples.py

# Or test with Python
python -c "
import asyncio
from local.config import get_router, check_provider_health

async def test():
    print('Checking provider health...')
    health = await check_provider_health()
    print('Status:', health)
    
    router = get_router()
    resp = await router.chat_for_role(
        role='semantic_analysis',
        messages=[
            {'role': 'system', 'content': 'You are helpful.'},
            {'role': 'user', 'content': 'What is 2+2?'},
        ],
        offline_only=True,
    )
    print('Response:', resp[:100])

asyncio.run(test())
"
```

## Usage Patterns

### Pattern 1: Basic Chat

```python
from local.config import get_router

router = get_router()

response = await router.chat_for_role(
    role="semantic_analysis",
    messages=[
        {"role": "system", "content": "You are helpful."},
        {"role": "user", "content": "What is AI?"},
    ],
    max_tokens=200,
)
print(response)
```

### Pattern 2: Offline-Only Mode

```python
# Never call cloud providers, use local only
response = await router.chat_for_role(
    role="semantic_analysis",
    messages=messages,
    offline_only=True,  # ← Key parameter
)
```

### Pattern 3: Multi-Role Pipeline

```python
# Different providers for different roles
responses = {}

# Fast local parsing
responses["semantic"] = await router.chat_for_role(
    role="semantic_analysis",
    messages=semantic_messages,
    offline_only=False,  # Can use cloud as fallback
)

# Local logic analysis
responses["logic"] = await router.chat_for_role(
    role="logic_map",
    messages=logic_messages,
    offline_only=False,
)

# Cloud for best quality
responses["voice"] = await router.chat_for_role(
    role="mirrorback_voice",
    messages=voice_messages,
    offline_only=False,
)
```

### Pattern 4: Provider Health Checks

```python
from local.config import check_provider_health, get_router

# Check which providers are available
health = await check_provider_health()
print(health)  # {"gguf": True, "ollama": False, "openai": True, "anthropic": True}

# Get detailed info
router = get_router()
info = router.model_info()
print(info)  # Provider metadata

# Get usage stats
stats = router.get_stats()
print(stats)  # Call counts and errors per provider
```

## Integration with FastAPI

Add to `main.py`:

```python
from fastapi import FastAPI, Header
from typing import Optional
from local.config import get_router, check_provider_health

app = FastAPI()

@app.on_event("startup")
async def startup():
    global local_router
    local_router = get_router()
    health = await check_provider_health()
    print(f"Local models ready: {health}")

@app.get("/api/health/local-models")
async def health_endpoint():
    health = await local_router.health_check()
    return {"providers": health}

@app.post("/api/reflect")
async def reflect(req: ReflectionRequest, x_offline: Optional[str] = Header(None)):
    offline_only = x_offline == "1"
    
    # Use local router in orchestrator
    response = await orchestrator.process_reflection(
        user_text=req.text,
        offline_only=offline_only,
    )
    return response
```

Client usage:

```bash
# Normal request (cloud + local fallback)
curl -X POST http://localhost:8000/api/reflect \
  -H "Content-Type: application/json" \
  -d '{"text": "I feel stuck..."}'

# Offline-only (local models only)
curl -X POST http://localhost:8000/api/reflect \
  -H "X-Offline: 1" \
  -H "Content-Type: application/json" \
  -d '{"text": "I feel stuck..."}'
```

## Deployment Scenarios

### Cloud-First (Production)

```yaml
default_provider: "cloud"
fallback_order: ["cloud", "gguf", "ollama"]
```

- Uses cloud by default
- Falls back to local if cloud unavailable
- Seamless, zero user-visible degradation

### Hybrid (Best Performance)

```yaml
default_provider: "gguf"
modes:
  semantic_analysis: "gguf"
  mirrorback_synthesis: "gguf"
  mirrorback_voice: "cloud"  # Claude for quality
```

- Fast local models for parsing/synthesis
- Cloud for main reflection
- Reduced latency, maintained quality

### Fully Local (Offline)

```yaml
default_provider: "gguf"
modes:
  semantic_analysis: "gguf"
  mirrorback_synthesis: "gguf"
  logic_map: "gguf"
  mirrorback_voice: "gguf"
fallback_order: ["gguf"]
```

- Completely offline operation
- No external API calls
- Full privacy

## Model Recommendations

### Parsing / Semantic Analysis
- **Llama 2 7B** (fastest)
- **Mistral 7B** (good accuracy)
- Quantized Q4 or Q5

### Logic / Synthesis
- **Llama 3 8B** (best balance)
- **Mistral 7B** (slightly faster)
- Quantized Q4 or Q5

### Main Reflection (mirrorback_voice)
- **Claude 3.5 Sonnet** (best, keep in cloud)
- **Llama 3** (local fallback)
- Future: **MirrorCore fine-tuned model**

## Advanced Configuration

### GPU Acceleration

For NVIDIA GPU:
```bash
pip install llama-cpp-python[cuda]
```

In config:
```yaml
providers:
  gguf:
    gpu_layers: -1  # Offload all layers to GPU
    threads: 6      # CPU threads for remainder
```

### Ollama with GPU

```bash
# NVIDIA
CUDA_VISIBLE_DEVICES=0 ollama serve

# Apple Silicon
ollama serve  # GPU automatic
```

### Performance Tuning

```yaml
performance:
  semantic_cache_ttl: 300    # Cache semantic results
  batch_local_requests: true # Batch requests
  local_max_tokens: 512      # Limit output size

monitoring:
  log_llm_calls: true        # Verbose logging
  track_provider_stats: true # Usage metrics
  log_fallbacks: true        # Log fallback events
```

## Monitoring & Stats

Check provider health:
```python
health = await router.health_check()
# {"gguf": True, "ollama": False, "openai": True, "anthropic": True}
```

Get usage statistics:
```python
stats = router.get_stats()
# {
#   "gguf": {"calls": 42, "errors": 0},
#   "ollama": {"calls": 0, "errors": 1},
#   "openai": {"calls": 15, "errors": 0},
#   "anthropic": {"calls": 12, "errors": 0},
# }
```

## Troubleshooting

### GGUF Model Not Loading

```
FileNotFoundError: GGUF model not found: /path/to/model.gguf
```

- Verify file path exists
- Check config `model_path` is absolute or correct relative path
- Ensure file is readable

### Ollama Connection Error

```
RuntimeError: Ollama service unavailable at http://localhost:11434
```

- Start Ollama: `ollama serve`
- Verify service running: `curl http://localhost:11434/api/tags`
- Check config `base_url` matches Ollama service address

### All Providers Failed

```
RuntimeError: All providers failed for role=...
```

- Check `health_endpoint` to see which providers are available
- Verify API keys (OPENAI_API_KEY, ANTHROPIC_API_KEY) for cloud
- Check local model files exist and are readable
- Review logs for specific errors

### Slow Responses

- CPU-bound: Check GGUF model is GPU-accelerated (gpu_layers > 0)
- Network: Check Ollama latency (test with curl)
- Tokens: Reduce max_tokens in config/request
- Model size: Use smaller quantization (Q4 vs Q8)

## Future: MirrorCore Fine-Tuned Model

When you train a MirrorCore model:

1. Export as GGUF quantized model
2. Place in `./models/mirrorx/mirrorcore-ft-q4_0.gguf`
3. Update config:
   ```yaml
   providers:
     gguf:
       model_path: "./models/mirrorx/mirrorcore-ft-q4_0.gguf"
   ```
4. Enable for all roles:
   ```yaml
   modes:
     semantic_analysis: "gguf"
     mirrorback_synthesis: "gguf"
     logic_map: "gguf"
     mirrorback_voice: "gguf"
   ```

No code changes needed—just config updates.

## Files Structure

```
local/
  __init__.py              # Package exports
  llm_base.py             # Abstract LLMProvider
  gguf_provider.py        # GGUF implementation
  ollama_provider.py      # Ollama implementation
  cloud_provider.py       # OpenAI/Anthropic wrapper
  router.py               # LocalModelRouter
  config.py               # Config loader
  offline.py              # Mirrorback Lite fallback
  examples.py             # Usage examples
  INTEGRATION.md          # Integration guide

config/
  local_models.yaml       # Configuration

models/
  mirrorx/
    (GGUF model files)
```

## Support

For issues or questions:
1. Check troubleshooting section above
2. Review logs with `log_llm_calls: true`
3. Test individual providers with examples.py
4. Check provider health: `await check_provider_health()`
