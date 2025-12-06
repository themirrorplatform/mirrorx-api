# MirrorX Cloud Run Deployment Guide

## Prerequisites

1. **Google Cloud Project Setup**
   - Project ID: `mirrorx-workers`
   - Billing enabled
   - Cloud Run API enabled
   - Cloud Build API enabled

2. **Local Tools Installed**
   - `gcloud` CLI installed and configured
   - `bash` available (Git Bash, WSL, or native bash)

3. **Environment Variables Ready**
   - All API keys collected (see `.env.example`)
   - Supabase project created with URL and keys
   - Frontend origin URL determined

---

## Step 1: Test Backend Locally (Optional but Recommended)

**Terminal 1 - Start Backend:**
```powershell
cd "C:\Users\ilyad\OneDrive\Desktop\mirrorx-api"
& .\.venv\Scripts\Activate.ps1
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

**Terminal 2 - Test Endpoints:**
```powershell
.\test_local_backend.ps1
```

Or manually visit:
- http://127.0.0.1:8000/health
- http://127.0.0.1:8000/docs

If both load → local environment is good ✅

---

## Step 2: Authenticate with Google Cloud

```bash
gcloud auth login
```

This opens your browser for authentication.

---

## Step 3: Set Active Project

```bash
gcloud config set project mirrorx-workers
```

Verify:
```bash
gcloud config get-value project
```

---

## Step 4: Enable Required APIs

```bash
gcloud services enable run.googleapis.com
gcloud services enable cloudbuild.googleapis.com
gcloud services enable containerregistry.googleapis.com
gcloud services enable secretmanager.googleapis.com
```

---

## Step 5: Run Deployment Script

**From repo root** (not from `backend/` or `mirrorx-frontend/`):

```bash
bash deploy.sh
```

Or with explicit parameters:

```bash
bash deploy.sh mirrorx-workers us-central1 mirrorx-api
```

### The script will prompt you for:

1. **PROJECT_ID** (default: `mirrorx-workers`)
2. **REGION** (default: `us-central1`)
3. **SERVICE_NAME** (default: `mirrorx-api`)
4. **OPENAI_API_KEY** - Required for semantic parsing, identity merge, safety filter
5. **ANTHROPIC_API_KEY** - Required for Claude mirrorbacks
6. **SUPABASE_URL** - Your Supabase project URL
7. **SUPABASE_KEY** - Supabase anon or service role key
8. **FRONTEND_ORIGIN** - Frontend URL for CORS (e.g., `https://mirrorx.app`)
9. **HUME_API_KEY** (optional) - Rich emotional sensing
10. **PERPLEXITY_API_KEY** (optional) - Web grounding
11. **GOOGLE_API_KEY** (optional) - Gemini logic mapping
12. **MAINTENANCE_MODE** (optional) - Set to `true` to enable maintenance mode

---

## Step 6: Deployment Process

The script will:

1. ✅ Set gcloud project
2. ✅ Enable required APIs
3. ✅ Build Docker image via Cloud Build (uses root `Dockerfile`)
4. ✅ Deploy to Cloud Run with:
   - 120-second timeout (for conductor pipeline)
   - 2 workers (for async handling)
   - 2GB memory
   - All environment variables as secrets
5. ✅ Configure CORS for frontend origin
6. ✅ Set up health check endpoint
7. ✅ Display service URL

**Expected build time:** 3-5 minutes

---

## Step 7: Verify Deployment

### Get Service URL

```bash
gcloud run services describe mirrorx-api \
  --region us-central1 \
  --format='value(status.url)'
```

### Test Health Endpoint

```bash
curl https://mirrorx-api-<hash>-uc.a.run.app/health
```

Expected response:
```json
{
  "status": "healthy",
  "timestamp": "2025-12-05T..."
}
```

### Test API Docs

Open in browser:
```
https://mirrorx-api-<hash>-uc.a.run.app/docs
```

### View Logs

```bash
gcloud run services logs read mirrorx-api --region us-central1 --limit 50
```

Or in Cloud Console:
https://console.cloud.google.com/run?project=mirrorx-workers

---

## Step 8: Update Frontend Configuration

Update your frontend `.env` or deployment config:

```env
VITE_MIRRORX_API_BASE=https://mirrorx-api-<your-hash>-uc.a.run.app
```

Redeploy frontend to Vercel/Netlify/Firebase.

---

## Troubleshooting

### Issue: Cloud Build fails

**Check:**
- Dockerfile syntax
- All required files in repo root
- `.dockerignore` not excluding critical files

