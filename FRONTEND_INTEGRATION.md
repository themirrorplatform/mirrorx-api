"""
FRONTEND INTEGRATION GUIDE
==========================

Complete instructions for connecting the MirrorX React frontend to the backend API.

This file includes:
1. How to update main.py to use the new API routes
2. How to configure CORS and health checks
3. How to integrate with your orchestrator
4. Step-by-step wiring instructions
5. Testing checklist
"""

# ============================================================================
# STEP 1: UPDATE main.py
# ============================================================================

# The new api_routes.py module provides factory function create_app()
# Here's how to integrate it into your existing main.py:

"""
# At the top of main.py, add:

import os
from api_routes import create_app as create_api_routes
from orchestrator import MirrorXOrchestrator  # Your existing orchestrator
from database import get_db_client  # Your existing DB client

# Initialize your dependencies
orchestrator_instance = MirrorXOrchestrator()
db_instance = get_db_client()

# Create FastAPI app with routes
app = create_api_routes(orchestrator_instance, db_instance)

# Add any additional middleware or startup hooks:

@app.on_event("startup")
async def startup():
    # Initialize local models if available
    try:
        from local.config import get_router
        router = get_router()
        print("✓ Local models router initialized")
    except ImportError:
        print("⚠ Local models not available, using cloud providers only")

@app.on_event("shutdown")
async def shutdown():
    # Cleanup
    pass
"""

# ============================================================================
# STEP 2: ENVIRONMENT VARIABLES
# ============================================================================

# Add to your .env file:

"""
# Frontend origin for CORS
FRONTEND_ORIGIN=http://localhost:5173,http://localhost:3000

# Database (if using local fallback for dev)
SUPABASE_URL=your-url
SUPABASE_KEY=your-key

# Optional: Force offline mode
# LOCAL_MODELS_OFFLINE_ONLY=false

# Optional: Local models config path
# LOCAL_MODELS_CONFIG=config/local_models.yaml
"""

# ============================================================================
# STEP 3: FRONTEND SETUP
# ============================================================================

"""
1. Copy these files to your React project:
   - src/types/mirrorx.ts          (TypeScript types)
   - src/hooks/useMirrorAPI.ts     (API hooks)
   - src/components/MirrorXComponents.tsx  (React components)
   - src/components/MirrorXComponents.module.css (Styles)

2. Update src/main.tsx or src/App.tsx:

   import React from 'react'
   import { MirrorXApp } from './components/MirrorXComponents'
   import './App.css'

   function App() {
     const userId = localStorage.getItem('userId') || 'user-' + Math.random().toString(36).slice(2, 9);
     
     return (
       <MirrorXApp userId={userId} />
     )
   }

   export default App

3. Update vite config (vite.config.ts):

   import { defineConfig } from 'vite'
   import react from '@vitejs/plugin-react'

   export default defineConfig({
     plugins: [react()],
     define: {
       'import.meta.env.VITE_MIRRORX_API_BASE': JSON.stringify(
         process.env.VITE_MIRRORX_API_BASE || 'http://localhost:8000'
       ),
     },
   })

4. Create .env.local in frontend root:

   VITE_MIRRORX_API_BASE=http://localhost:8000
"""

# ============================================================================
# STEP 4: ORCHESTRATOR INTEGRATION
# ============================================================================

"""
Update your orchestrator.py to use local models when available:

async def process_reflection_orchestrated(
    user_id: str,
    input_text: str,
    offline_only: bool = False,
) -> dict:
    # Try to use local models if available
    router = None
    try:
        from local.config import get_router
        router = get_router()
    except:
        pass

    # Safety check first
    safety_result = await safety_check(input_text, user_id)
    if safety_result.get("bypass_reflection"):
        return {
            "reflection_id": f"ref-{uuid4()}",
            "mirrorback": safety_result["response"],
            "lint_passed": False,
            "lint_violations": ["crisis-response"],
        }

    # If local models available, route through them
    if router and offline_only:
        try:
            mirrorback = await router.chat_for_role(
                role="mirrorback_voice",
                messages=[
                    {"role": "user", "content": input_text},
                ],
                offline_only=True,
            )
        except Exception as e:
            print(f"Local model failed, falling back to cloud: {e}")
            mirrorback = await call_claude(input_text)
    else:
        # Use existing cloud orchestration
        mirrorback = await call_claude(input_text)

    # Lint the response
    lint_result = mirrorcore_lint(mirrorback)

    return {
        "reflection_id": f"ref-{uuid4()}",
        "conversation_id": user_id,
        "mirrorback": mirrorback,
        "lint_passed": lint_result["passed"],
        "lint_violations": lint_result["violations"],
    }
"""

