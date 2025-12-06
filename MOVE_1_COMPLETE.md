# MOVE 1 COMPLETE: Unified Backend

## What Changed

### The Split Brain Problem (Before)
- **Cloud Run** deployed `backend/main.py` — a simplified stub that tried to import root modules
- **Root** had the actual brain (`main.py` with conductor + identity + evolution)
- Result: Users in production got a simplified MirrorX, not the full system

### The Solution (Now)
- **Dockerfile** now builds from root, copying all modules (conductor, identity, evolution, etc.)
- **Entrypoint** is root `main.py` — the one that actually runs the full pipeline
- **.dockerignore** excludes dev artifacts (tests, docs, local models, frontend)
- **Cloud Run** will now run the REAL MirrorX

---

## Backend Integration Status

### ✅ Conductor Pipeline (8+ Stages)
Root `main.py` at line 217 calls:
```python
result = await conductor_handle_reflection(
    user_id=user_id,
    text=reflection_text,
    previous_identity=previous_identity,
)
```

This runs:
1. Emotional scan (Hume)
2. Semantic parse (OpenAI)
3. Identity merge (OpenAI)
4. Logic & paradox map (Gemini)
5. Conditional grounding (Perplexity)
6. Tone decision
7. Mirrorback draft (Claude)
8. Safety & style filter + identity delta (OpenAI)

### ✅ Identity Delta Applied to DB
Root `main.py` at line 231 calls:
```python
apply_identity_delta_to_db(
    supabase_client=supabase,
    reflection_id=result.reflection_id,
    user_id=user_id,
    identity_delta=result.identity_delta,
    bundle=result.bundle
)
```

This triggers (see `identity_graph.py:25-131`):
- Delta applied to relational tables (tensions, loops, beliefs)
- Graph layer updated (nodes, edges, weights)
- **Evolution detection** (line 105-113)
- Identity snapshot rebuilt with graph state

### ✅ Evolution Events Returned to User
Root `main.py` at line 270-311 now:
- Fetches recent evolution events from `mirrorx_evolution_events` table
- Extracts tensions and loops from identity
- Builds delta summary
- Returns in `ReflectResponse`:
  - `evolution_events`: List[str] (growth, loop, tension_shift, etc.)
  - `tensions`: List[str] (top 5)
  - `loops`: List[str] (top 5)
  - `identity_delta_summary`: Optional[str]

---

## New Endpoints

### GET /api/user/{user_id}/identity
Returns:
- Active tensions
- Recurring loops
- Beliefs
- Dominant tension
- Big question
- Emotional baseline
- Graph state (top themes, connections)
- Oscillation pattern

### GET /api/user/{user_id}/graph
Returns:
- **Nodes**: themes (concepts, tensions, beliefs) with weights
- **Edges**: relationships with weights
- For frontend graph visualization

### GET /api/user/{user_id}/evolution
Returns:
- Evolution timeline (growth, stagnation, loops, tension shifts)
- Event type, description, timestamp, reflection_id, metadata
- Last N events (default 20)

---

## What This Means

### Before (Cloud Run)
User hits `/api/reflect` → simplified orchestrator → single model → no identity tracking → no evolution signals → generic reflection

### Now (Cloud Run)
User hits `/api/reflect` → full conductor → 8-stage multi-AI pipeline → identity delta applied → graph updated → evolution detected → rich response with tensions/loops/signals

---

## Deployment Readiness

### ✅ Dockerfile
- Builds from root
- Excludes `llama-cpp-python` and `pytest` (cloud-only deps)
- Installs gunicorn
- Uses appropriate timeout (120s) and workers (2) for conductor pipeline

### ✅ Environment Variables Needed
Set in Cloud Run:
- `SUPABASE_URL`
- `SUPABASE_KEY`
- `ANTHROPIC_API_KEY`
- `OPENAI_API_KEY`
- `GEMINI_API_KEY` (or `GOOGLE_APPLICATION_CREDENTIALS`)
- `PERPLEXITY_API_KEY`
- `HUME_API_KEY`
- `FRONTEND_ORIGIN` (for CORS)
- `USE_CONDUCTOR=true` (feature flag, defaults to true)

### Next Step: Deploy
```bash
# Option 1: Use deploy.sh (if configured for Cloud Run)
./deploy.sh

# Option 2: Manual gcloud build
gcloud builds submit --tag gcr.io/PROJECT_ID/mirrorx-api
gcloud run deploy mirrorx-api \
  --image gcr.io/PROJECT_ID/mirrorx-api \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars="SUPABASE_URL=...,SUPABASE_KEY=...,..."
```

---

## What's Still TODO (MOVE 2-4)

### MOVE 2: Frontend Wiring
- Add Supabase Auth (replace demo-user)
- Wire thread history UI to `/api/user/{id}/history`
- Display evolution signals in ThreadView
- Show identity badges/status

### MOVE 3: Identity Graph UI
- ProfileView: show tensions, loops, beliefs
- IdentityGraph: render nodes/edges from `/api/user/{id}/graph`
- Evolution timeline component

### MOVE 4: Mirror Modes & Persona
- Add `mode` field to reflection requests (open, tangible, systems, wealth)
- Adjust conductor prompts per mode
- Add persona layer to MirrorCore system prompt
- Cold start calibration (first 3 reflections prioritize mapping)

---

**Status**: MOVE 1 complete. The backend is unified. Cloud Run will now run the real MirrorX.
