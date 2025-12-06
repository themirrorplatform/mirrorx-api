# MirrorX Frontend Connection - Complete Package

## 📦 What You Got

Everything you need to connect your React frontend to the MirrorX backend API. All pieces are modular, type-safe, and ready to use.

### Backend (Python/FastAPI)

- **`schemas.py`** (200 lines)
  - All request/response models
  - Pydantic validation
  - Type hints throughout

- **`api_routes.py`** (450 lines)
  - 7 main endpoints
  - Factory pattern for dependency injection
  - Error handling & CORS

### Frontend (React/TypeScript)

- **`src/types/mirrorx.ts`** (150 lines)
  - Complete TypeScript definitions
  - Matches backend schemas exactly
  - IDE autocomplete support

- **`src/hooks/useMirrorAPI.ts`** (550 lines)
  - 7 custom React hooks
  - Async/await patterns
  - Error handling & loading states

- **`src/components/MirrorXComponents.tsx`** (400 lines)
  - 5 ready-to-use React components
  - Profile, threads, reflections, health
  - Full UI with forms and display

- **`src/components/MirrorXComponents.module.css`** (650 lines)
  - Complete professional styling
  - Responsive design
  - Dark mode ready

### Documentation

- **`FRONTEND_INTEGRATION.md`** - Step-by-step integration guide
- **`QUICK_START_FRONTEND.md`** - Copy-paste code snippets
- **`FRONTEND_CONNECTION_MANIFEST.py`** - Complete file reference
- **`deploy.sh`** - Automated setup & deployment script

## 🚀 Quick Start (5 Minutes)

### Backend

```bash
# 1. Copy new files to project root
# - schemas.py
# - api_routes.py

# 2. Update main.py
# Replace:
#   app = FastAPI()
# With:
#   from api_routes import create_app
#   from orchestrator import MirrorXOrchestrator
#   from database import get_db_client
#   
#   app = create_app(MirrorXOrchestrator(), get_db_client())

# 3. Add to .env
# FRONTEND_ORIGIN=http://localhost:5173

# 4. Start server
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

### Frontend

```bash
# 1. Copy files to frontend
# - src/types/mirrorx.ts
# - src/hooks/useMirrorAPI.ts
# - src/components/MirrorXComponents.tsx
# - src/components/MirrorXComponents.module.css

# 2. Create .env.local
echo "VITE_MIRRORX_API_BASE=http://localhost:8000" > mirrorx-frontend/.env.local

# 3. Update src/main.tsx
# import { MirrorXApp } from './components/MirrorXComponents'
# const userId = localStorage.getItem('userId') || 'user-' + Date.now()
# ReactDOM.render(<MirrorXApp userId={userId} />, document.getElementById('root'))

# 4. Start frontend
cd mirrorx-frontend
npm run dev
```

### Test It

```bash
# Terminal 1: Backend
python -m uvicorn main:app --reload

# Terminal 2: Frontend
cd mirrorx-frontend && npm run dev

# Browser
open http://localhost:5173
# Type a reflection and submit!
```

## 📋 API Endpoints

| Method | Endpoint | Purpose | Hook |
|--------|----------|---------|------|
| POST | `/mirrorback` | Send reflection, get mirrorback | `useMirrorback()` |
| GET | `/api/health` | Check system health | `useMirrorHealth()` |
| GET | `/api/profile/me` | Get user profile | `useMirrorProfile()` |
| GET | `/api/threads` | List conversation threads | `useMirrorThreads()` |
| GET | `/api/threads/{id}/reflections` | Get thread reflections | `useMirrorThread()` |
| GET | `/api/reflections/{id}` | Get single reflection | `useMirrorReflection()` |

## 💡 Usage Examples

### Send a Reflection

```tsx
import { useMirrorback } from '@/hooks/useMirrorAPI'

function ReflectScreen() {
  const { sendReflection, loading, error } = useMirrorback('user-123')
  
  async function handleSubmit(text: string) {
    const result = await sendReflection(text, {
      conversationId: 'thread-abc',
      offlineOnly: false
    })
    
    if (result) {
      console.log("Mirrorback:", result.mirrorback)
      console.log("Tensions:", result.tensions)
      console.log("Emotional state:", result.emotional_state)
    }
  }
  
  return (
    <div>
      <textarea placeholder="What's here?" />
      <button onClick={() => handleSubmit(text)} disabled={loading}>
        {loading ? 'Reflecting...' : 'Reflect'}
      </button>
      {error && <div className="error">{error}</div>}
    </div>
  )
}
```

### Build a Reflection Thread

```tsx
import { useReflectionThread } from '@/hooks/useMirrorAPI'

function Thread() {
  const { reflections, sendReflection, loading } = useReflectionThread('user-123')
  
  return (
    <div>
      {reflections.map(r => (
        <div key={r.id}>
          <p className="you">{r.input_text}</p>
          <p className="mirror">{r.mirrorback_text}</p>
        </div>
      ))}
      
      <textarea onChange={e => setText(e.target.value)} />
      <button onClick={() => sendReflection(text)} disabled={loading}>
        Send
      </button>
    </div>
  )
}
```

### Display Profile

```tsx
import { useMirrorProfile } from '@/hooks/useMirrorAPI'

