"""
MirrorX Local Models - Integration Guide

This guide shows how to integrate the LocalModelRouter into:
1. main.py (FastAPI endpoints)
2. orchestrator.py (reflection pipeline)
"""

# ============================================================================
# INTEGRATION WITH main.py (FastAPI)
# ============================================================================

"""
In main.py, add the following:

1. Import local models router
2. Initialize on startup
3. Add offline_only support to endpoints
4. Add health check endpoint

EXAMPLE CODE:

from fastapi import FastAPI, Header, Request
from typing import Optional
from local.config import get_router, check_provider_health
import logging

app = FastAPI()
logger = logging.getLogger(__name__)

# Initialize local router on startup
@app.on_event("startup")
async def startup_event():
    global local_router
    try:
        local_router = get_router()
        health = await check_provider_health()
        logger.info(f"Local models initialized. Health: {health}")
    except Exception as e:
        logger.warning(f"Local models not available: {e}")
        local_router = None

# Add health endpoint
@app.get("/api/health/local-models")
async def local_models_health():
    if not local_router:
        return {"status": "unavailable"}
    
    health = await local_router.health_check()
    info = local_router.model_info()
    stats = local_router.get_stats()
    
    return {
        "status": "ok" if any(health.values()) else "degraded",
        "providers": health,
        "models": info,
        "stats": stats,
    }

# Add offline mode support to endpoints
@app.post("/api/reflect")
async def reflect(
    req: ReflectionRequest,
    x_offline: Optional[str] = Header(None),
):
    # User can request offline-only mode via header
    offline_only = (x_offline == "1") or getattr(req, "offline_only", False)
    
    logger.info(f"Reflection requested. offline_only={offline_only}")
    
    # Pass offline_only through to orchestrator
    result = await orchestrator.process_reflection(
        user_id=req.user_id,
        text=req.text,
        offline_only=offline_only,
    )
    
    return result

# Usage from client:
# POST /api/reflect
# Headers: X-Offline: 1
# Body: {"user_id": "...", "text": "..."}
"""

# ============================================================================
# INTEGRATION WITH orchestrator.py
# ============================================================================

"""
In orchestrator.py, replace individual provider calls with local_router:

BEFORE (separate provider calls):

async def process_reflection_orchestrated(user_id, user_text, ...):
    # Semantic analysis with OpenAI
    semantic = await openai_semantic_analysis(user_text)
    
    # Logic analysis with Gemini
    logic = await gemini_logic_analysis(user_text)
    
    # Mirrorback synthesis with OpenAI
    synthesis = await openai_synthesis(semantic, logic)
    
    # Mirrorback voice with Claude
    response = await claude_mirrorback(synthesis)
    
    return response

AFTER (using local_router for roles):

async def process_reflection_orchestrated(
    user_id,
    user_text,
    offline_only=False,
    use_local_models=True,
):
    if not use_local_models or not local_router:
        # Fallback to legacy orchestrator
        return await legacy_process_reflection_orchestrated(user_id, user_text)
    
    try:
        # Step 1: Semantic analysis
        semantic_resp = await local_router.chat_for_role(
            role="semantic_analysis",
            messages=[
                {
                    "role": "system",
                    "content": "Extract core question, beliefs, emotional state.",
                },
                {"role": "user", "content": user_text},
            ],
            max_tokens=300,
            offline_only=offline_only,
        )
        
        # Step 2: Logic analysis
        logic_resp = await local_router.chat_for_role(
            role="logic_map",
            messages=[
                {
                    "role": "system",
                    "content": "Identify claims and contradictions.",
                },
                {"role": "user", "content": user_text},
            ],
            max_tokens=300,
            offline_only=offline_only,
        )
        
        # Step 3: Synthesis
        synthesis_resp = await local_router.chat_for_role(
            role="mirrorback_synthesis",
            messages=[
                {
                    "role": "system",
                    "content": "Create compressed mirrorback plan.",
                },
                {
                    "role": "user",
                    "content": f"Semantic: {semantic_resp}\\nLogic: {logic_resp}",
                },
            ],
            max_tokens=300,
            offline_only=offline_only,
        )
        
        # Step 4: Mirrorback voice (final reflection)
        voice_resp = await local_router.chat_for_role(
            role="mirrorback_voice",
            messages=[
                {
                    "role": "system",
                    "content": "Generate warm, reflective response.",
                },
                {"role": "user", "content": user_text},
            ],
            max_tokens=500,
            offline_only=offline_only,
        )
        
        # Step 5: Apply guardrails/filter
        filtered = await gpt_filter_mirrorback(voice_resp)
        
        # Step 6: Return response
        return {
            "reflection": filtered,
            "metadata": {
                "provider_used": "local" if offline_only else "hybrid",
                "offline_only": offline_only,
            }
        }
        
    except Exception as e:
        logger.error(f"Local models reflection failed: {e}")
        if offline_only:
            # Offline mode: use lite fallback
            from local.offline import get_mirrorback_lite
            lite = get_mirrorback_lite(local_router)
            return await lite.generate_offline_reflection(user_text)
        else:
            # Hybrid mode: fallback to cloud
            return await legacy_process_reflection_orchestrated(user_id, user_text)

"""

