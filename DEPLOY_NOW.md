# Deploy Unified MirrorX Backend to Cloud Run

## What You're Deploying

The **real** MirrorX backend with:
- Full conductor orchestration (8+ AI providers)
- Identity graph + evolution detection
- New endpoints: `/api/user/{id}/identity`, `/graph`, `/evolution`
- Enhanced `/api/reflect` with evolution signals, tensions, loops

---

## Pre-Deployment Checklist

### ✅ Code Ready
- `Dockerfile` builds from root (not backend/ stub)
- Root `main.py` is entrypoint (with conductor)
- `.dockerignore` excludes local models, tests, frontend

### ✅ Environment Variables Needed
Prepare these values (you have them in `.env`):

```bash
SUPABASE_URL=https://enfjnqfppfhofredyxyg.supabase.co
SUPABASE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
ANTHROPIC_API_KEY=sk-ant-api03-ZUmR78GV6GObxeXB8SSsNiCw...
OPENAI_API_KEY=sk-proj-w0cpz3PuO_WfotZOlYKPaJZvl9pL7aD...
GEMINI_API_KEY=ab0d14c8188b9e77d72b8de36f130b2b8943acb8
PERPLEXITY_API_KEY=pplx-YdSpyFMjbbvQGvkx5PYOX45IMNnOeGox...
HUME_API_KEY=iFSC2tBdJ7pTa4sLOQiXlcqn7vRks934oxJ2Z8uzcGTFdoTt
FRONTEND_ORIGIN=https://your-frontend-domain.com
```

---

## Deploy Options

### Option 1: Automated Deploy Script (Recommended)

```bash
bash deploy.sh mirrorx-workers us-central1 mirrorx-api
```

The script will:
1. Set gcloud project
2. Enable required APIs
3. Build with Cloud Build
4. Prompt for env vars
5. Deploy to Cloud Run

### Option 2: Manual gcloud Commands

```bash
# 1. Build image
gcloud builds submit --tag gcr.io/mirrorx-workers/mirrorx-api .

# 2. Deploy to Cloud Run
gcloud run deploy mirrorx-api \
  --image gcr.io/mirrorx-workers/mirrorx-api \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --port 8000 \
  --memory 2Gi \
  --cpu 2 \
  --timeout 120 \
  --min-instances 1 \
  --max-instances 5 \
  --set-env-vars SUPABASE_URL="..." \
  --set-env-vars SUPABASE_KEY="..." \
  --set-env-vars ANTHROPIC_API_KEY="..." \
  --set-env-vars OPENAI_API_KEY="..." \
  --set-env-vars GEMINI_API_KEY="..." \
  --set-env-vars PERPLEXITY_API_KEY="..." \
  --set-env-vars HUME_API_KEY="..." \
  --set-env-vars FRONTEND_ORIGIN="..." \
  --set-env-vars USE_CONDUCTOR="true"
```

---

## Post-Deployment Testing

### 1. Health Check
```bash
curl https://your-service-url.run.app/health
# Expected: {"status":"ok"}
```

### 2. Test Reflect Endpoint
```bash
curl -X POST https://your-service-url.run.app/api/reflect \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "test-user-123",
    "reflection_text": "I feel stuck between wanting to grow and being afraid of change."
  }'
```

Expected response:
```json
{
  "reflection_id": "...",
  "mirrorback": "...",
  "tone": "...",
  "lint_passed": true,
  "lint_violations": [],
  "evolution_events": ["tension_shift", "loop_detected"],
  "tensions": ["growth vs safety", "..."],
  "loops": ["avoidance pattern"],
  "identity_delta_summary": "New tensions: growth vs safety; New loops: avoidance"
}
```

### 3. Test New Endpoints
```bash
# Identity
curl https://your-service-url.run.app/api/user/test-user-123/identity

# Graph
curl https://your-service-url.run.app/api/user/test-user-123/graph

# Evolution Timeline
curl https://your-service-url.run.app/api/user/test-user-123/evolution
```

### 4. Check Logs
```bash
gcloud run logs read mirrorx-api --region us-central1 --limit 50
```

Look for:
- `✅ Loaded full conductor + identity + evolution system`
- `🧠 Using FULL conductor pipeline`
- `Identity delta applied successfully - graph and evolution updated`

---

## Troubleshooting

### If conductor fails to load:
Check logs for import errors. Ensure all provider API keys are set.

### If builds fail:
```bash
# Check Docker syntax locally
docker build -t test-image .
```

### If reflect endpoint is slow:
- Increase Cloud Run timeout: `--timeout 180`
- Increase memory: `--memory 4Gi`
- Check conductor providers (some may be slow/failing)

### If DB errors occur:
- Verify `SUPABASE_URL` and `SUPABASE_KEY` are correct
- Check Supabase dashboard for schema/migrations

---

## Cost Notes

With min-instances=1:
- ~$30-50/month baseline (always-on)
- Multi-provider conductor adds API costs:
  - Claude (Anthropic): $3-15 per 1M tokens
  - GPT-4 (OpenAI): $5-30 per 1M tokens
  - Gemini (Google): Free tier available
  - Perplexity: $5-20 per 1K searches
  - Hume: $0.005 per request

Set min-instances=0 to reduce costs (but adds cold start latency).

---

## Next Steps After Deploy

### MOVE 2: Frontend Integration
1. Add Supabase Auth to frontend
2. Wire `/api/user/{id}/history`, `/identity`, `/graph` endpoints
3. Display evolution signals in ThreadView
4. Add ProfileView with identity graph visualization

### MOVE 3: Evolution Timeline UI
1. Create EvolutionTimeline component
2. Fetch from `/api/user/{id}/evolution`
3. Display growth/stagnation/loop events with dates

### MOVE 4: Mirror Modes & Persona
1. Add `mode` param to reflection requests
2. Adjust conductor prompts per mode (open, tangible, systems, wealth)
3. Add MirrorX persona layer to system prompts
4. Implement cold start calibration (first 3 reflections)

---

**Ready to deploy?**

Run:
```bash
bash deploy.sh mirrorx-workers us-central1 mirrorx-api
```

Or start with Option 2 manual commands if you prefer granular control.