function Profile() {
  const { profile, loading } = useMirrorProfile('user-123')
  
  if (loading) return <div>Loading...</div>
  
  return (
    <div className="profile">
      <h2>{profile?.user_id}</h2>
      <p>Tone: {profile?.preferred_tone}</p>
      
      <h3>Tensions Held</h3>
      <ul>
        {profile?.tensions_summary.map((t, i) => (
          <li key={i}>{t.label}</li>
        ))}
      </ul>
      
      <h3>Recent Patterns</h3>
      <ul>
        {profile?.regression_markers.map((l, i) => (
          <li key={i}>{l.loop}</li>
        ))}
      </ul>
    </div>
  )
}
```

## 🔧 Configuration

### Backend (.env)

```env
# API URLs
FRONTEND_ORIGIN=http://localhost:5173,https://mirrorx.example.com

# Database
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key

# AI Providers (required)
ANTHROPIC_API_KEY=sk-ant-...
ANTHROPIC_MODEL=claude-3-5-sonnet-20241022

OPENAI_API_KEY=sk-proj-...
OPENAI_MODEL=gpt-4-turbo-preview

# Optional Providers
GOOGLE_API_KEY=...
PERPLEXITY_API_KEY=...
```

### Frontend (.env.local)

```env
VITE_MIRRORX_API_BASE=http://localhost:8000
```

## 🧪 Testing

### Health Check

```bash
curl http://localhost:8000/api/health
```

### Send Reflection

```bash
curl -X POST http://localhost:8000/mirrorback \
  -H "Content-Type: application/json" \
  -H "X-User-Id: user-123" \
  -d '{
    "user_id": "user-123",
    "text": "I feel stuck",
    "offline_only": false
  }'
```

### Get Profile

```bash
curl http://localhost:8000/api/profile/me \
  -H "X-User-Id: user-123"
```

## 🚀 Production Deployment

### Build Frontend

```bash
cd mirrorx-frontend
npm run build
# Output: dist/
```

### Run Backend with Gunicorn

```bash
gunicorn main:app \
  --workers 4 \
  --worker-class uvicorn.workers.UvicornWorker \
  --bind 0.0.0.0:8000
```

### Deploy Frontend

```bash
# Serve with nginx/apache
# Point to mirrorx-frontend/dist/
```

### Environment Variables

```env
# Production
FRONTEND_ORIGIN=https://your-domain.com
SUPABASE_URL=production-db
SUPABASE_KEY=production-key

# All provider keys
ANTHROPIC_API_KEY=...
OPENAI_API_KEY=...
```

## 🔐 Authentication (Optional)

Add JWT authentication to endpoints:

```python
# api_routes.py
from fastapi.security import HTTPBearer
import jwt

security = HTTPBearer()

async def get_current_user(credential: HTTPAuthCredential = Depends(security)):
    try:
        payload = jwt.decode(credential.credentials, SECRET_KEY, algorithms=["HS256"])
        return payload.get("sub")
    except:
        raise HTTPException(status_code=401)

@app.post("/mirrorback")
async def mirrorback(
    body: MirrorbackRequest,
    user_id: str = Depends(get_current_user),
):
    # user_id is now validated from JWT
    ...
```

## 📊 Monitoring

The system provides several monitoring points:

- `GET /api/health` - Overall system status
- Detailed error messages in responses
- Logging of provider stats
- Request latency tracking
- Local models availability

## 🐛 Troubleshooting

| Problem | Solution |
|---------|----------|
| CORS error | Check FRONTEND_ORIGIN in .env includes frontend URL |
| 404 on endpoints | Verify api_routes.py imported and create_app() called |
| Missing X-User-Id | All endpoints require this header (hooks add it automatically) |
| Cannot connect to API | Check backend is running, API_BASE env var is correct |
| Local models not loading | Verify local/config.py exists, models downloaded |
| TypeScript errors | Re-copy src/types/mirrorx.ts, ensure TS version matches |

## 📚 Additional Resources

- **`FRONTEND_INTEGRATION.md`** - Detailed integration guide
- **`QUICK_START_FRONTEND.md`** - Code snippets for common tasks
- **`FRONTEND_CONNECTION_MANIFEST.py`** - Complete file reference
- **`deploy.sh`** - Automated setup script

## ✨ What's Included

✅ Complete API interface (7 endpoints)
✅ Type-safe TypeScript definitions
✅ Production-ready React hooks
✅ Professional UI components
✅ Complete styling (CSS modules)
✅ CORS configuration
✅ Error handling throughout
✅ Offline mode support
✅ Health checks
✅ Local models integration
✅ API documentation
✅ Deployment guide

## 🎯 Next Steps

1. **Copy files** - Backend: schemas.py, api_routes.py
2. **Update main.py** - Use create_app() factory
3. **Copy frontend files** - Types, hooks, components, styles
4. **Configure .env** - Add API keys and URLs
5. **Test** - Run backend and frontend, send test reflection
6. **Deploy** - Follow production deployment guide

## 💬 Support

Refer to the detailed guides:
- Step-by-step: `FRONTEND_INTEGRATION.md`
- Quick reference: `QUICK_START_FRONTEND.md`
- File reference: `FRONTEND_CONNECTION_MANIFEST.py`
- Automated setup: `deploy.sh`

---

**Everything is ready to go. Wire it up and start reflecting!** 🪞✨