# ============================================================================
# CONFIGURATION FOR DIFFERENT SCENARIOS
# ============================================================================

"""
Scenario 1: Cloud-First with Local Fallback (Recommended for Production)

Config:
  default_provider: "cloud"
  modes:
    semantic_analysis: "cloud"
    mirrorback_synthesis: "cloud"
    mirrorback_voice: "cloud"
  fallback_order: ["cloud", "gguf", "ollama"]

Behavior:
  - Uses cloud by default for performance
  - Falls back to local models if cloud unavailable
  - User never sees degradation (seamless fallback)


Scenario 2: Hybrid (Fast + Capable)

Config:
  default_provider: "gguf"
  modes:
    semantic_analysis: "gguf"          # Fast parsing (local)
    mirrorback_synthesis: "gguf"       # Fast compression (local)
    logic_map: "ollama"                # More capable (Ollama)
    mirrorback_voice: "cloud"          # Best quality (Claude)
  fallback_order: ["gguf", "ollama", "cloud"]

Behavior:
  - Local models handle fast, deterministic tasks
  - Cloud used for main mirrorback voice (Claude)
  - Reduces latency, maintains quality


Scenario 3: Fully Local (Airplane Mode)

Config:
  default_provider: "gguf"
  providers:
    gguf:
      model_path: "/models/mirrorcore-q4_0.gguf"
    ollama: (empty or disabled)
    cloud: (empty or disabled)
  modes:
    semantic_analysis: "gguf"
    mirrorback_synthesis: "gguf"
    logic_map: "gguf"
    mirrorback_voice: "gguf"
  fallback_order: ["gguf"]

Behavior:
  - Completely offline operation
  - No external API calls
  - All inference on local hardware


Scenario 4: Privacy-First (No User Data to Cloud)

Config:
  default_provider: "gguf"
  privacy:
    force_local_semantic: true         # Semantic never sent to cloud
    force_local_processing: true       # User input never to cloud
    no_external_retrieval: true        # No Perplexity

Behavior:
  - Semantic analysis (parsing) always local
  - User text never reaches cloud
  - Cloud only used for generation (if needed)
  - Respects privacy constraints
"""

# ============================================================================
# DEPLOYMENT CONSIDERATIONS
# ============================================================================

"""
1. GGUF Model Files

   For GGUF models, you need quantized model files:
   
   - Llama 2 7B: ~4GB (Q4 quantization)
   - Llama 3 8B: ~5GB (Q4 quantization)
   - Mistral 7B: ~4GB (Q4 quantization)
   - Future MirrorCore: TBD
   
   Download from:
   - Hugging Face: huggingface.co/TheBloke/
   - GGUF Quant Models: huggingface.co/collections/TheBloke/
   
   Place in: ./models/mirrorx/ (or set model_path in config)


2. Ollama Setup

   Install from: https://ollama.ai
   
   Pull models:
   $ ollama pull llama3:8b
   $ ollama pull mistral:7b
   
   Run service:
   $ ollama serve
   
   Verify:
   $ curl http://localhost:11434/api/tags


3. GPU Acceleration

   For GGUF with GPU:
   - Install llama-cpp-python with GPU support:
     pip install llama-cpp-python[cuda]  # NVIDIA
     pip install llama-cpp-python[metal]  # Apple Silicon
   
   - Set gpu_layers: -1 in config to offload all layers to GPU


4. Monitoring

   Enable monitoring in config:
   
   monitoring:
     log_llm_calls: true        # Verbose logging
     track_provider_stats: true # Usage metrics
     log_fallbacks: true        # Log fallback events
   
   Access stats via:
   - GET /api/health/local-models
   - router.get_stats()


5. Resource Limits

   Set reasonable limits in config:
   
   performance:
     local_max_tokens: 512      # Limit local model output
     semantic_cache_ttl: 300    # Cache semantic results
     batch_local_requests: true # Batch for throughput
"""

# ============================================================================
# TESTING LOCAL MODELS
# ============================================================================

"""
Run examples:

$ cd local
$ python -m examples.py

Or test individual scenarios:

$ python -c "
import asyncio
from local.config import get_router

async def test():
    router = get_router()
    health = await router.health_check()
    print('Provider health:', health)
    
    # Test offline mode
    response = await router.chat_for_role(
        role='semantic_analysis',
        messages=[
            {'role': 'system', 'content': 'You are helpful.'},
            {'role': 'user', 'content': 'Hi!'},
        ],
        offline_only=True,
    )
    print('Offline response:', response[:100])

asyncio.run(test())
"
"""
