# MirrorX Supabase Setup Guide

Complete guide to migrate MirrorX to Supabase and get everything running.

---

## Step 1: Create Supabase Project

1. Go to https://supabase.com
2. Sign in or create account
3. Click **"New Project"**
4. Fill in:
   - **Name**: `mirrorx` (or your preferred name)
   - **Database Password**: Choose a strong password (save it!)
   - **Region**: Choose closest to your users (e.g., `US West`)
   - **Pricing Plan**: Free tier is fine for development
5. Click **"Create new project"**
6. Wait 2-3 minutes for project to provision

---

## Step 2: Run Database Migration

### 2.1 Open SQL Editor

1. In your Supabase project dashboard, click **"SQL Editor"** in left sidebar
2. Click **"New query"**

### 2.2 Copy and Run Migration

1. Open `supabase_setup_complete.sql` in this repo
2. Copy the ENTIRE file contents
3. Paste into Supabase SQL Editor
4. Click **"Run"** (or press Ctrl+Enter)

**Expected result:**
- ✅ Green success message
- ✅ "Success. No rows returned" (this is normal)
- ✅ Takes 5-10 seconds to complete

### 2.3 Verify Tables Created

1. Click **"Table Editor"** in left sidebar
2. You should see all these tables:
   - `mx_users`
   - `mx_reflections`
   - `mx_mirrorbacks`
   - `mx_identity_snapshots`
   - `mx_conductor_bundles`
   - `mx_graph_nodes`
   - `mx_graph_edges`
   - `mx_identity_deltas`
   - `mx_evolution_events`
   - `mx_router_config`

If you see all 10 tables → ✅ **Migration successful!**

---

## Step 3: Get API Credentials

### 3.1 Get Supabase URL

1. Click **"Settings"** (gear icon) in left sidebar
2. Click **"API"** section
3. Under **"Project URL"**, copy the URL
   - Format: `https://xxxxxxxxxxxxx.supabase.co`

### 3.2 Get Supabase Keys

In the same API settings page:

1. **For Development (Local Backend):**
   - Copy **"anon / public"** key
   - This is safe for frontend and development

2. **For Production (Cloud Run):**
   - Copy **"service_role"** key (click "Reveal" first)
   - ⚠️ Keep this secret! Never commit to git!
   - Use this for backend API on Cloud Run

---

## Step 4: Update Environment Variables

### 4.1 Update Local `.env` File

Open `c:\Users\ilyad\OneDrive\Desktop\mirrorx-api\.env` and add:

```env
# Supabase Configuration
SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
SUPABASE_KEY=your-anon-or-service-role-key-here
```

### 4.2 Update Frontend `.env` File