**Fix:**
```bash
# Test build locally
docker build -t mirrorx-test .
docker run -p 8080:8080 mirrorx-test
```

### Issue: Service crashes on startup

**Check logs:**
```bash
gcloud run services logs read mirrorx-api --region us-central1 --limit 100
```

**Common causes:**
- Missing required environment variables
- Invalid API keys
- Python import errors
- Supabase connection failure

### Issue: 502 Bad Gateway

**Causes:**
- Service timeout (check 120s is set)
- Memory limit exceeded (increase to 2GB)
- Startup time too long

**Fix:**
```bash
gcloud run services update mirrorx-api \
  --region us-central1 \
  --timeout 120 \
  --memory 2Gi
```

### Issue: CORS errors from frontend

**Check FRONTEND_ORIGIN:**
```bash
gcloud run services describe mirrorx-api \
  --region us-central1 \
  --format='value(spec.template.spec.containers[0].env[?name=="FRONTEND_ORIGIN"].value)'
```

**Update if needed:**
```bash
gcloud run services update mirrorx-api \
  --region us-central1 \
  --set-env-vars FRONTEND_ORIGIN=https://your-frontend.com
```

---

## Environment Variables Reference

### Required (will fail without these)

| Variable | Purpose | Example |
|----------|---------|---------|
| `ANTHROPIC_API_KEY` | Claude mirrorbacks | `sk-ant-...` |
| `OPENAI_API_KEY` | Semantic parsing, identity | `sk-...` |
| `SUPABASE_URL` | Database connection | `https://xxx.supabase.co` |
| `SUPABASE_KEY` | Database auth | `eyJh...` |
| `FRONTEND_ORIGIN` | CORS configuration | `https://mirrorx.app` |

### Optional (graceful fallback)

| Variable | Purpose | Fallback |
|----------|---------|----------|
| `HUME_API_KEY` | Rich emotion sensing | Uses tone analysis |
| `GOOGLE_API_KEY` | Gemini logic mapping | Skips logic step |
| `PERPLEXITY_API_KEY` | Web grounding | Skips grounding |
| `USE_CONDUCTOR` | Enable conductor | `true` (default) |
| `MAINTENANCE_MODE` | Maintenance mode | `false` (default) |

---

## Cost Estimation

**Cloud Run Pricing (us-central1):**
- First 2 million requests/month: FREE
- Additional requests: $0.40/million
- Memory: ~$0.0000025/GB-second
- CPU: ~$0.00002400/vCPU-second

**Estimated monthly cost (1000 users, 50 reflections/user/month):**
- 50,000 requests/month
- ~3-4 seconds per request
- **Total: ~$5-10/month**

**External API costs:**
- OpenAI GPT-4: ~$0.03/request (semantic + identity + filter)
- Anthropic Claude: ~$0.015/request (mirrorback)
- Hume: ~$0.005/request (emotion)
- **Total per reflection: ~$0.05**

**Estimated total (1000 users):**
- Infrastructure: $10/month
- AI APIs: $2,500/month (50,000 reflections × $0.05)
- **Total: ~$2,500/month**

---

## Scaling Configuration

### Manual Scaling

```bash
gcloud run services update mirrorx-api \
  --region us-central1 \
  --min-instances 1 \
  --max-instances 100
```

### Autoscaling Tuning

```bash
gcloud run services update mirrorx-api \
  --region us-central1 \
  --concurrency 80 \
  --cpu-throttling \
  --memory 2Gi
```

---

## Rollback

If deployment fails:

```bash
# List revisions
gcloud run revisions list --service mirrorx-api --region us-central1

# Rollback to previous revision
gcloud run services update-traffic mirrorx-api \
  --region us-central1 \
  --to-revisions <previous-revision>=100
```

---

## Next Steps After Successful Deployment

1. ✅ Test all API endpoints via `/docs`
2. ✅ Update frontend with Cloud Run URL
3. ✅ Set up custom domain (optional)
4. ✅ Configure Cloud Monitoring alerts
5. ✅ Set up scheduled backups for Supabase
6. ✅ Document API rate limits
7. ✅ Create user onboarding guide

---

## Support

**Logs:** `gcloud run services logs read mirrorx-api --region us-central1 --tail`

**Console:** https://console.cloud.google.com/run/detail/us-central1/mirrorx-api/metrics?project=mirrorx-workers

**Documentation:**
- Cloud Run: https://cloud.google.com/run/docs
- FastAPI: https://fastapi.tiangolo.com
- Conductor: See `CONDUCTOR.md` in repo
