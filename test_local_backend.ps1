# MirrorX Backend Local Testing Script
# Tests the backend is running correctly on localhost:8000

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "MirrorX Backend Local Test" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Test 1: Health endpoint
Write-Host "Test 1: Health Check..." -ForegroundColor Yellow
try {
    $health = Invoke-WebRequest -Uri "http://127.0.0.1:8000/health" -Method GET -ErrorAction Stop
    Write-Host "✅ Health endpoint responding" -ForegroundColor Green
    Write-Host "   Status: $($health.StatusCode)" -ForegroundColor Gray
    Write-Host "   Content: $($health.Content)" -ForegroundColor Gray
} catch {
    Write-Host "❌ Health endpoint failed" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "⚠️  Backend is not running. Start it with:" -ForegroundColor Yellow
    Write-Host "   cd 'C:\Users\ilyad\OneDrive\Desktop\mirrorx-api'" -ForegroundColor White
    Write-Host "   & .\.venv\Scripts\Activate.ps1" -ForegroundColor White
    Write-Host "   python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000" -ForegroundColor White
    exit 1
}

Write-Host ""

# Test 2: OpenAPI docs
Write-Host "Test 2: API Documentation..." -ForegroundColor Yellow
try {
    $docs = Invoke-WebRequest -Uri "http://127.0.0.1:8000/docs" -Method GET -ErrorAction Stop
    Write-Host "✅ API docs available" -ForegroundColor Green
    Write-Host "   Status: $($docs.StatusCode)" -ForegroundColor Gray
    Write-Host "   URL: http://127.0.0.1:8000/docs" -ForegroundColor Gray
} catch {
    Write-Host "❌ API docs failed" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""

# Test 3: Try to hit the reflect endpoint (expect 422 without body)
Write-Host "Test 3: Reflect Endpoint..." -ForegroundColor Yellow
try {
    $reflect = Invoke-WebRequest -Uri "http://127.0.0.1:8000/api/reflect" -Method POST -ErrorAction Stop
    Write-Host "⚠️  Unexpected success (should require body)" -ForegroundColor Yellow
} catch {
    # 422 is expected (validation error without body)
    if ($_.Exception.Response.StatusCode -eq 422) {
        Write-Host "✅ Reflect endpoint responding (422 validation error expected)" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Unexpected error: $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Local Backend Test Complete" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "  1. Open browser to http://127.0.0.1:8000/docs" -ForegroundColor White
Write-Host "  2. Test /api/reflect endpoint with sample data" -ForegroundColor White
Write-Host "  3. Check .env file has required API keys" -ForegroundColor White
Write-Host ""
