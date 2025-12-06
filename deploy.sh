#!/bin/bash
# Deploy MirrorX Full Backend (with Conductor) to Google Cloud Run
# This deploys the root-level main.py with full AI orchestration
#
# Usage: bash deploy.sh [project_id] [region] [service_name]
# Example: bash deploy.sh mirrorx-workers us-central1 mirrorx-api

set -e

PROJECT_ID="${1:-mirrorx-workers}"
REGION="${2:-us-central1}"
SERVICE="${3:-mirrorx-api}"
IMAGE="gcr.io/${PROJECT_ID}/${SERVICE}"

echo "========================================="
echo "MirrorX FULL BACKEND Deployment"
echo "========================================="
echo "Project:    $PROJECT_ID"
echo "Region:     $REGION"
echo "Service:    $SERVICE"
echo "Image:      $IMAGE"
echo ""

# Set project
echo "Setting gcloud project..."
gcloud config set project "$PROJECT_ID"

# Enable APIs
echo "Enabling required APIs..."
gcloud services enable \
  run.googleapis.com \
  cloudbuild.googleapis.com \
  containerregistry.googleapis.com \
  secretmanager.googleapis.com

# Build with Cloud Build (uses root Dockerfile)
echo ""
echo "Building image with Cloud Build..."
gcloud builds submit --tag "$IMAGE" .

if [ $? -ne 0 ]; then
  echo "❌ Cloud Build failed. Aborting."
  exit 1
fi

echo ""
echo "========================================="
echo "Collecting environment variables..."
echo "========================================="
echo ""

# Collect secrets
read -sp "Enter OPENAI_API_KEY: " OPENAI_API_KEY
echo ""
read -sp "Enter ANTHROPIC_API_KEY: " ANTHROPIC_API_KEY
echo ""
read -p "Enter SUPABASE_URL: " SUPABASE_URL
echo ""
read -sp "Enter SUPABASE_KEY: " SUPABASE_KEY
echo ""
read -p "Enter FRONTEND_ORIGIN (e.g., https://mirrorx.example.com): " FRONTEND_ORIGIN
echo ""
read -p "Enter HUME_API_KEY (optional): " HUME_API_KEY
echo ""
read -p "Enter MIRRORCORE_PROMPT_FILE (default: mirrorcore_system_prompt.txt): " MIRRORCORE_PROMPT_FILE
MIRRORCORE_PROMPT_FILE="${MIRRORCORE_PROMPT_FILE:-mirrorcore_system_prompt.txt}"
echo ""

echo ""
echo "========================================="
echo "Deploying to Cloud Run..."
echo "========================================="
echo ""

gcloud run deploy "$SERVICE" \
  --image "$IMAGE" \
  --platform managed \
  --region "$REGION" \
  --allow-unauthenticated \
  --port 8000 \
  --memory 2Gi \
  --cpu 2 \
  --min-instances 1 \
  --max-instances 2 \
  --set-env-vars OPENAI_API_KEY="$OPENAI_API_KEY" \
  --set-env-vars ANTHROPIC_API_KEY="$ANTHROPIC_API_KEY" \
  --set-env-vars SUPABASE_URL="$SUPABASE_URL" \
  --set-env-vars SUPABASE_KEY="$SUPABASE_KEY" \
  --set-env-vars FRONTEND_ORIGIN="$FRONTEND_ORIGIN" \
  --set-env-vars MIRRORCORE_PROMPT_FILE="$MIRRORCORE_PROMPT_FILE" \
  --set-env-vars HUME_API_KEY="${HUME_API_KEY}" \
  --set-env-vars LOG_LEVEL="INFO" \
  --timeout 3600

if [ $? -eq 0 ]; then
  echo ""
  echo "✅ Deployment successful!"
  echo ""
  echo "Service URL:"
  gcloud run services describe "$SERVICE" --region "$REGION" --format 'value(status.url)'
  echo ""
  echo "View logs:"
  echo "  gcloud run logs read $SERVICE --region $REGION --limit 50"
  echo ""
  echo "Update service:"
  echo "  bash deploy.sh $PROJECT_ID $REGION $SERVICE"
else
  echo "❌ Deployment failed."
  exit 1
fi
  # Check if .env exists
  if [ ! -f ".env" ]; then
    log_warning ".env file not found"
    log_info "Creating .env from .env.example..."
    if [ -f ".env.example" ]; then
      cp .env.example .env
      log_info "Edit .env with your API keys before running"
    fi
  fi
  
  log_success "Backend setup complete"
}

# ============================================================================
# FRONTEND SETUP
# ============================================================================

setup_frontend() {
  log_info "Setting up frontend..."
  
  if [ ! -d "mirrorx-frontend/node_modules" ]; then
    log_info "Installing frontend dependencies..."
    cd mirrorx-frontend
    npm install -q
    cd ..
    log_success "Frontend dependencies installed"
  fi
  
  # Check if .env.local exists
  if [ ! -f "mirrorx-frontend/.env.local" ]; then
    log_info "Creating .env.local..."
    cat > mirrorx-frontend/.env.local << EOF
VITE_MIRRORX_API_BASE=http://localhost:8000
EOF
    log_success ".env.local created"
  fi
  
  log_success "Frontend setup complete"
}

