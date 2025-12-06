-- Migration: Comprehensive Identity Graph Schema for MirrorX
-- Created: 2025-01-04
-- Description: Full identity memory system with tensions, loops, beliefs, and analytics

-- =============================================================================
-- CORE TABLES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- mirrorx_users (core user table)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mirrorx_users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  auth_user_id UUID UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  handle TEXT UNIQUE,
  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_users_auth_user_id ON mirrorx_users(auth_user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_users_handle ON mirrorx_users(handle);

COMMENT ON TABLE mirrorx_users IS 'Core user table for MirrorX identity system';

-- -----------------------------------------------------------------------------
-- mirrorx_reflections (every interaction)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mirrorx_reflections (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES mirrorx_users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- raw input/output
  input_text TEXT NOT NULL,
  mirrorback_text TEXT,

  -- metadata
  conversation_id UUID,
  source TEXT,
  language_code TEXT DEFAULT 'en',

  -- quick flags for querying
  has_grounding BOOLEAN DEFAULT FALSE,
  is_regression BOOLEAN DEFAULT FALSE,
  is_breakthrough BOOLEAN DEFAULT FALSE,

  -- optional: cache full orchestrator bundle
  bundles JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_reflections_user_id ON mirrorx_reflections(user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_reflections_created_at ON mirrorx_reflections(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_mirrorx_reflections_conversation_id ON mirrorx_reflections(conversation_id);

COMMENT ON TABLE mirrorx_reflections IS 'Every interaction with MirrorX - one row per reflection';

-- =============================================================================
-- IDENTITY LAYER: TENSIONS, LOOPS, BELIEFS
-- =============================================================================

-- -----------------------------------------------------------------------------
-- mirrorx_tensions (paradoxes and conflicts)
-- -----------------------------------------------------------------------------
CREATE TYPE tension_type AS ENUM ('paradox', 'conflict', 'identity', 'goal');

CREATE TABLE IF NOT EXISTS mirrorx_tensions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES mirrorx_users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  label TEXT NOT NULL,
  description TEXT,
  type tension_type NOT NULL DEFAULT 'paradox',

  pole_a TEXT,
  pole_b TEXT,

  strength NUMERIC DEFAULT 0.5 CHECK (strength >= 0 AND strength <= 1),
  resolved_at TIMESTAMPTZ,

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_tensions_user_id ON mirrorx_tensions(user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_tensions_label ON mirrorx_tensions(user_id, label);
CREATE INDEX IF NOT EXISTS idx_mirrorx_tensions_strength ON mirrorx_tensions(strength DESC);
CREATE INDEX IF NOT EXISTS idx_mirrorx_tensions_active ON mirrorx_tensions(user_id) WHERE resolved_at IS NULL;

COMMENT ON TABLE mirrorx_tensions IS 'Named tensions and paradoxes (e.g., "control vs surrender")';

-- -----------------------------------------------------------------------------
-- mirrorx_loops (recurring patterns)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mirrorx_loops (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES mirrorx_users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  name TEXT NOT NULL,
  description TEXT,

  first_detected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_detected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  occurrence_count INTEGER NOT NULL DEFAULT 1,

  active BOOLEAN NOT NULL DEFAULT TRUE,

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_loops_user_id ON mirrorx_loops(user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_loops_name ON mirrorx_loops(user_id, name);
CREATE INDEX IF NOT EXISTS idx_mirrorx_loops_active ON mirrorx_loops(user_id) WHERE active = TRUE;
CREATE INDEX IF NOT EXISTS idx_mirrorx_loops_occurrence ON mirrorx_loops(occurrence_count DESC);

COMMENT ON TABLE mirrorx_loops IS 'Recurring patterns and stuck scripts (e.g., "always chasing certainty")';

-- -----------------------------------------------------------------------------
-- mirrorx_beliefs (stories about self/world)
-- -----------------------------------------------------------------------------
CREATE TYPE belief_status AS ENUM ('stated', 'implied', 'questioned', 'shifted', 'rejected');

CREATE TABLE IF NOT EXISTS mirrorx_beliefs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES mirrorx_users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  text TEXT NOT NULL,
  status belief_status NOT NULL DEFAULT 'stated',

  first_seen_reflection_id UUID REFERENCES mirrorx_reflections(id),
  last_seen_reflection_id UUID REFERENCES mirrorx_reflections(id),

  importance NUMERIC DEFAULT 0.5 CHECK (importance >= 0 AND importance <= 1),

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_beliefs_user_id ON mirrorx_beliefs(user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_beliefs_status ON mirrorx_beliefs(user_id, status);
CREATE INDEX IF NOT EXISTS idx_mirrorx_beliefs_importance ON mirrorx_beliefs(importance DESC);
CREATE INDEX IF NOT EXISTS idx_mirrorx_beliefs_text ON mirrorx_beliefs USING gin(to_tsvector('english', text));

COMMENT ON TABLE mirrorx_beliefs IS 'Beliefs and stories user tells about self/world';

-- =============================================================================
-- ANALYTICS BUNDLES: EMOTION, TONE, LOGIC, GROUNDING
-- =============================================================================

-- -----------------------------------------------------------------------------
-- mirrorx_emotion_snapshots (Hume's read per reflection)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mirrorx_emotion_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  primary_emotion TEXT,
  secondary_emotion TEXT,

  valence NUMERIC CHECK (valence >= -1 AND valence <= 1),
  arousal NUMERIC CHECK (arousal >= 0 AND arousal <= 1),
  intensity NUMERIC CHECK (intensity >= 0 AND intensity <= 1),

  raw JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_emotion_snapshots_reflection_id ON mirrorx_emotion_snapshots(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_emotion_snapshots_primary ON mirrorx_emotion_snapshots(primary_emotion);

COMMENT ON TABLE mirrorx_emotion_snapshots IS 'Emotional state per reflection (from Hume or tone detection)';

-- -----------------------------------------------------------------------------
-- mirrorx_tone_decisions (what tone conductor chose)
-- -----------------------------------------------------------------------------
CREATE TYPE mirror_tone AS ENUM ('soft', 'direct', 'playful', 'austere', 'silent', 'provocative');
CREATE TYPE tone_intensity AS ENUM ('low', 'medium', 'high');
CREATE TYPE tone_focus AS ENUM ('emotion', 'logic', 'story', 'paradox');

CREATE TABLE IF NOT EXISTS mirrorx_tone_decisions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  tone mirror_tone NOT NULL,
  intensity tone_intensity NOT NULL,
  focus tone_focus NOT NULL,

  rationale TEXT,
  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_tone_decisions_reflection_id ON mirrorx_tone_decisions(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_tone_decisions_tone ON mirrorx_tone_decisions(tone);

COMMENT ON TABLE mirrorx_tone_decisions IS 'Tone decisions made by conductor per reflection';

-- -----------------------------------------------------------------------------
-- mirrorx_logic_maps (Gemini's logic analysis)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mirrorx_logic_maps (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  claims JSONB NOT NULL DEFAULT '[]'::JSONB,
  implied_claims JSONB NOT NULL DEFAULT '[]'::JSONB,
  contradictions JSONB NOT NULL DEFAULT '[]'::JSONB,
  paradoxes JSONB NOT NULL DEFAULT '[]'::JSONB,
  possible_paths JSONB NOT NULL DEFAULT '[]'::JSONB,

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_logic_maps_reflection_id ON mirrorx_logic_maps(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_logic_maps_paradoxes_gin ON mirrorx_logic_maps USING gin(paradoxes);

COMMENT ON TABLE mirrorx_logic_maps IS 'Logic analysis from Gemini: claims, contradictions, paradoxes';

-- -----------------------------------------------------------------------------
-- mirrorx_grounding_contexts (Perplexity's factual context)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mirrorx_grounding_contexts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  needed BOOLEAN NOT NULL DEFAULT FALSE,
  retrieved_facts JSONB NOT NULL DEFAULT '[]'::JSONB,
  citations JSONB NOT NULL DEFAULT '[]'::JSONB,

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_grounding_contexts_reflection_id ON mirrorx_grounding_contexts(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_grounding_contexts_needed ON mirrorx_grounding_contexts(needed) WHERE needed = TRUE;

COMMENT ON TABLE mirrorx_grounding_contexts IS 'External grounding from Perplexity when needed';

-- -----------------------------------------------------------------------------
-- mirrorx_semantic_analyses (GPT's semantic parse)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS mirrorx_semantic_analyses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  core_question TEXT,
  hidden_question TEXT,

  topics JSONB NOT NULL DEFAULT '[]'::JSONB,
  explicit_beliefs JSONB NOT NULL DEFAULT '[]'::JSONB,
  implicit_beliefs JSONB NOT NULL DEFAULT '[]'::JSONB,
  self_stories JSONB NOT NULL DEFAULT '[]'::JSONB,

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_semantic_analyses_reflection_id ON mirrorx_semantic_analyses(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_semantic_analyses_topics_gin ON mirrorx_semantic_analyses USING gin(topics);

COMMENT ON TABLE mirrorx_semantic_analyses IS 'Semantic parsing from OpenAI: questions, topics, beliefs';

-- =============================================================================
-- LINK TABLES: HOW REFLECTIONS TOUCH IDENTITY
-- =============================================================================

-- -----------------------------------------------------------------------------
-- mirrorx_reflection_tensions (reflection ↔ tension links)
-- -----------------------------------------------------------------------------
CREATE TYPE tension_link_role AS ENUM ('touched', 'intensified', 'softened', 'resolved');

CREATE TABLE IF NOT EXISTS mirrorx_reflection_tensions (
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  tension_id UUID NOT NULL REFERENCES mirrorx_tensions(id) ON DELETE CASCADE,
  role tension_link_role NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  PRIMARY KEY (reflection_id, tension_id, role)
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_reflection_tensions_reflection ON mirrorx_reflection_tensions(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_reflection_tensions_tension ON mirrorx_reflection_tensions(tension_id);

COMMENT ON TABLE mirrorx_reflection_tensions IS 'Links reflections to tensions they touch/intensify/soften/resolve';

-- -----------------------------------------------------------------------------
-- mirrorx_reflection_loops (reflection ↔ loop links)
-- -----------------------------------------------------------------------------
CREATE TYPE loop_link_status AS ENUM ('detected', 'reinforced', 'weakened', 'broken');

CREATE TABLE IF NOT EXISTS mirrorx_reflection_loops (
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  loop_id UUID NOT NULL REFERENCES mirrorx_loops(id) ON DELETE CASCADE,
  status loop_link_status NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  PRIMARY KEY (reflection_id, loop_id)
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_reflection_loops_reflection ON mirrorx_reflection_loops(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_reflection_loops_loop ON mirrorx_reflection_loops(loop_id);

COMMENT ON TABLE mirrorx_reflection_loops IS 'Links reflections to loops they detect/reinforce/weaken/break';

-- -----------------------------------------------------------------------------
-- mirrorx_reflection_beliefs (reflection ↔ belief links)
-- -----------------------------------------------------------------------------
CREATE TYPE belief_link_status AS ENUM ('stated', 'questioned', 'softened', 'reframed', 'rejected');

CREATE TABLE IF NOT EXISTS mirrorx_reflection_beliefs (
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  belief_id UUID NOT NULL REFERENCES mirrorx_beliefs(id) ON DELETE CASCADE,
  status belief_link_status NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  PRIMARY KEY (reflection_id, belief_id)
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_reflection_beliefs_reflection ON mirrorx_reflection_beliefs(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_reflection_beliefs_belief ON mirrorx_reflection_beliefs(belief_id);

COMMENT ON TABLE mirrorx_reflection_beliefs IS 'Links reflections to beliefs they state/question/soften/reframe/reject';

-- =============================================================================
-- IDENTITY SNAPSHOT: THE "NOW" STATE PER USER
-- =============================================================================

CREATE TABLE IF NOT EXISTS mirrorx_identity_snapshots_v2 (
  user_id UUID PRIMARY KEY REFERENCES mirrorx_users(id) ON DELETE CASCADE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- quick read fields
  dominant_tension_id UUID REFERENCES mirrorx_tensions(id),
  dominant_loop_id UUID REFERENCES mirrorx_loops(id),

  current_big_question TEXT,
  emotional_baseline JSONB,
  oscillation_pattern JSONB,

  stats JSONB,

  -- optional denormalized graph summary
  graph_state JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_identity_snapshots_v2_updated ON mirrorx_identity_snapshots_v2(updated_at DESC);

COMMENT ON TABLE mirrorx_identity_snapshots_v2 IS 'Current identity state per user - rebuilt after each reflection';

-- =============================================================================
-- HELPER VIEWS
-- =============================================================================

-- Active tensions per user
CREATE OR REPLACE VIEW mirrorx_active_tensions AS
SELECT
  user_id,
  label,
  type,
  pole_a,
  pole_b,
  strength,
  updated_at
FROM mirrorx_tensions
WHERE resolved_at IS NULL
ORDER BY strength DESC;

-- Active loops per user
CREATE OR REPLACE VIEW mirrorx_active_loops AS
SELECT
  user_id,
  name,
  occurrence_count,
  last_detected_at,
  (NOW() - last_detected_at) AS days_since_last
FROM mirrorx_loops
WHERE active = TRUE
ORDER BY occurrence_count DESC;

-- Recent reflections with emotion
CREATE OR REPLACE VIEW mirrorx_recent_reflections_with_emotion AS
SELECT
  r.id,
  r.user_id,
  r.input_text,
  r.mirrorback_text,
  r.created_at,
  e.primary_emotion,
  e.valence,
  e.intensity,
  t.tone,
  t.intensity AS tone_intensity,
  t.focus AS tone_focus
FROM mirrorx_reflections r
LEFT JOIN mirrorx_emotion_snapshots e ON e.reflection_id = r.id
LEFT JOIN mirrorx_tone_decisions t ON t.reflection_id = r.id
ORDER BY r.created_at DESC;