# ============================================================================
# STEP 5: TESTING CHECKLIST
# ============================================================================

"""
1. Start the backend:
   $ cd mirrorx-api
   $ source .venv/bin/activate
   $ python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000

2. Start the frontend:
   $ cd mirrorx-frontend
   $ npm run dev

3. Test API health:
   $ curl http://localhost:8000/api/health

4. Test reflection endpoint:
   $ curl -X POST http://localhost:8000/mirrorback \
     -H "Content-Type: application/json" \
     -H "X-User-Id: user-123" \
     -d '{
       "user_id": "user-123",
       "text": "I feel stuck",
       "offline_only": false
     }'

5. Test profile endpoint:
   $ curl http://localhost:8000/api/profile/me \
     -H "X-User-Id: user-123"

6. Test threads endpoint:
   $ curl http://localhost:8000/api/threads \
     -H "X-User-Id: user-123"

7. In browser, test the React app:
   - Open http://localhost:5173
   - Type a reflection and submit
   - Check Network tab for API calls
   - Verify CORS headers are correct
   - Check console for errors

8. Test offline mode:
   - Add X-Offline: 1 header in requests
   - Verify local models are used (check logs)

9. Test error handling:
   - Send invalid data
   - Disconnect API
   - Verify frontend shows errors gracefully
"""

# ============================================================================
# STEP 6: DEPLOYMENT CONSIDERATIONS
# ============================================================================

"""
For production:

1. Update CORS origins in main.py:
   cors_origins = os.getenv("FRONTEND_ORIGIN", "https://mirrorx.example.com").split(",")

2. Enable HTTPS:
   - Use reverse proxy (nginx) with SSL
   - Set secure CORS headers
   - Use secure cookies (if adding auth)

3. Database:
   - Ensure Supabase is properly configured
   - Set up backups
   - Monitor query performance

4. Local models (optional):
   - Download models to /models directory
   - Start Ollama service if using it
   - Configure GPU settings for production load

5. Monitoring:
   - Log all API calls
   - Monitor health endpoint
   - Set up alerts for failures
   - Track provider stats

6. Scale:
   - Use load balancer for multiple API instances
   - Consider async workers (gunicorn with uvicorn workers)
   - Monitor queue depth if using task queues
"""

# ============================================================================
# STEP 7: COMMON ISSUES & SOLUTIONS
# ============================================================================

"""
Issue: CORS error "Access to XMLHttpRequest blocked"
Solution:
  - Verify CORS_ORIGINS in main.py includes frontend URL
  - Check X-User-Id header is being sent
  - Frontend and backend must be on same protocol (http/https)

Issue: "Failed to decode user from token"
Solution:
  - X-User-Id header is required for all endpoints
  - Pass it in the useMirrorAPI hooks

Issue: "All providers failed for role=mirrorback_voice"
Solution:
  - Check API keys are set (.env file)
  - Verify internet connection
  - Check logs for specific provider errors
  - Use offline_only=true to test local fallback

Issue: Local models not loading
Solution:
  - Run: python -c "from local.config import get_router; print(get_router())"
  - Check config/local_models.yaml exists
  - Verify GGUF model file exists if configured
  - Check Ollama is running if using it

Issue: 404 on /mirrorback endpoint
Solution:
  - Verify api_routes.py is imported in main.py
  - Check app = create_api_routes(...) is called
  - Restart backend server
  - Check no other route handler intercepts /mirrorback

Issue: Frontend hooks return null/error
Solution:
  - Check browser console for error messages
  - Verify API_BASE env var is correct (VITE_MIRRORX_API_BASE)
  - Check Network tab in browser DevTools
  - Look for 4xx/5xx status codes
  - Verify user_id is being passed correctly
"""

