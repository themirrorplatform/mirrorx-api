<!--
MIRRORX FRONTEND CONNECTION - FILE INDEX

Everything you need to wire the React frontend to the backend API.
Start here for navigation and quick reference.
-->

# MirrorX Frontend Connection - Complete Index

## 🎯 Start Here

1. **README_FRONTEND.md** - Complete overview with examples
2. **QUICK_START_FRONTEND.md** - Copy-paste code snippets
3. **FRONTEND_INTEGRATION.md** - Step-by-step integration guide

## 📦 Files Created

### Backend (Python/FastAPI)

| File | Purpose | Lines | Status |
|------|---------|-------|--------|
| `schemas.py` | Pydantic request/response models | 200 | ✅ Ready |
| `api_routes.py` | FastAPI route handlers | 450 | ✅ Ready |

**What to do:** Copy both files to your project root, then update `main.py` to use `create_app()`.

### Frontend (React/TypeScript)

| File | Purpose | Lines | Status |
|------|---------|-------|--------|
| `mirrorx-frontend/src/types/mirrorx.ts` | TypeScript type definitions | 150 | ✅ Ready |
| `mirrorx-frontend/src/hooks/useMirrorAPI.ts` | React API hooks (7 hooks) | 550 | ✅ Ready |
| `mirrorx-frontend/src/components/MirrorXComponents.tsx` | React components (5 components) | 400 | ✅ Ready |
| `mirrorx-frontend/src/components/MirrorXComponents.module.css` | Styling for components | 650 | ✅ Ready |

**What to do:** Copy all four files to the specified locations in your frontend.

### Configuration Files

| File | Purpose | Status |
|------|---------|--------|
| `.env` (backend) | Environment variables with API keys | ⏳ Need to fill |
| `.env.local` (frontend) | Frontend API base URL | ✅ Auto-created |

### Documentation

| File | Purpose | Read Time |
|------|---------|-----------|
| `README_FRONTEND.md` | Complete package overview with examples | 10 min |
| `QUICK_START_FRONTEND.md` | Quick copy-paste snippets | 5 min |
| `FRONTEND_INTEGRATION.md` | Detailed step-by-step guide | 15 min |
| `FRONTEND_CONNECTION_MANIFEST.py` | Complete file reference and checklist | 20 min |

### Utilities

| File | Purpose | Run With |
|------|---------|----------|
| `verify_frontend_connection.py` | Verify all files are in place | `python verify_frontend_connection.py` |
| `deploy.sh` | Automated setup and deployment | `bash deploy.sh dev` |

## 🚀 Quick Start (Choose One)

### Option A: Manual Setup

```bash
# Backend
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000

# Frontend (new terminal)
cd mirrorx-frontend
npm run dev
```

### Option B: Automated Setup

```bash
bash deploy.sh dev
# Choose option 4 to run both servers
```

### Option C: Verify Before Starting

```bash
python verify_frontend_connection.py
# Checks everything is in place
```

## 📋 Integration Checklist

- [ ] Copy `schemas.py` to project root
- [ ] Copy `api_routes.py` to project root
- [ ] Update `main.py` to use `create_app()`
- [ ] Copy frontend files to correct locations
- [ ] Fill in `.env` with API keys
- [ ] Run `verify_frontend_connection.py`
- [ ] Start backend: `python -m uvicorn main:app --reload`
- [ ] Start frontend: `npm run dev`
- [ ] Open http://localhost:5173
- [ ] Test by sending a reflection

## 🔧 API Overview

### Endpoints Available

```
POST   /mirrorback                           # Send reflection, get mirrorback
GET    /api/health                          # Check system health
GET    /api/profile/me                      # Get user profile
GET    /api/threads                         # List threads
GET    /api/threads/{thread_id}             # Get specific thread
GET    /api/threads/{thread_id}/reflections # Get thread reflections
GET    /api/reflections/{reflection_id}     # Get single reflection
```

### React Hooks Available

```typescript
useMirrorback(userId)              // Send reflection
useMirrorProfile(userId)           // Get profile
useMirrorThreads(userId)           // List threads
useMirrorThread(userId, threadId)  // Get thread
useMirrorReflection(userId, id)    // Get reflection
useMirrorHealth()                  // Check health
useReflectionThread(userId, threadId) // Build thread
```

### React Components Available

