Param(
    [string]$ProjectId = "mirrorx-workers",
    [string]$Region    = "us-central1",
    [string]$Service   = "mirrorx-api"
)

# ----- config -----
$Image = "gcr.io/$ProjectId/$Service"

Write-Host "Using project: $ProjectId"
Write-Host "Region:        $Region"
Write-Host "Service:       $Service"
Write-Host "Image:         $Image"
Write-Host ""

# 1) Ensure gcloud is pointing at the right project
gcloud config set project $ProjectId | Out-Null

# 2) Enable APIs (safe to run multiple times)
Write-Host "Enabling Cloud Run, Cloud Build, Container Registry APIs (if not already)..."
gcloud services enable `
  run.googleapis.com `
  cloudbuild.googleapis.com `
  containerregistry.googleapis.com

# 3) Remote build with Cloud Build (no Docker Desktop needed)
Write-Host "`nBuilding image with Cloud Build..."
gcloud builds submit --tag $Image .

if ($LASTEXITCODE -ne 0) {
    Write-Error "Cloud Build failed. Aborting."
    exit 1
}

# 4) Ask for OPENAI_API_KEY for this deploy (not stored anywhere)
$secureOpenAI = Read-Host "Enter your OPENAI_API_KEY (input hidden)" -AsSecureString
$ptr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureOpenAI)
$OPENAI = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($ptr)

Write-Host "`nDeploying to Cloud Run..."
gcloud run deploy $Service `
  --image $Image `
  --platform managed `
  --region $Region `
  --allow-unauthenticated `
  --port 8000 `
  --memory 2Gi `
  --cpu 2 `
  --min-instances 0 `
  --max-instances 1 `
  --set-env-vars "ENV=production,DEFAULT_RATE_LIMIT_PER_MINUTE=60,CACHE_TTL_SECONDS=300,OPENAI_API_KEY=$OPENAI"

if ($LASTEXITCODE -ne 0) {
    Write-Error "Cloud Run deploy failed."
    exit 1
}

Write-Host "`nFetching service URL..."
$Url = gcloud run services describe $Service --region $Region --format="value(status.url)"

Write-Host "`nMirrorX backend is live at:"
Write-Host $Url
Write-Host "`nTest it with:"
Write-Host "  curl $Url/health"
Write-Host "  open $Url/docs  (in your browser)"
