# Mirror-X API Server (FastAPI)

Mirror-X is a **reflective intelligence system**.

It does **not** give advice, suggestions, or prescriptions.  
It reflects patterns, tensions, and contradictions back to the user.

This service exposes the HTTP API that your frontend (The Mirror / Discussion Hub) will call.

---

## Features

- `POST /api/reflect` — main reflection endpoint
- `GET /api/user/{user_id}/history` — fetch recent reflections + mirrorbacks
- `POST /api/user/create` — create a user record
- Safety layer for crisis language (suicide / self-harm)
- Tone detection using Anthropic Claude
- MirrorCore linting to enforce **“reflection, not prescription”**
- Supabase-backed storage for:
  - `users`
  - `reflections`
  - `mirrorbacks`
  - `belief_states`

---

## Database Schema

This API expects the following tables (PostgreSQL / Supabase):

```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  calibration_complete BOOLEAN DEFAULT false
);

CREATE TABLE reflections (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  content TEXT NOT NULL,
  tone VARCHAR(50),
  felt_intensity FLOAT,
  timestamp TIMESTAMP DEFAULT NOW()
);

CREATE TABLE mirrorbacks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reflection_id UUID REFERENCES reflections(id),
  content TEXT NOT NULL,
  themes_surfaced TEXT[],
  timestamp TIMESTAMP DEFAULT NOW()
);

CREATE TABLE belief_states (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id),
  domain_tags TEXT[],
  belief_text TEXT,
  first_expressed TIMESTAMP,
  last_expressed TIMESTAMP
);