# ============================================================================
# STEP 8: AUTHENTICATION (OPTIONAL UPGRADE)
# ============================================================================

"""
Current implementation is minimal (X-User-Id header).
For production, add JWT auth:

1. Add to main.py:

   from fastapi.security import HTTPBearer, HTTPAuthCredential
   import jwt

   security = HTTPBearer()

   async def get_current_user(credential: HTTPAuthCredential = Depends(security)) -> str:
       token = credential.credentials
       try:
           payload = jwt.decode(token, SECRET_KEY, algorithms=["HS256"])
           user_id: str = payload.get("sub")
           if user_id is None:
               raise HTTPException(status_code=401, detail="Invalid token")
           return user_id
       except jwt.InvalidTokenError:
           raise HTTPException(status_code=401, detail="Invalid token")

2. Update endpoint:

   @app.post("/mirrorback", response_model=MirrorbackResponse)
   async def mirrorback(
       body: MirrorbackRequest,
       user_id: str = Depends(get_current_user),
   ):
       if body.user_id != user_id:
           raise HTTPException(status_code=403, detail="User mismatch")
       # ... rest of logic

3. Frontend would send:

   fetch('/mirrorback', {
       headers: {
           'Authorization': `Bearer ${token}`,
           'Content-Type': 'application/json',
       },
       ...
   })
"""

# ============================================================================
# API RESPONSE EXAMPLES
# ============================================================================

"""
POST /mirrorback

Request:
{
  "user_id": "user-123",
  "text": "I notice I keep avoiding this conversation",
  "conversation_id": "thread-abc",
  "offline_only": false
}

Response (200 OK):
{
  "reflection_id": "ref-7a8b9c",
  "conversation_id": "thread-abc",
  "mirrorback": "You're noticing a pattern of avoidance. What happens in your body when you approach this topic?",
  "created_at": "2025-12-04T15:30:00Z",
  "tensions": [
    {
      "label": "wanting to connect / fear of harm",
      "strength": 0.7,
      "type": "polarity"
    }
  ],
  "loops": [
    {
      "loop": "avoidance when vulnerable",
      "last_seen": "2025-12-04T14:00:00Z"
    }
  ],
  "evolution_signals": [],
  "emotional_state": {
    "average_valence": -0.2,
    "average_arousal": 0.6,
    "volatility": 0.5,
    "recent_primary_emotions": ["anxiety", "resistance"],
    "intensity": 0.7
  },
  "lint_passed": true,
  "lint_violations": []
}

---

GET /api/profile/me

Response (200 OK):
{
  "user_id": "user-123",
  "preferred_tone": "warm",
  "openness_level": 0.7,
  "tensions_summary": [...],
  "themes": [...],
  "emotional_signature": {...},
  "regression_markers": [...],
  "thread_history": [
    {
      "thread_id": "thread-abc",
      "title": "About avoidance",
      "last_active": "2025-12-04T15:30:00Z",
      "reflection_count": 5
    }
  ]
}

---

GET /api/threads

Response (200 OK):
{
  "threads": [
    {
      "id": "thread-abc",
      "title": "About avoidance",
      "last_active": "2025-12-04T15:30:00Z",
      "reflection_count": 5,
      "created_at": "2025-12-01T10:00:00Z"
    }
  ]
}

---

GET /api/threads/thread-abc/reflections

Response (200 OK):
{
  "thread": {
    "id": "thread-abc",
    "title": "About avoidance",
    "last_active": "2025-12-04T15:30:00Z",
    "reflection_count": 5
  },
  "reflections": [
    {
      "id": "ref-1",
      "created_at": "2025-12-01T10:00:00Z",
      "input_text": "I've been avoiding talking about this",
      "mirrorback_text": "There's something here you're not ready to name yet.",
      "conversation_id": "thread-abc"
    }
  ]
}

---

GET /api/health

Response (200 OK):
{
  "status": "ok",
  "orchestrator": "conductor",
  "local_models_available": true,
  "providers": {
    "gguf": true,
    "ollama": true,
    "openai": true,
    "anthropic": true
  },
  "timestamp": "2025-12-04T15:30:00Z"
}
"""