```tsx
<ReflectScreen userId={id} />      // Main reflection UI
<ThreadListView userId={id} />     // Show past threads
<ProfileCard userId={id} />        // Display profile
<HealthIndicator />                // System status
<MirrorXApp userId={id} />         // Complete app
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
  -d '{"user_id":"user-123","text":"I feel stuck"}'
```

### Get Profile
```bash
curl http://localhost:8000/api/profile/me -H "X-User-Id: user-123"
```

## 🐛 Troubleshooting

### "CORS error"
→ Check `FRONTEND_ORIGIN` in `.env` includes your frontend URL

### "404 on /mirrorback"
→ Verify `api_routes.py` is imported and `create_app()` is called in `main.py`

### "Cannot find module 'useMirrorAPI'"
→ Check file is at `src/hooks/useMirrorAPI.ts`

### "API returns 401"
→ All requests need `X-User-Id` header (hooks add this automatically)

### Full troubleshooting guide in `FRONTEND_INTEGRATION.md`

## 📚 Documentation Map

```
README_FRONTEND.md
├── Quick Start
├── API Endpoints (table)
├── Usage Examples (tsx)
├── Configuration (.env)
├── Testing (curl/bash)
├── Production Deployment
├── Authentication (optional)
└── Troubleshooting

QUICK_START_FRONTEND.md
├── main.py snippet
├── .env.local snippet
├── main.tsx snippet
├── Curl examples
├── React hook examples
└── Next steps

FRONTEND_INTEGRATION.md
├── Step 1: Update main.py
├── Step 2: Environment variables
├── Step 3: Frontend setup
├── Step 4: Orchestrator integration
├── Step 5: Testing checklist
├── Step 6: Deployment
├── Step 7: Troubleshooting
├── Step 8: Authentication
└── API response examples

FRONTEND_CONNECTION_MANIFEST.py
├── Backend files (with exports)
├── Frontend files (with hooks)
├── Documentation files
├── Directory structure
├── API endpoints (quick ref)
├── Integration checklist
├── Architecture notes
└── Common tasks
```

## 🎯 Typical Workflow

1. **Verify Setup**
   ```bash
   python verify_frontend_connection.py
   ```

2. **Read Overview**
   ```
   Open README_FRONTEND.md
   ```

3. **Follow Integration Guide**
   ```
   Open FRONTEND_INTEGRATION.md
   Follow steps 1-3
   ```

4. **Start Servers**
   ```bash
   bash deploy.sh dev
   # Or manually start both
   ```

5. **Test**
   ```
   Open http://localhost:5173
   Send a reflection
   Check browser console and Network tab
   ```

6. **Deploy** (when ready)
   ```
   Follow "Production Deployment" in README_FRONTEND.md
   ```

## 📞 Quick Reference

### Most Used Commands

```bash
# Verify everything
python verify_frontend_connection.py

# Start backend
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000

# Start frontend
cd mirrorx-frontend && npm run dev

# Test backend
curl http://localhost:8000/api/health

# View API docs
http://localhost:8000/docs  (in browser)
```

### Most Used Files

- **Implementation**: `schemas.py`, `api_routes.py`, `useMirrorAPI.ts`, `MirrorXComponents.tsx`
- **Reference**: `README_FRONTEND.md`, `QUICK_START_FRONTEND.md`
- **Integration**: `FRONTEND_INTEGRATION.md`, `FRONTEND_CONNECTION_MANIFEST.py`
- **Verification**: `verify_frontend_connection.py`

## ✨ What You Have

✅ 7 API endpoints (GET/POST)
✅ 7 React hooks for all endpoints
✅ 5 ready-to-use React components
✅ Complete TypeScript type safety
✅ Professional CSS styling
✅ Comprehensive documentation
✅ Automated verification
✅ Deployment scripts
✅ Error handling throughout
✅ CORS configuration
✅ Health checks
✅ Local models support

## 🎓 Learning Path

1. **15 minutes**: Read `README_FRONTEND.md`
2. **5 minutes**: Run `verify_frontend_connection.py`
3. **10 minutes**: Follow `QUICK_START_FRONTEND.md` snippets
4. **20 minutes**: Read `FRONTEND_INTEGRATION.md` steps
5. **30 minutes**: Copy files and integrate
6. **15 minutes**: Test all endpoints
7. **Start developing!**

---

**Everything is ready to go. Pick a guide and start building!** 🚀

For detailed step-by-step instructions, see **`FRONTEND_INTEGRATION.md`**
For quick copy-paste code, see **`QUICK_START_FRONTEND.md`**
For complete overview, see **`README_FRONTEND.md`**