Open `mirrorx-frontend\.env` (create if doesn't exist) and add:

```env
VITE_SUPABASE_URL=https://xxxxxxxxxxxxx.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-public-key-here
```

**Important:** Frontend uses `anon` key, backend uses `service_role` key for production.

---

## Step 5: Enable Authentication

### 5.1 Configure Auth Settings

1. In Supabase dashboard, click **"Authentication"**
2. Click **"Providers"**
3. Ensure **"Email"** is enabled (should be by default)

### 5.2 Configure Site URL (for frontend)

1. Go to **Authentication > URL Configuration**
2. Add your frontend URLs:
   - **Site URL**: `http://localhost:5173` (for local dev)
   - **Redirect URLs**: Add `http://localhost:5173/**`

For production, add your production frontend URL (e.g., `https://mirrorx.app`).

---

## Step 6: Test Connection

### 6.1 Test Backend Connection

Create a test script `test_supabase_connection.py`:

```python
import os
from dotenv import load_dotenv
from supabase import create_client

load_dotenv()

url = os.getenv("SUPABASE_URL")
key = os.getenv("SUPABASE_KEY")

print(f"Connecting to: {url}")

supabase = create_client(url, key)

# Test: List tables
print("✅ Connected! Testing query...")

result = supabase.table("mx_users").select("*").limit(1).execute()
print(f"✅ Query successful! Users found: {len(result.data)}")
```

Run it:
```powershell
& .\.venv\Scripts\Activate.ps1
python test_supabase_connection.py
```

Expected output:
```
Connecting to: https://xxxxxxxxxxxxx.supabase.co
✅ Connected! Testing query...
✅ Query successful! Users found: 0
```

### 6.2 Test Frontend Connection

Start the frontend:
```powershell
cd mirrorx-frontend
npm run dev
```

Open http://localhost:5173 in your browser:
- You should see the login screen
- Try creating an account
- Check Supabase **Authentication > Users** to see new user

---

## Step 7: Verify Database Structure

### 7.1 Check All Tables

In Supabase **Table Editor**, verify each table has correct columns:

**mx_users:**
- id (uuid)
- email (text)
- display_name (text)
- created_at (timestamp)
- updated_at (timestamp)

**mx_reflections:**
- id (uuid)
- user_id (uuid, FK)
- conversation_id (uuid)
- text (text)
- created_at (timestamp)

**mx_identity_snapshots:**
- id (uuid)
- user_id (uuid, FK)
- tensions (text[])
- paradoxes (text[])
- goals (text[])
- recurring_loops (text[])
- dominant_tension (text)
- big_question (text)
- emotional_baseline (text)
- created_at (timestamp)
- updated_at (timestamp)

### 7.2 Check Functions

Run this query in SQL Editor:

```sql
SELECT proname FROM pg_proc WHERE proname IN (
  'apply_identity_delta',
  'get_user_history',
  'get_evolution_timeline'
);
```

Expected: 3 rows returned

### 7.3 Check RLS Policies

Run this query:

```sql
SELECT tablename, policyname 
FROM pg_policies 
WHERE tablename LIKE 'mx_%'
ORDER BY tablename;
```

Expected: Multiple policies per table

---

## Step 8: Test Full Flow

### 8.1 Start Backend

```powershell
cd c:\Users\ilyad\OneDrive\Desktop\mirrorx-api
& .\.venv\Scripts\Activate.ps1
python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

### 8.2 Start Frontend

```powershell
cd mirrorx-frontend
npm run dev
```

### 8.3 Test Reflection Flow

1. Open http://localhost:5173
2. Create account or sign in
3. Type a reflection (e.g., "I've been feeling conflicted about my career")
4. Click "Reflect"
5. Wait for mirrorback response

### 8.4 Verify in Supabase

Go to Supabase **Table Editor**:

1. Check `mx_reflections` - should have new row
2. Check `mx_mirrorbacks` - should have AI response
3. Check `mx_identity_snapshots` - should have identity data
4. Check `mx_conductor_bundles` - should have orchestrator data

If all have data → ✅ **Full flow working!**

---

## Troubleshooting

### Issue: "relation mx_users does not exist"

**Cause:** Migration didn't run successfully

**Fix:**
1. Go to SQL Editor
2. Run the entire `supabase_setup_complete.sql` again
3. Check for error messages in red

### Issue: "JWT expired" or "Invalid API key"

**Cause:** Wrong API key or expired session

**Fix:**
1. Verify `SUPABASE_KEY` in `.env` matches Supabase dashboard
2. For backend, use `service_role` key
3. For frontend, use `anon` key

### Issue: "Row Level Security policy violation"

**Cause:** RLS policies not configured correctly

**Fix:**
1. In SQL Editor, run:
```sql
ALTER TABLE mx_reflections ENABLE ROW LEVEL SECURITY;
-- Run all RLS policy creation statements from migration
```

### Issue: "Cannot insert into mx_reflections"

**Cause:** User not authenticated or wrong user_id

**Fix:**
1. Check user is logged in (check `auth.uid()`)
2. Verify `user_id` in request matches authenticated user
3. Check RLS policies allow insert

### Issue: Backend can't connect to Supabase

**Cause:** Network issue or wrong URL

**Fix:**
1. Verify `SUPABASE_URL` is correct (no trailing slash)
2. Check internet connection
3. Try from SQL Editor directly to isolate issue

---

## Database Maintenance

### Backup Database

Supabase automatically backs up free tier projects daily. For manual backup:

1. Go to **Database > Backups**
2. Click **"Start backup"**

### View Logs

1. Go to **Logs**
2. Select **"Postgres Logs"** or **"API Logs"**
3. Filter by time range

### Monitor Usage

1. Go to **Settings > Usage**
2. Check:
   - Database size
   - API requests
   - Bandwidth
   - Storage

Free tier limits:
- 500 MB database
- 2 GB bandwidth/month
- 1 GB file storage

---

## Production Configuration

### For Cloud Run Deployment:

1. **Use service_role key** in backend env vars
2. **Enable SSL** (Supabase enforces this)
3. **Set connection pooling** if needed
4. **Configure CORS** in Supabase dashboard:
   - Go to **Settings > API**
   - Add your frontend domain

### Scaling Considerations:

- Free tier: 500 MB database, good for ~10K users
- Pro tier: 8 GB database, unlimited API requests
- Team tier: 100 GB database, dedicated resources

### Security Checklist:

- ✅ RLS policies enabled on all tables
- ✅ Service role key in backend only (not frontend)
- ✅ Anon key in frontend only
- ✅ CORS configured for production domain
- ✅ Auth email confirmation enabled (optional)
- ✅ Rate limiting configured (optional)

---

## Next Steps After Setup

1. ✅ Database migrated and tested
2. ✅ Backend connected to Supabase
3. ✅ Frontend authentication working
4. ✅ Full reflection flow tested
5. → Deploy backend to Cloud Run
6. → Deploy frontend to Vercel/Netlify
7. → Update production URLs in Supabase
8. → Test production deployment

---

## Support Resources

- **Supabase Docs**: https://supabase.com/docs
- **Supabase Discord**: https://discord.supabase.com
- **MirrorX Docs**: See `README.md` and `CONDUCTOR.md` in this repo

---

**Setup Complete! 🎉**

Your MirrorX database is now fully migrated to Supabase and ready for production deployment.