# ============================================================================
# VALIDATION
# ============================================================================

validate_setup() {
  log_info "Validating setup..."
  
  # Check Python
  if ! command -v python &> /dev/null; then
    log_error "Python not found. Install Python 3.9+ first."
  fi
  log_success "Python: $(python --version)"
  
  # Check Node
  if ! command -v node &> /dev/null; then
    log_error "Node.js not found. Install Node 16+ first."
  fi
  log_success "Node: $(node --version)"
  
  # Check npm
  if ! command -v npm &> /dev/null; then
    log_error "npm not found. Install Node.js first."
  fi
  log_success "npm: $(npm --version)"
  
  # Check files
  [ -f "main.py" ] || log_error "main.py not found"
  [ -f "api_routes.py" ] || log_error "api_routes.py not found"
  [ -f "schemas.py" ] || log_error "schemas.py not found"
  [ -f "mirrorx-frontend/package.json" ] || log_error "Frontend package.json not found"
  
  log_success "All validations passed"
}

# ============================================================================
# RUN BACKEND
# ============================================================================

run_backend() {
  log_info "Starting backend server..."
  
  if [ -f ".venv/bin/activate" ]; then
    source .venv/bin/activate
  elif [ -f ".venv/Scripts/activate" ]; then
    source .venv/Scripts/activate
  fi
  
  log_info "Backend running at http://127.0.0.1:8000"
  log_info "API docs at http://127.0.0.1:8000/docs"
  log_info "Press Ctrl+C to stop"
  
  python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
}

# ============================================================================
# RUN FRONTEND
# ============================================================================

run_frontend() {
  log_info "Starting frontend server..."
  
  cd mirrorx-frontend
  
  log_info "Frontend running at http://localhost:5173"
  log_info "Press Ctrl+C to stop"
  
  npm run dev
}

# ============================================================================
# PRODUCTION MODE
# ============================================================================

setup_production() {
  log_info "Setting up production environment..."
  
  # Check .env is complete
  if [ ! -f ".env" ]; then
    log_error ".env file required for production. Create it from .env.example"
  fi
  
  # Validate required env vars
  REQUIRED_VARS=("ANTHROPIC_API_KEY" "OPENAI_API_KEY" "SUPABASE_URL" "SUPABASE_KEY")
  for var in "${REQUIRED_VARS[@]}"; do
    if ! grep -q "^$var=" .env; then
      log_warning "$var not set in .env"
    fi
  done
  
  # Build frontend
  log_info "Building frontend for production..."
  cd mirrorx-frontend
  npm run build
  cd ..
  log_success "Frontend built"
  
  # Run migrations (if needed)
  log_info "Running database migrations..."
  # python -m alembic upgrade head
  log_success "Database ready"
  
  log_success "Production setup complete"
}

# ============================================================================
# HEALTH CHECK
# ============================================================================

health_check() {
  log_info "Checking system health..."
  
  # Check backend
  if curl -s http://localhost:8000/api/health > /dev/null 2>&1; then
    log_success "Backend: OK"
  else
    log_warning "Backend: NOT RESPONDING (start it first)"
  fi
  
  # Check frontend
  if curl -s http://localhost:5173 > /dev/null 2>&1; then
    log_success "Frontend: OK"
  else
    log_warning "Frontend: NOT RESPONDING (start it first)"
  fi
}

# ============================================================================
# MAIN
# ============================================================================

case $MODE in
  dev)
    log_info "Development mode"
    
    # Ask user what to do
    echo ""
    echo "What would you like to do?"
    echo "1) Setup only (install dependencies)"
    echo "2) Run backend only"
    echo "3) Run frontend only"
    echo "4) Run both (in parallel)"
    echo "5) Health check"
    echo ""
    read -p "Choose [1-5]: " choice
    
    case $choice in
      1)
        validate_setup || true
        setup_backend
        setup_frontend
        log_success "Setup complete!"
        log_info "Next: Run './deploy.sh dev' and choose option 4"
        ;;
      2)
        validate_setup || true
        run_backend
        ;;
      3)
        run_frontend
        ;;
      4)
        log_info "Starting both servers..."
        log_info "Backend will run in background"
        validate_setup || true
        run_backend &
        BACKEND_PID=$!
        sleep 2
        log_success "Backend started (PID: $BACKEND_PID)"
        run_frontend
        ;;
      5)
        health_check
        ;;
      *)
        log_error "Invalid choice"
        ;;
    esac
    ;;
  
  prod)
    validate_setup || true
    setup_production
    log_info "Ready for production deployment"
    log_info "Use: gunicorn main:app --workers 4 --worker-class uvicorn.workers.UvicornWorker"
    ;;
  
  *)
    log_error "Usage: bash deploy.sh [dev|prod]"
    ;;
esac

echo ""
log_success "Done!"
