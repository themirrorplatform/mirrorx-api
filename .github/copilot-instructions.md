This repository contains a small reflective-intelligence service (Mirror‑X).
Use these instructions to help you be productive quickly when editing or extending the codebase.

**Big Picture**
- **API (backend):** `main.py` — FastAPI app exposing `/api/reflect`, `/api/user/create`, `/api/user/{id}/history`.
- **Orchestration:** `orchestrator.py` — coordinates multiple provider modules (OpenAI, Anthropic/Claude, Gemini, Perplexity) and builds the context passed to the mirrorcore provider.
- **MirrorCore / Linting:** `mirrorcore.py` — constructs prompts and enforces the project policy: respond with observations and open-ended invitations only. The file contains `FORBIDDEN_PATTERNS` and `mirrorcore_lint()` which must be respected.
- **Safety:** `safety.py` — simple crisis-keyword detector. If `safety_check()` signals `bypass_reflection`, callers MUST NOT call external AI providers and should return the crisis response directly.
- **Storage:** `database.py` — primary integration with Supabase; when `SUPABASE_URL`/`SUPABASE_KEY` are missing, an in-memory fallback is used for local development (thread-safe maps).
- **Frontend:** `mirrorx-frontend/` — React + Vite app. It calls the API endpoints above.

**Critical files to consult**
- `main.py` — HTTP surface, CORS config, theme extractor used by frontend.
- `orchestrator.py` — canonical workflow steps (safety → context pulls → provider calls → lint). See comments; Geminis calls are currently disabled with a fallback.
- `mirrorcore.py` & `mirrorcore_system_prompt.txt` — the large system prompt lives in the repo and is loaded via `MIRRORCORE_PROMPT_FILE`.
- `safety.py` — crisis-handling semantics and tone detection hooks.
- `database.py` — Supabase integration and the in-memory dev fallback (important for local tests).
- `providers/` — plug-in provider adapters (OpenAI, Anthropic wrappers, Perplexity, etc.). Add new providers here and update `orchestrator.py`.

**Environment variables & runtime behavior**
- `SUPABASE_URL`, `SUPABASE_KEY` — if present, production DB is used; otherwise local in-memory DB is used (useful when running tests locally).
- `ANTHROPIC_API_KEY`, `ANTHROPIC_MODEL` — Claude/Anthropic calls. If `ANTHROPIC_API_KEY` is missing, MirrorCore falls back to a deterministic local mirrorback (see `mirrorcore.generate_mirrorback`).
- `MIRRORCORE_PROMPT_FILE` or `MIRRORCORE_SYSTEM_PROMPT` — path or inline system prompt used for Claude. Prefer setting `MIRRORCORE_PROMPT_FILE=mirrorcore_system_prompt.txt`.
- `FRONTEND_ORIGIN` — controls CORS origins the API allows.

**Example `.env` / quick-start**
- Copy `.env.example` to `.env` and fill in keys for the providers you plan to use.
- Minimal local dev: you can run without any provider keys — the app uses
  deterministic local fallbacks (mirrorcore local fallback, in-memory DB).

**Testing & validation**
- Added a small test suite under `tests/`:
  - `tests/test_orchestrator.py` — mocks provider adapters and exercises the
    orchestration flow (safety → context pulls → provider calls → lint).
  - `tests/test_providers.py` — checks `mirrorcore` fallback and linting.
- Run tests (from project root):

```powershell
& ./.venv/Scripts/Activate.ps1
python -m pytest -q
```

If you don't have `pytest` installed in your venv, install it with:

```powershell
python -m pip install pytest
```

**How to run locally (dev)**
- Create and activate the virtualenv (Windows PowerShell):
  - `& ./.venv/Scripts/Activate.ps1`
- Install deps (if not already): `python -m pip install -r requirements.txt`
- Run the API (FastAPI + Uvicorn):
  - `python -m uvicorn main:app --reload --host 127.0.0.1 --port 8000`
- Frontend (separate terminal):
  - `cd mirrorx-frontend`
  - `npm install`
  - `npm run dev`
- Quick smoke tests (require API running): run `python test_reflect.py` or `python test_history.py`.

**Docker / VSCode tasks**
- The repo contains a `Dockerfile`. VSCode tasks available in this workspace:
  - `docker-build` — builds `mirrorxapi:latest`.
  - `docker-run: debug` — depends on `docker-build` and runs `uvicorn main:app --host 0.0.0.0 --port 8000` inside the container.

**Project-specific conventions & gotchas**
- Mirror-X policy: generated text must be reflective, not prescriptive. Enforcement points:
  - `FORBIDDEN_PATTERNS` in `mirrorcore.py` — regexes that disallow advice-like language.
  - `mirrorcore_lint()` is run after generation and returned to the client (`lint_passed`, `lint_violations`).
- Safety flow: `safety_check()` may return `{"bypass_reflection": True, "response": <text>}` — callers (e.g., `orchestrator.process_reflection_orchestrated`) return immediately with that response and must not call AI providers.
- Providers live under `providers/`. Orchestrator imports provider helpers and expects `async` adapters where used with `await`.
- Geminis and some provider integrations are known to be flaky or disabled (see comments in `orchestrator.py`). Prefer adding robust retries and clear fallbacks.
- Database fallback: tests and local development rely on `database.py`'s in-memory store. Do not assume persistence when `SUPABASE_*` are unset.

**When adding code**
- If you add a new provider adapter, place it under `providers/` and update `orchestrator.py` to import it and add sensible fallbacks.
- If you adjust MirrorCore constraints, update both `MIRRORCORE_SYSTEM_PROMPT` (`mirrorcore_system_prompt.txt`) and `FORBIDDEN_PATTERNS` to keep runtime checks consistent.

If anything above is unclear or missing, tell me which area to expand (run steps, envs, providers, or safety/ linting) and I'll iterate.
