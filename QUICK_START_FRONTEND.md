/**
 * QUICK START: FRONTEND + BACKEND CONNECTION
 * 
 * Copy-paste these snippets to connect everything together
 */

// ============================================================================
// FILE 1: backend/main.py (Updated)
// ============================================================================

/*

Replace your main.py with this structure:

*/

import os
from fastapi import FastAPI
from api_routes import create_app
from orchestrator import MirrorXOrchestrator
from database import get_db_client

# Initialize dependencies
orchestrator = MirrorXOrchestrator()
db = get_db_client()

# Create app with all routes
app = create_app(orchestrator, db)

@app.on_event("startup")
async def startup_event():
    """Initialize local models if available"""
    try:
        from local.config import get_router
        router = get_router()
        print("✓ Local models available")
    except ImportError:
        print("⚠ Local models not available, cloud providers only")

# ============================================================================
// FILE 2: frontend/.env.local
// ============================================================================

/*

VITE_MIRRORX_API_BASE=http://localhost:8000

*/

// ============================================================================
// FILE 3: frontend/src/main.tsx (Updated)
// ============================================================================

/*

import React from 'react'
import ReactDOM from 'react-dom/client'
import { MirrorXApp } from './components/MirrorXComponents'
import './index.css'

// Get or create user ID
const userId = localStorage.getItem('userId') || 
  'user-' + Math.random().toString(36).slice(2, 9)
localStorage.setItem('userId', userId)

ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode>
    <MirrorXApp userId={userId} />
  </React.StrictMode>,
)

*/

// ============================================================================
// FILE 4: Verify Everything Works
// ============================================================================

/*

BACKEND STARTUP:

1. Activate venv:
   $ source .venv/bin/activate   # macOS/Linux
   $ .\.venv\Scripts\Activate.ps1 # Windows

2. Start server:
   $ python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000

3. Check health:
   $ curl http://localhost:8000/api/health

FRONTEND STARTUP:

1. Install deps:
   $ cd mirrorx-frontend
   $ npm install

2. Start dev server:
   $ npm run dev

3. Open browser:
   http://localhost:5173

TEST REFLECTION:

1. Type a reflection in the UI
2. Hit "Reflect"
3. Should see mirrorback appear
4. Check browser DevTools → Network tab
5. Verify POST /mirrorback succeeds

TEST OFFLINE MODE:

1. Check "Offline only" checkbox
2. Send reflection
3. Should still work (uses local models)
4. Check logs for local provider being used

*/

// ============================================================================
// FILE 5: API Usage Examples (Copy-Paste)
// ============================================================================

/*

CURL: Send a reflection

curl -X POST http://localhost:8000/mirrorback \
  -H "Content-Type: application/json" \
  -H "X-User-Id: user-123" \
  -d '{
    "user_id": "user-123",
    "text": "I keep avoiding hard conversations",
    "offline_only": false
  }'

---

CURL: Get profile

curl http://localhost:8000/api/profile/me \
  -H "X-User-Id: user-123"

---

CURL: List threads

curl http://localhost:8000/api/threads \
  -H "X-User-Id: user-123"

---

CURL: Get thread reflections

curl "http://localhost:8000/api/threads/thread-abc/reflections" \
  -H "X-User-Id: user-123"

---

CURL: Check health

curl http://localhost:8000/api/health

*/

// ============================================================================
// FILE 6: React Hook Usage
// ============================================================================

/*

// Send a single reflection
import { useMirrorback } from '@/hooks/useMirrorAPI'

function MyComponent() {
  const { sendReflection, loading, error } = useMirrorback('user-123')
  
  async function submit(text) {
    const result = await sendReflection(text, { 
      conversationId: 'thread-abc',
      offlineOnly: false 
    })
    console.log(result?.mirrorback)
  }
  
  return (
    <div>
      <input onChange={e => setText(e.target.value)} />
      <button onClick={() => submit(text)} disabled={loading}>
        {loading ? 'Reflecting...' : 'Reflect'}
      </button>
      {error && <div className="error">{error}</div>}
    </div>
  )
}

---

// Build a full reflection thread
import { useReflectionThread } from '@/hooks/useMirrorAPI'

function ReflectionThread() {
  const { reflections, sendReflection, loading } = useReflectionThread('user-123')
  
  async function handleSubmit(text) {
    await sendReflection(text, false) // not offline-only
  }
  
  return (
    <div>
      {reflections.map(r => (
        <div key={r.id}>
          <p>You: {r.input_text}</p>
          <p>Mirror: {r.mirrorback_text}</p>
        </div>
      ))}
      <textarea onChange={e => setText(e.target.value)} />
      <button onClick={() => handleSubmit(text)} disabled={loading}>
        Send
      </button>
    </div>
  )
}

---

// Show profile data
import { useMirrorProfile } from '@/hooks/useMirrorAPI'

function ProfileView() {
  const { profile, loading } = useMirrorProfile('user-123')
  
  if (loading) return <div>Loading...</div>
  
  return (
    <div>
      <h2>{profile?.user_id}</h2>
      <p>Tone: {profile?.preferred_tone}</p>
      <p>Openness: {profile?.openness_level * 100}%</p>
      
      <h3>Tensions</h3>
      <ul>
        {profile?.tensions_summary.map((t, i) => (
          <li key={i}>{t.label}</li>
        ))}
      </ul>
    </div>
  )
}

---

// Check system health
import { useMirrorHealth } from '@/hooks/useMirrorAPI'

function StatusBar() {
  const { health } = useMirrorHealth()
  
  return (
    <div className={`status ${health?.status}`}>
      {health?.local_models_available && <span>✓ Local models</span>}
      {health?.status === 'ok' && <span>✓ All systems up</span>}
      {health?.status === 'degraded' && <span>⚠ Some services down</span>}
    </div>
  )
}

*/

// ============================================================================
// FILE 7: Troubleshooting
// ============================================================================

/*

❌ CORS Error
Fix: Ensure .env has FRONTEND_ORIGIN=http://localhost:5173

❌ 404 on /mirrorback
Fix: Check api_routes.py is imported in main.py

❌ X-User-Id header error
Fix: All requests need X-User-Id header - hooks add it automatically

❌ "Cannot find module 'useMirrorAPI'"
Fix: Check file is at src/hooks/useMirrorAPI.ts

❌ "Local models not available"
Fix: Requires local/config.py - use cloud providers for now

❌ Frontend can't connect to API
Fix: Check VITE_MIRRORX_API_BASE env var, ensure backend is running

❌ Blank response in UI
Fix: Check browser console for errors, check Network tab for failed requests

*/

// ============================================================================
// FILE 8: Next Steps After Connection
// ============================================================================

/*

✓ Basic reflection working?
  → Test offline mode
  → Test multiple reflections in thread
  → Check profile updates

✓ All endpoints working?
  → Add authentication (JWT)
  → Add data validation
  → Add error handling improvements

✓ Ready for production?
  → Set up HTTPS
  → Configure production DB
  → Set up monitoring
  → Load testing
  → Deployment pipeline

*/
