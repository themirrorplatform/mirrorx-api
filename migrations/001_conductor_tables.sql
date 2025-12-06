-- Migration: Add Conductor tables for identity snapshots and orchestrator bundles
-- Created: 2025-01-04
-- Description: Adds tables to support the Conductor's identity tracking and analysis storage

-- ---------------------------------------------------------------------------
-- Identity Snapshots Table
-- ---------------------------------------------------------------------------
-- Stores the evolving identity state for each user across reflections

CREATE TABLE IF NOT EXISTS mx_identity_snapshots (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES mx_users(id) ON DELETE CASCADE,

  -- Core identity patterns
  tensions TEXT[] DEFAULT ARRAY[]::TEXT[],
  paradoxes TEXT[] DEFAULT ARRAY[]::TEXT[],
  goals TEXT[] DEFAULT ARRAY[]::TEXT[],
  recurring_loops TEXT[] DEFAULT ARRAY[]::TEXT[],
  regressions TEXT[] DEFAULT ARRAY[]::TEXT[],
  last_reflections TEXT[] DEFAULT ARRAY[]::TEXT[],

  -- Current state summaries
  dominant_tension TEXT,
  big_question TEXT,
  emotional_baseline TEXT,
  oscillation_pattern TEXT,

  -- Metadata
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),

  -- Ensure one snapshot per user (we update it)
  UNIQUE(user_id)
);

CREATE INDEX IF NOT EXISTS idx_identity_snapshots_user_id
  ON mx_identity_snapshots(user_id);

CREATE INDEX IF NOT EXISTS idx_identity_snapshots_updated_at
  ON mx_identity_snapshots(updated_at DESC);

-- ---------------------------------------------------------------------------
-- Conductor Bundles Table
-- ---------------------------------------------------------------------------
-- Stores complete orchestrator analysis bundles for debugging and research

CREATE TABLE IF NOT EXISTS mx_conductor_bundles (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES mx_users(id) ON DELETE CASCADE,
  reflection_id UUID NOT NULL REFERENCES mx_reflections(id) ON DELETE CASCADE,

  -- Full orchestrator bundle stored as JSONB for flexibility
  bundle JSONB NOT NULL,

  -- Metadata
  created_at TIMESTAMP DEFAULT NOW(),

  UNIQUE(reflection_id)
);

CREATE INDEX IF NOT EXISTS idx_conductor_bundles_user_id
  ON mx_conductor_bundles(user_id);

CREATE INDEX IF NOT EXISTS idx_conductor_bundles_reflection_id
  ON mx_conductor_bundles(reflection_id);

CREATE INDEX IF NOT EXISTS idx_conductor_bundles_created_at
  ON mx_conductor_bundles(created_at DESC);

-- Optional: GIN index on bundle JSONB for faster queries on specific fields
CREATE INDEX IF NOT EXISTS idx_conductor_bundles_bundle_gin
  ON mx_conductor_bundles USING GIN (bundle);

-- ---------------------------------------------------------------------------
-- Comments for documentation
-- ---------------------------------------------------------------------------

COMMENT ON TABLE mx_identity_snapshots IS
  'Stores evolving identity state (tensions, paradoxes, loops) for each user';

COMMENT ON COLUMN mx_identity_snapshots.tensions IS
  'Named tensions (e.g., "control vs surrender")';

COMMENT ON COLUMN mx_identity_snapshots.paradoxes IS
  'Coexisting contradictions that are productive to hold';

COMMENT ON COLUMN mx_identity_snapshots.recurring_loops IS
  'Patterns that keep returning across reflections';

COMMENT ON COLUMN mx_identity_snapshots.dominant_tension IS
  'Currently most active tension';

COMMENT ON COLUMN mx_identity_snapshots.big_question IS
  'Current overarching question the user is wrestling with';

COMMENT ON TABLE mx_conductor_bundles IS
  'Stores complete analysis bundles from the Conductor for debugging and research';

COMMENT ON COLUMN mx_conductor_bundles.bundle IS
  'Full OrchestratorBundle with emotion, semantic, logic, grounding, and tone data';
