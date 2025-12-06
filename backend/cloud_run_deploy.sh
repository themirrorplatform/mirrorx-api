#!/usr/bin/env bash
set -euo pipefail

# Cloud Run deployment script for MirrorX backend
# Usage:
#   chmod +x backend/cloud_run_deploy.sh
#   export OPENAI_API_KEY=sk-...
#   ./backend/cloud_run_deploy.sh

PROJECT_ID="mirrorx-workers"
REGION="us-central1"
SERVICE_NAME="mirrorx-api"
IMAGE="gcr.io/${PROJECT_ID}/${SERVICE_NAME}"

# 1) Set GCP project
gcloud config set project "${PROJECT_ID}"

# 2) Remote build with Cloud Build (no Docker Desktop needed)
echo "=== Building image with Cloud Build ==="
gcloud builds submit \
  --tag "${IMAGE}" \
  .

# 3) Deploy to Cloud Run
echo "=== Deploying to Cloud Run ==="
gcloud run deploy "${SERVICE_NAME}" \
  --image "${IMAGE}" \
  --platform managed \
  --region "${REGION}" \
  --allow-unauthenticated \
  --port 8000 \
  --memory 2Gi \
  --cpu 2 \
  --min-instances 0 \
  --max-instances 1 \
  --set-env-vars "ENV=production,DEFAULT_RATE_LIMIT_PER_MINUTE=60,CACHE_TTL_SECONDS=300" \
  --set-env-vars "OPENAI_API_KEY=${OPENAI_API_KEY}"

# 4) Get the service URL
echo "=== Deployment complete! ==="
gcloud run services describe "${SERVICE_NAME}" \
  --region "${REGION}" \
  --format="value(status.url)"
