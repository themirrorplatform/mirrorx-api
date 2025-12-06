-- Migration: True Graph Layer for MirrorX Identity System
-- Created: 2025-01-04
-- Description: Add graph nodes and edges with weights, emotional intensity, and time decay

-- =============================================================================
-- GRAPH NODE TYPES
-- =============================================================================

CREATE TYPE graph_node_type AS ENUM (
  'reflection',      -- A specific reflection/interaction
  'tension',         -- A named tension or paradox
  'loop',            -- A recurring pattern
  'belief',          -- A stated/implied belief
  'theme',           -- A semantic theme/topic
  'paradox',         -- A synthetic paradox cluster
  'contradiction'    -- A detected contradiction
);

COMMENT ON TYPE graph_node_type IS 'Types of nodes in the identity graph';

-- =============================================================================
-- GRAPH EDGE TYPES
-- =============================================================================

CREATE TYPE graph_edge_type AS ENUM (
  'reflection_touches_tension',     -- Reflection mentions/touches a tension
  'reflection_expresses_belief',    -- Reflection states/implies a belief
  'reflection_activates_loop',      -- Reflection triggers a recurring loop
  'reflection_in_theme',            -- Reflection is about a theme/topic
  'tension_relates_to_loop',        -- A tension is connected to a loop
  'tension_anchors_belief',         -- A tension is grounded in a belief
  'paradox_between_beliefs',        -- Two beliefs form a paradox
  'contradiction_between_beliefs',  -- Two beliefs contradict
  'loop_reinforces_tension',        -- A loop strengthens a tension
  'belief_supports_belief'          -- One belief supports another
);

COMMENT ON TYPE graph_edge_type IS 'Types of relationships/edges in the identity graph';

-- =============================================================================
-- GRAPH NODES TABLE
-- =============================================================================

CREATE TABLE IF NOT EXISTS mirrorx_graph_nodes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  user_id UUID NOT NULL REFERENCES mirrorx_users(id) ON DELETE CASCADE,

  -- Node type and reference
  type graph_node_type NOT NULL,
  ref_id UUID,  -- Points to mirrorx_reflections/tensions/loops/beliefs (NULL for synthetic nodes like themes)
  label TEXT NOT NULL,  -- Human-readable label ("Reflection #24", "control vs surrender", etc.)

  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),  -- Last time this node was activated

  -- Weights
  base_weight NUMERIC NOT NULL DEFAULT 0.5 CHECK (base_weight >= 0 AND base_weight <= 1),
  effective_weight NUMERIC NOT NULL DEFAULT 0.5 CHECK (effective_weight >= 0 AND effective_weight <= 1),

  -- Emotional intensity (for reflections, from Hume)
  emotional_intensity NUMERIC CHECK (emotional_intensity >= 0 AND emotional_intensity <= 1),
  emotional_valence NUMERIC CHECK (emotional_valence >= -1 AND emotional_valence <= 1),

  -- Extra data (arbitrary JSON payload)
  data JSONB NOT NULL DEFAULT '{}'::JSONB
);

-- Indexes for efficient querying
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_user_id ON mirrorx_graph_nodes(user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_type ON mirrorx_graph_nodes(type);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_ref_id ON mirrorx_graph_nodes(ref_id) WHERE ref_id IS NOT NULL;
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_effective_weight ON mirrorx_graph_nodes(effective_weight DESC);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_last_seen ON mirrorx_graph_nodes(last_seen_at DESC);

-- Unique constraints for different node types
CREATE UNIQUE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_reflection_unique
  ON mirrorx_graph_nodes(user_id, ref_id) WHERE type = 'reflection';

CREATE UNIQUE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_tension_unique
  ON mirrorx_graph_nodes(user_id, ref_id) WHERE type = 'tension';

CREATE UNIQUE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_loop_unique
  ON mirrorx_graph_nodes(user_id, ref_id) WHERE type = 'loop';

CREATE UNIQUE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_belief_unique
  ON mirrorx_graph_nodes(user_id, ref_id) WHERE type = 'belief';

CREATE UNIQUE INDEX IF NOT EXISTS idx_mirrorx_graph_nodes_theme_unique
  ON mirrorx_graph_nodes(user_id, label) WHERE type = 'theme';

COMMENT ON TABLE mirrorx_graph_nodes IS 'Graph nodes representing reflections, tensions, loops, beliefs, and themes';
COMMENT ON COLUMN mirrorx_graph_nodes.type IS 'Type of node in the graph';
COMMENT ON COLUMN mirrorx_graph_nodes.ref_id IS 'Foreign key to the actual entity (reflection/tension/loop/belief)';
COMMENT ON COLUMN mirrorx_graph_nodes.base_weight IS 'Base importance before time decay (0-1)';
COMMENT ON COLUMN mirrorx_graph_nodes.effective_weight IS 'Cached weight after time decay (0-1)';
COMMENT ON COLUMN mirrorx_graph_nodes.emotional_intensity IS 'Emotional intensity from Hume (for reflection nodes)';
COMMENT ON COLUMN mirrorx_graph_nodes.last_seen_at IS 'Last time this node was activated in a reflection';

-- =============================================================================
-- GRAPH EDGES TABLE
-- =============================================================================

CREATE TABLE IF NOT EXISTS mirrorx_graph_edges (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  user_id UUID NOT NULL REFERENCES mirrorx_users(id) ON DELETE CASCADE,

  -- Edge definition
  source_node_id UUID NOT NULL REFERENCES mirrorx_graph_nodes(id) ON DELETE CASCADE,
  target_node_id UUID NOT NULL REFERENCES mirrorx_graph_nodes(id) ON DELETE CASCADE,
  type graph_edge_type NOT NULL,

  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),  -- Last time this connection was activated

  -- Weights
  base_weight NUMERIC NOT NULL DEFAULT 0.5 CHECK (base_weight >= 0 AND base_weight <= 1),
  effective_weight NUMERIC NOT NULL DEFAULT 0.5 CHECK (effective_weight >= 0 AND effective_weight <= 1),

  -- Extra data about the relationship (e.g., role=intensified/softened)
  data JSONB NOT NULL DEFAULT '{}'::JSONB
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_edges_user_id ON mirrorx_graph_edges(user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_edges_source ON mirrorx_graph_edges(source_node_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_edges_target ON mirrorx_graph_edges(target_node_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_edges_type ON mirrorx_graph_edges(type);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_edges_effective_weight ON mirrorx_graph_edges(effective_weight DESC);
CREATE INDEX IF NOT EXISTS idx_mirrorx_graph_edges_last_seen ON mirrorx_graph_edges(last_seen_at DESC);

-- Unique constraint to avoid duplicate edges of the same type
CREATE UNIQUE INDEX IF NOT EXISTS idx_mirrorx_graph_edges_unique
  ON mirrorx_graph_edges(user_id, source_node_id, target_node_id, type);

COMMENT ON TABLE mirrorx_graph_edges IS 'Graph edges representing relationships between nodes with weights and time decay';
COMMENT ON COLUMN mirrorx_graph_edges.type IS 'Type of relationship/edge';
COMMENT ON COLUMN mirrorx_graph_edges.base_weight IS 'Base strength before time decay (0-1)';
COMMENT ON COLUMN mirrorx_graph_edges.effective_weight IS 'Cached strength after time decay (0-1)';
COMMENT ON COLUMN mirrorx_graph_edges.last_seen_at IS 'Last time this relationship was activated';

-- =============================================================================
-- TIME DECAY FUNCTION
-- =============================================================================

CREATE OR REPLACE FUNCTION calculate_time_decay(
  p_base_weight NUMERIC,
  p_last_seen_at TIMESTAMPTZ,
  p_decay_lambda NUMERIC DEFAULT 0.05
)
RETURNS NUMERIC
LANGUAGE plpgsql
IMMUTABLE
AS $$
DECLARE
  v_age_days NUMERIC;
  v_decay_factor NUMERIC;
  v_effective_weight NUMERIC;
BEGIN
  -- Calculate age in days
  v_age_days := EXTRACT(EPOCH FROM (NOW() - p_last_seen_at)) / 86400.0;

  -- Calculate exponential decay: decay = exp(-λ * age_days)
  v_decay_factor := EXP(-p_decay_lambda * v_age_days);

  -- Apply decay to base weight
  v_effective_weight := p_base_weight * v_decay_factor;

  -- Clamp to [0, 1]
  v_effective_weight := LEAST(GREATEST(v_effective_weight, 0.0), 1.0);

  RETURN v_effective_weight;
END;
$$;

COMMENT ON FUNCTION calculate_time_decay IS 'Calculate time-decayed weight using exponential decay: weight * exp(-λ * age_days)';

-- =============================================================================
-- UPDATE NODE WEIGHT
-- =============================================================================

CREATE OR REPLACE FUNCTION update_node_weight(
  p_node_id UUID,
  p_emotional_boost NUMERIC DEFAULT 0.0
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_current_base NUMERIC;
  v_new_base NUMERIC;
  v_effective NUMERIC;
BEGIN
  -- Get current base weight
  SELECT base_weight INTO v_current_base
  FROM mirrorx_graph_nodes
  WHERE id = p_node_id;

  -- Boost base weight (capped at 1.0)
  v_new_base := LEAST(v_current_base + p_emotional_boost, 1.0);

  -- Calculate effective weight with time decay
  v_effective := calculate_time_decay(v_new_base, NOW(), 0.05);

  -- Update node
  UPDATE mirrorx_graph_nodes
  SET
    base_weight = v_new_base,
    effective_weight = v_effective,
    last_seen_at = NOW(),
    updated_at = NOW()
  WHERE id = p_node_id;
END;
$$;

COMMENT ON FUNCTION update_node_weight IS 'Update a node''s weight with emotional boost and recalculate effective weight with decay';

-- =============================================================================
-- UPDATE EDGE WEIGHT
-- =============================================================================

CREATE OR REPLACE FUNCTION update_edge_weight(
  p_edge_id UUID,
  p_emotional_boost NUMERIC DEFAULT 0.0
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_current_base NUMERIC;
  v_new_base NUMERIC;
  v_effective NUMERIC;
BEGIN
  -- Get current base weight
  SELECT base_weight INTO v_current_base
  FROM mirrorx_graph_edges
  WHERE id = p_edge_id;

  -- Boost base weight (capped at 1.0)
  v_new_base := LEAST(v_current_base + p_emotional_boost, 1.0);

  -- Calculate effective weight with time decay
  v_effective := calculate_time_decay(v_new_base, NOW(), 0.05);

  -- Update edge
  UPDATE mirrorx_graph_edges
  SET
    base_weight = v_new_base,
    effective_weight = v_effective,
    last_seen_at = NOW(),
    updated_at = NOW()
  WHERE id = p_edge_id;
END;
$$;

COMMENT ON FUNCTION update_edge_weight IS 'Update an edge''s weight with emotional boost and recalculate effective weight with decay';

-- =============================================================================
-- RECALCULATE ALL EFFECTIVE WEIGHTS (PERIODIC JOB)
-- =============================================================================

CREATE OR REPLACE FUNCTION recalculate_all_graph_weights(
  p_user_id UUID DEFAULT NULL,
  p_decay_lambda NUMERIC DEFAULT 0.05
)
RETURNS TABLE(
  nodes_updated BIGINT,
  edges_updated BIGINT
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_nodes_updated BIGINT;
  v_edges_updated BIGINT;
BEGIN
  -- Update all nodes (or just for one user)
  UPDATE mirrorx_graph_nodes
  SET
    effective_weight = calculate_time_decay(base_weight, last_seen_at, p_decay_lambda),
    updated_at = NOW()
  WHERE p_user_id IS NULL OR user_id = p_user_id;

  GET DIAGNOSTICS v_nodes_updated = ROW_COUNT;

  -- Update all edges (or just for one user)
  UPDATE mirrorx_graph_edges
  SET
    effective_weight = calculate_time_decay(base_weight, last_seen_at, p_decay_lambda),
    updated_at = NOW()
  WHERE p_user_id IS NULL OR user_id = p_user_id;

  GET DIAGNOSTICS v_edges_updated = ROW_COUNT;

  RETURN QUERY SELECT v_nodes_updated, v_edges_updated;
END;
$$;

COMMENT ON FUNCTION recalculate_all_graph_weights IS 'Recalculate effective weights for all nodes and edges (use in periodic job for time decay)';

-- =============================================================================
-- UPSERT GRAPH NODE
-- =============================================================================

CREATE OR REPLACE FUNCTION upsert_graph_node(
  p_user_id UUID,
  p_type graph_node_type,
  p_ref_id UUID,
  p_label TEXT,
  p_emotional_intensity NUMERIC DEFAULT NULL,
  p_emotional_valence NUMERIC DEFAULT NULL,
  p_base_weight NUMERIC DEFAULT 0.5,
  p_data JSONB DEFAULT '{}'::JSONB
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
  v_node_id UUID;
  v_emotional_boost NUMERIC;
  v_effective_weight NUMERIC;
BEGIN
  -- Calculate emotional boost (if emotional data provided)
  IF p_emotional_intensity IS NOT NULL AND p_emotional_valence IS NOT NULL THEN
    -- emotional_boost = 0.5 * intensity + 0.5 * abs(valence)
    v_emotional_boost := 0.5 * p_emotional_intensity + 0.5 * ABS(p_emotional_valence);
  ELSE
    v_emotional_boost := 0.0;
  END IF;

  -- Calculate effective weight with decay
  v_effective_weight := calculate_time_decay(p_base_weight, NOW(), 0.05);

  -- Upsert node (depending on type, use different unique constraint)
  IF p_type IN ('reflection', 'tension', 'loop', 'belief') THEN
    -- Node with ref_id
    INSERT INTO mirrorx_graph_nodes (
      user_id, type, ref_id, label,
      base_weight, effective_weight,
      emotional_intensity, emotional_valence,
      last_seen_at, data
    )
    VALUES (
      p_user_id, p_type, p_ref_id, p_label,
      p_base_weight + v_emotional_boost,
      v_effective_weight,
      p_emotional_intensity, p_emotional_valence,
      NOW(), p_data
    )
    ON CONFLICT (user_id, ref_id) WHERE type = p_type
    DO UPDATE SET
      base_weight = LEAST(mirrorx_graph_nodes.base_weight + (0.2 * v_emotional_boost), 1.0),
      effective_weight = calculate_time_decay(
        LEAST(mirrorx_graph_nodes.base_weight + (0.2 * v_emotional_boost), 1.0),
        NOW(),
        0.05
      ),
      last_seen_at = NOW(),
      updated_at = NOW(),
      data = p_data
    RETURNING id INTO v_node_id;

  ELSIF p_type = 'theme' THEN
    -- Theme node (no ref_id, unique by label)
    INSERT INTO mirrorx_graph_nodes (
      user_id, type, label,
      base_weight, effective_weight,
      last_seen_at, data
    )
    VALUES (
      p_user_id, p_type, p_label,
      p_base_weight + v_emotional_boost,
      v_effective_weight,
      NOW(), p_data
    )
    ON CONFLICT (user_id, label) WHERE type = 'theme'
    DO UPDATE SET
      base_weight = LEAST(mirrorx_graph_nodes.base_weight + (0.1 * v_emotional_boost), 1.0),
      effective_weight = calculate_time_decay(
        LEAST(mirrorx_graph_nodes.base_weight + (0.1 * v_emotional_boost), 1.0),
        NOW(),
        0.05
      ),
      last_seen_at = NOW(),
      updated_at = NOW()
    RETURNING id INTO v_node_id;

  ELSE
    -- Synthetic nodes (paradox, contradiction) - just insert
    INSERT INTO mirrorx_graph_nodes (
      user_id, type, label,
      base_weight, effective_weight,
      last_seen_at, data
    )
    VALUES (
      p_user_id, p_type, p_label,
      p_base_weight,
      v_effective_weight,
      NOW(), p_data
    )
    RETURNING id INTO v_node_id;
  END IF;

  RETURN v_node_id;
END;
$$;

COMMENT ON FUNCTION upsert_graph_node IS 'Insert or update a graph node with emotional boost and time decay';

-- =============================================================================
-- UPSERT GRAPH EDGE
-- =============================================================================

CREATE OR REPLACE FUNCTION upsert_graph_edge(
  p_user_id UUID,
  p_source_node_id UUID,
  p_target_node_id UUID,
  p_type graph_edge_type,
  p_base_weight NUMERIC DEFAULT 0.5,
  p_emotional_boost NUMERIC DEFAULT 0.0,
  p_data JSONB DEFAULT '{}'::JSONB
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
  v_edge_id UUID;
  v_effective_weight NUMERIC;
BEGIN
  -- Calculate effective weight with decay
  v_effective_weight := calculate_time_decay(p_base_weight, NOW(), 0.05);

  -- Upsert edge
  INSERT INTO mirrorx_graph_edges (
    user_id, source_node_id, target_node_id, type,
    base_weight, effective_weight,
    last_seen_at, data
  )
  VALUES (
    p_user_id, p_source_node_id, p_target_node_id, p_type,
    p_base_weight + p_emotional_boost,
    v_effective_weight,
    NOW(), p_data
  )
  ON CONFLICT (user_id, source_node_id, target_node_id, type)
  DO UPDATE SET
    base_weight = LEAST(mirrorx_graph_edges.base_weight + (0.2 * p_emotional_boost), 1.0),
    effective_weight = calculate_time_decay(
      LEAST(mirrorx_graph_edges.base_weight + (0.2 * p_emotional_boost), 1.0),
      NOW(),
      0.05
    ),
    last_seen_at = NOW(),
    updated_at = NOW(),
    data = p_data
  RETURNING id INTO v_edge_id;

  RETURN v_edge_id;
END;
$$;

COMMENT ON FUNCTION upsert_graph_edge IS 'Insert or update a graph edge with emotional boost and time decay';

-- =============================================================================
-- HELPER VIEWS
-- =============================================================================

-- View: Top nodes by effective weight
CREATE OR REPLACE VIEW mirrorx_graph_top_nodes AS
SELECT
  user_id,
  type,
  label,
  base_weight,
  effective_weight,
  emotional_intensity,
  last_seen_at,
  EXTRACT(EPOCH FROM (NOW() - last_seen_at)) / 86400.0 AS age_days
FROM mirrorx_graph_nodes
ORDER BY effective_weight DESC;

COMMENT ON VIEW mirrorx_graph_top_nodes IS 'Top nodes by effective weight (after time decay)';

-- View: Top edges by effective weight
CREATE OR REPLACE VIEW mirrorx_graph_top_edges AS
SELECT
  e.user_id,
  e.type,
  sn.label AS source_label,
  tn.label AS target_label,
  e.base_weight,
  e.effective_weight,
  e.last_seen_at,
  EXTRACT(EPOCH FROM (NOW() - e.last_seen_at)) / 86400.0 AS age_days
FROM mirrorx_graph_edges e
JOIN mirrorx_graph_nodes sn ON sn.id = e.source_node_id
JOIN mirrorx_graph_nodes tn ON tn.id = e.target_node_id
ORDER BY e.effective_weight DESC;

COMMENT ON VIEW mirrorx_graph_top_edges IS 'Top edges by effective weight (after time decay)';

-- View: Graph summary per user
CREATE OR REPLACE VIEW mirrorx_graph_summary AS
SELECT
  user_id,
  COUNT(*) FILTER (WHERE type = 'reflection') AS reflection_nodes,
  COUNT(*) FILTER (WHERE type = 'tension') AS tension_nodes,
  COUNT(*) FILTER (WHERE type = 'loop') AS loop_nodes,
  COUNT(*) FILTER (WHERE type = 'belief') AS belief_nodes,
  COUNT(*) FILTER (WHERE type = 'theme') AS theme_nodes,
  AVG(effective_weight) AS avg_effective_weight,
  MAX(effective_weight) AS max_effective_weight
FROM mirrorx_graph_nodes
GROUP BY user_id;

COMMENT ON VIEW mirrorx_graph_summary IS 'Summary statistics of graph nodes per user';
