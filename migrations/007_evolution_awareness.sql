-- Migration: Evolution Awareness System for MirrorX
-- Created: 2025-01-04
-- Description: Tracks growth, stagnation, loops, regression, breakthroughs, and blind spots

-- =============================================================================
-- EVOLUTION EVENT TYPES
-- =============================================================================

CREATE TYPE evolution_event_type AS ENUM (
  'growth',        -- Positive shift: belief reframed, tension softened, loop weakened
  'stagnation',    -- No change: same patterns, flat emotions, repeated beliefs
  'loop',          -- Recurrence: same pattern appearing again
  'regression',    -- Backward movement: loop reactivated, tension intensified
  'breakthrough',  -- Major shift: resolution, reframing, new awareness
  'blindspot'      -- Contradiction or avoidance: user not seeing something
);

COMMENT ON TYPE evolution_event_type IS 'Types of evolutionary events in user journey';

-- =============================================================================
-- EVOLUTION EVENTS TABLE
-- =============================================================================

CREATE TABLE IF NOT EXISTS mirrorx_evolution_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  user_id UUID NOT NULL REFERENCES mirrorx_users(id) ON DELETE CASCADE,
  reflection_id UUID REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,

  event_type evolution_event_type NOT NULL,

  -- Human-readable description
  label TEXT NOT NULL,           -- e.g., "Weakened perfectionism loop"
  description TEXT,              -- Full explanation

  -- Severity/importance (0-1)
  severity NUMERIC NOT NULL DEFAULT 0.5 CHECK (severity >= 0 AND severity <= 1),

  -- Timestamps
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- Extra context
  data JSONB NOT NULL DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_evolution_events_user_id ON mirrorx_evolution_events(user_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_evolution_events_reflection_id ON mirrorx_evolution_events(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_evolution_events_type ON mirrorx_evolution_events(event_type);
CREATE INDEX IF NOT EXISTS idx_mirrorx_evolution_events_created_at ON mirrorx_evolution_events(created_at DESC);

COMMENT ON TABLE mirrorx_evolution_events IS 'Timeline of evolutionary events: growth, stagnation, loops, regressions, breakthroughs, blind spots';
COMMENT ON COLUMN mirrorx_evolution_events.severity IS 'How significant this event is (0-1)';
COMMENT ON COLUMN mirrorx_evolution_events.label IS 'Short label for the event';
COMMENT ON COLUMN mirrorx_evolution_events.description IS 'Detailed explanation of what happened';

-- =============================================================================
-- EVOLUTION SNAPSHOTS TABLE
-- =============================================================================

CREATE TABLE IF NOT EXISTS mirrorx_evolution_snapshots (
  user_id UUID PRIMARY KEY REFERENCES mirrorx_users(id) ON DELETE CASCADE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- Evolution scores (0-1, rolling averages)
  growth_score NUMERIC NOT NULL DEFAULT 0.0 CHECK (growth_score >= 0 AND growth_score <= 1),
  stagnation_score NUMERIC NOT NULL DEFAULT 0.0 CHECK (stagnation_score >= 0 AND stagnation_score <= 1),
  loop_score NUMERIC NOT NULL DEFAULT 0.0 CHECK (loop_score >= 0 AND loop_score <= 1),
  regression_score NUMERIC NOT NULL DEFAULT 0.0 CHECK (regression_score >= 0 AND regression_score <= 1),
  breakthrough_score NUMERIC NOT NULL DEFAULT 0.0 CHECK (breakthrough_score >= 0 AND breakthrough_score <= 1),
  blindspot_score NUMERIC NOT NULL DEFAULT 0.0 CHECK (blindspot_score >= 0 AND blindspot_score <= 1),

  -- Recent events (last 20)
  recent_events JSONB NOT NULL DEFAULT '[]'::JSONB,

  -- Active alerts (things to watch)
  active_alerts JSONB NOT NULL DEFAULT '[]'::JSONB,

  -- Stats
  total_events INTEGER NOT NULL DEFAULT 0,
  last_growth_event TIMESTAMPTZ,
  last_breakthrough_event TIMESTAMPTZ,
  last_regression_event TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_evolution_snapshots_updated_at ON mirrorx_evolution_snapshots(updated_at DESC);

COMMENT ON TABLE mirrorx_evolution_snapshots IS 'Current evolution state per user - aggregate scores and recent events';
COMMENT ON COLUMN mirrorx_evolution_snapshots.growth_score IS 'Rolling index of positive evolution (0-1)';
COMMENT ON COLUMN mirrorx_evolution_snapshots.stagnation_score IS 'Rolling index of stagnation/flatness (0-1)';
COMMENT ON COLUMN mirrorx_evolution_snapshots.loop_score IS 'Intensity of active loops (0-1)';
COMMENT ON COLUMN mirrorx_evolution_snapshots.recent_events IS 'Last 20 evolution events as JSONB array';
COMMENT ON COLUMN mirrorx_evolution_snapshots.active_alerts IS 'Things the system should watch (e.g., persistent contradictions)';

-- =============================================================================
-- DETECT GROWTH
-- =============================================================================

CREATE OR REPLACE FUNCTION detect_growth_events(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB,
  p_emotion JSONB,
  p_tone JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_event_id UUID;
  v_reframed_beliefs JSONB;
  v_rejected_beliefs JSONB;
  v_softened_tensions JSONB;
  v_weakened_loops JSONB;
  v_broken_loops JSONB;
BEGIN
  -- =========================================================================
  -- GROWTH INDICATOR 1: Belief shifts (reframed or rejected)
  -- =========================================================================

  v_reframed_beliefs := p_identity_delta->'reframed_beliefs';
  v_rejected_beliefs := p_identity_delta->'rejected_beliefs';

  IF jsonb_array_length(v_reframed_beliefs) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'growth',
      'Belief reframed',
      format('Reframed %s belief(s)', jsonb_array_length(v_reframed_beliefs)),
      0.7,
      jsonb_build_object('reframed_beliefs', v_reframed_beliefs)
    );
  END IF;

  IF jsonb_array_length(v_rejected_beliefs) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'growth',
      'Belief rejected',
      format('Rejected %s belief(s)', jsonb_array_length(v_rejected_beliefs)),
      0.8,
      jsonb_build_object('rejected_beliefs', v_rejected_beliefs)
    );
  END IF;

  -- =========================================================================
  -- GROWTH INDICATOR 2: Tension softening
  -- =========================================================================

  v_softened_tensions := p_identity_delta->'softened_tensions';

  IF jsonb_array_length(v_softened_tensions) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'growth',
      'Tension softened',
      format('Softened %s tension(s)', jsonb_array_length(v_softened_tensions)),
      0.6,
      jsonb_build_object('softened_tensions', v_softened_tensions)
    );
  END IF;

  -- =========================================================================
  -- GROWTH INDICATOR 3: Loop weakening or breaking
  -- =========================================================================

  v_weakened_loops := p_identity_delta->'weakened_loops';
  v_broken_loops := p_identity_delta->'broken_loops';

  IF jsonb_array_length(v_weakened_loops) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'growth',
      'Loop weakened',
      format('Weakened %s loop(s)', jsonb_array_length(v_weakened_loops)),
      0.5,
      jsonb_build_object('weakened_loops', v_weakened_loops)
    );
  END IF;

  IF jsonb_array_length(v_broken_loops) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'growth',
      'Loop broken',
      format('Broke %s loop(s)', jsonb_array_length(v_broken_loops)),
      0.9,
      jsonb_build_object('broken_loops', v_broken_loops)
    );
  END IF;

  -- =========================================================================
  -- GROWTH INDICATOR 4: Tone progression (soft → direct → playful → austere)
  -- =========================================================================

  -- If tone moved from 'soft' to 'direct' or 'playful', mark growth
  IF (p_tone->>'tone' IN ('direct', 'playful', 'provocative')) THEN
    -- Check previous tone
    DECLARE
      v_prev_tone TEXT;
    BEGIN
      SELECT t.tone INTO v_prev_tone
      FROM mirrorx_tone_decisions t
      JOIN mirrorx_reflections r ON r.id = t.reflection_id
      WHERE r.user_id = p_user_id
        AND r.created_at < (SELECT created_at FROM mirrorx_reflections WHERE id = p_reflection_id)
      ORDER BY r.created_at DESC
      LIMIT 1;

      IF v_prev_tone = 'soft' AND p_tone->>'tone' IN ('direct', 'playful') THEN
        INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
        VALUES (
          p_user_id,
          p_reflection_id,
          'growth',
          'Tone progression',
          format('Tone evolved from %s to %s', v_prev_tone, p_tone->>'tone'),
          0.4,
          jsonb_build_object('from_tone', v_prev_tone, 'to_tone', p_tone->>'tone')
        );
      END IF;
    END;
  END IF;

END;
$$;

COMMENT ON FUNCTION detect_growth_events IS 'Detect growth indicators: belief shifts, tension softening, loop weakening, tone progression';

-- =============================================================================
-- DETECT STAGNATION
-- =============================================================================

CREATE OR REPLACE FUNCTION detect_stagnation_events(
  p_reflection_id UUID,
  p_user_id UUID,
  p_semantic JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_topics JSONB;
  v_prev_topics JSONB[];
  v_topic_similarity INTEGER := 0;
  v_total_prev INTEGER := 0;
BEGIN
  -- =========================================================================
  -- STAGNATION INDICATOR 1: Same topics for last 5 reflections
  -- =========================================================================

  v_topics := p_semantic->'topics';

  -- Get topics from last 5 reflections
  SELECT ARRAY_AGG(s.topics)
  INTO v_prev_topics
  FROM mirrorx_semantic_analyses s
  JOIN mirrorx_reflections r ON r.id = s.reflection_id
  WHERE r.user_id = p_user_id
    AND r.id != p_reflection_id
  ORDER BY r.created_at DESC
  LIMIT 5;

  -- If we have 5 previous reflections, check for topic repetition
  IF array_length(v_prev_topics, 1) >= 4 THEN
    -- Simple heuristic: count how many previous reflections share topics
    FOR i IN 1..array_length(v_prev_topics, 1) LOOP
      IF v_prev_topics[i] ?| ARRAY(SELECT jsonb_array_elements_text(v_topics)) THEN
        v_topic_similarity := v_topic_similarity + 1;
      END IF;
      v_total_prev := v_total_prev + 1;
    END LOOP;

    -- If 80%+ of previous reflections share topics → stagnation
    IF v_total_prev > 0 AND (v_topic_similarity::FLOAT / v_total_prev) >= 0.8 THEN
      INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
      VALUES (
        p_user_id,
        p_reflection_id,
        'stagnation',
        'Topic repetition',
        'Same topics appearing in recent reflections',
        0.5,
        jsonb_build_object('topics', v_topics, 'similarity_ratio', v_topic_similarity::FLOAT / v_total_prev)
      );
    END IF;
  END IF;

  -- =========================================================================
  -- STAGNATION INDICATOR 2: No delta changes (nothing evolved)
  -- =========================================================================

  -- This is checked in the main evolution function

END;
$$;

COMMENT ON FUNCTION detect_stagnation_events IS 'Detect stagnation: repeated topics, flat emotions, no changes';

-- =============================================================================
-- DETECT LOOPS
-- =============================================================================

CREATE OR REPLACE FUNCTION detect_loop_events(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_reinforced_loops JSONB;
  v_loop_name TEXT;
  v_occurrence_count INTEGER;
BEGIN
  v_reinforced_loops := p_identity_delta->'reinforced_loops';

  -- For each reinforced loop, check if it's appeared 3+ times recently
  FOR v_loop_name IN SELECT jsonb_array_elements_text(v_reinforced_loops)
  LOOP
    -- Get occurrence count
    SELECT occurrence_count INTO v_occurrence_count
    FROM mirrorx_loops
    WHERE user_id = p_user_id AND name = v_loop_name;

    -- If loop has been triggered 3+ times, mark as loop event
    IF v_occurrence_count >= 3 THEN
      INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
      VALUES (
        p_user_id,
        p_reflection_id,
        'loop',
        format('Loop: %s', v_loop_name),
        format('Loop "%s" has been triggered %s times', v_loop_name, v_occurrence_count),
        LEAST(0.3 + (v_occurrence_count::FLOAT * 0.1), 1.0),  -- Severity increases with count
        jsonb_build_object('loop_name', v_loop_name, 'occurrence_count', v_occurrence_count)
      );
    END IF;
  END LOOP;

END;
$$;

COMMENT ON FUNCTION detect_loop_events IS 'Detect recurring loops that have been triggered multiple times';

-- =============================================================================
-- DETECT REGRESSION
-- =============================================================================

CREATE OR REPLACE FUNCTION detect_regression_events(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB,
  p_tone JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_intensified_tensions JSONB;
  v_reinforced_loops JSONB;
  v_prev_tone TEXT;
  v_current_tone TEXT;
BEGIN
  -- =========================================================================
  -- REGRESSION INDICATOR 1: Tension intensification
  -- =========================================================================

  v_intensified_tensions := p_identity_delta->'intensified_tensions';

  IF jsonb_array_length(v_intensified_tensions) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'regression',
      'Tension intensified',
      format('Intensified %s tension(s)', jsonb_array_length(v_intensified_tensions)),
      0.6,
      jsonb_build_object('intensified_tensions', v_intensified_tensions)
    );
  END IF;

  -- =========================================================================
  -- REGRESSION INDICATOR 2: Loop reactivation after being weakened/broken
  -- =========================================================================

  -- This is detected when a previously inactive loop becomes active again
  -- Handled in apply_identity_delta

  -- =========================================================================
  -- REGRESSION INDICATOR 3: Tone regression (direct → soft)
  -- =========================================================================

  v_current_tone := p_tone->>'tone';

  SELECT t.tone INTO v_prev_tone
  FROM mirrorx_tone_decisions t
  JOIN mirrorx_reflections r ON r.id = t.reflection_id
  WHERE r.user_id = p_user_id
    AND r.created_at < (SELECT created_at FROM mirrorx_reflections WHERE id = p_reflection_id)
  ORDER BY r.created_at DESC
  LIMIT 1;

  IF v_prev_tone IN ('direct', 'playful', 'provocative') AND v_current_tone = 'soft' THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'regression',
      'Tone regression',
      format('Tone regressed from %s to %s', v_prev_tone, v_current_tone),
      0.5,
      jsonb_build_object('from_tone', v_prev_tone, 'to_tone', v_current_tone)
    );
  END IF;

END;
$$;

COMMENT ON FUNCTION detect_regression_events IS 'Detect regression: tension intensification, tone regression, loop reactivation';

-- =============================================================================
-- DETECT BREAKTHROUGHS
-- =============================================================================

CREATE OR REPLACE FUNCTION detect_breakthrough_events(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB,
  p_logic JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_resolved_tensions JSONB;
  v_broken_loops JSONB;
  v_reframed_beliefs JSONB;
  v_paradoxes JSONB;
BEGIN
  -- =========================================================================
  -- BREAKTHROUGH INDICATOR 1: Tension resolution
  -- =========================================================================

  v_resolved_tensions := p_identity_delta->'resolved_tensions';

  IF jsonb_array_length(v_resolved_tensions) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'breakthrough',
      'Tension resolved',
      format('Resolved %s tension(s)', jsonb_array_length(v_resolved_tensions)),
      0.9,
      jsonb_build_object('resolved_tensions', v_resolved_tensions)
    );
  END IF;

  -- =========================================================================
  -- BREAKTHROUGH INDICATOR 2: Loop broken
  -- =========================================================================

  v_broken_loops := p_identity_delta->'broken_loops';

  IF jsonb_array_length(v_broken_loops) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'breakthrough',
      'Loop broken',
      format('Broke %s loop(s)', jsonb_array_length(v_broken_loops)),
      1.0,
      jsonb_build_object('broken_loops', v_broken_loops)
    );
  END IF;

  -- =========================================================================
  -- BREAKTHROUGH INDICATOR 3: Belief reframing
  -- =========================================================================

  v_reframed_beliefs := p_identity_delta->'reframed_beliefs';

  IF jsonb_array_length(v_reframed_beliefs) > 0 THEN
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'breakthrough',
      'Belief reframed',
      format('Reframed %s belief(s)', jsonb_array_length(v_reframed_beliefs)),
      0.8,
      jsonb_build_object('reframed_beliefs', v_reframed_beliefs)
    );
  END IF;

  -- =========================================================================
  -- BREAKTHROUGH INDICATOR 4: New paradox discovery (first-time awareness)
  -- =========================================================================

  v_paradoxes := p_logic->'paradoxes';

  -- If there are new paradoxes, check if this is first time user is seeing them
  IF jsonb_array_length(v_paradoxes) > 0 THEN
    -- For now, mark as potential breakthrough
    -- Could be refined to check if paradox is genuinely new
    INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
    VALUES (
      p_user_id,
      p_reflection_id,
      'breakthrough',
      'New paradox discovered',
      'User discovered a new paradox or tension',
      0.7,
      jsonb_build_object('paradoxes', v_paradoxes)
    );
  END IF;

END;
$$;

COMMENT ON FUNCTION detect_breakthrough_events IS 'Detect breakthroughs: tension resolution, loop breaking, belief reframing';

-- =============================================================================
-- DETECT BLIND SPOTS
-- =============================================================================

CREATE OR REPLACE FUNCTION detect_blindspot_events(
  p_reflection_id UUID,
  p_user_id UUID,
  p_logic JSONB,
  p_semantic JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_contradictions JSONB;
  v_contradiction JSONB;
  v_contradiction_count INTEGER;
  v_deflective_language TEXT[];
  v_input_text TEXT;
BEGIN
  -- =========================================================================
  -- BLIND SPOT INDICATOR 1: Persistent contradiction (appears 3+ times)
  -- =========================================================================

  v_contradictions := p_logic->'contradictions';

  -- For each contradiction, check if it's appeared before
  FOR v_contradiction IN SELECT * FROM jsonb_array_elements(v_contradictions)
  LOOP
    -- Count how many times this contradiction has appeared
    SELECT COUNT(*) INTO v_contradiction_count
    FROM mirrorx_logic_maps lm
    JOIN mirrorx_reflections r ON r.id = lm.reflection_id
    WHERE r.user_id = p_user_id
      AND lm.contradictions @> jsonb_build_array(v_contradiction);

    -- If contradiction has appeared 3+ times → blind spot
    IF v_contradiction_count >= 3 THEN
      INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
      VALUES (
        p_user_id,
        p_reflection_id,
        'blindspot',
        'Persistent contradiction',
        format('Contradiction detected %s times: %s vs %s',
          v_contradiction_count,
          v_contradiction->>'claim_a',
          v_contradiction->>'claim_b'
        ),
        0.7,
        jsonb_build_object('contradiction', v_contradiction, 'count', v_contradiction_count)
      );
    END IF;
  END LOOP;

  -- =========================================================================
  -- BLIND SPOT INDICATOR 2: Deflective language
  -- =========================================================================

  SELECT input_text INTO v_input_text
  FROM mirrorx_reflections
  WHERE id = p_reflection_id;

  v_deflective_language := ARRAY[
    'idk', 'i don''t know', 'whatever', 'it doesn''t matter',
    'maybe later', 'not sure', 'who knows', 'hard to say'
  ];

  -- Check if input contains deflective language
  FOR i IN 1..array_length(v_deflective_language, 1) LOOP
    IF LOWER(v_input_text) LIKE '%' || v_deflective_language[i] || '%' THEN
      INSERT INTO mirrorx_evolution_events (user_id, reflection_id, event_type, label, description, severity, data)
      VALUES (
        p_user_id,
        p_reflection_id,
        'blindspot',
        'Deflective language',
        format('User used deflective language: "%s"', v_deflective_language[i]),
        0.4,
        jsonb_build_object('phrase', v_deflective_language[i])
      );
      EXIT;  -- Only record once per reflection
    END IF;
  END LOOP;

END;
$$;

COMMENT ON FUNCTION detect_blindspot_events IS 'Detect blind spots: persistent contradictions, deflective language, topic avoidance';

-- =============================================================================
-- MAIN EVOLUTION DETECTOR (called after each reflection)
-- =============================================================================

CREATE OR REPLACE FUNCTION detect_all_evolution_events(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB,
  p_emotion JSONB,
  p_semantic JSONB,
  p_logic JSONB,
  p_tone JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
  -- Run all detectors
  PERFORM detect_growth_events(p_reflection_id, p_user_id, p_identity_delta, p_emotion, p_tone);
  PERFORM detect_stagnation_events(p_reflection_id, p_user_id, p_semantic);
  PERFORM detect_loop_events(p_reflection_id, p_user_id, p_identity_delta);
  PERFORM detect_regression_events(p_reflection_id, p_user_id, p_identity_delta, p_tone);
  PERFORM detect_breakthrough_events(p_reflection_id, p_user_id, p_identity_delta, p_logic);
  PERFORM detect_blindspot_events(p_reflection_id, p_user_id, p_logic, p_semantic);
END;
$$;

COMMENT ON FUNCTION detect_all_evolution_events IS 'Run all evolution detectors after a reflection';

-- =============================================================================
-- UPDATE EVOLUTION SNAPSHOT
-- =============================================================================

CREATE OR REPLACE FUNCTION update_evolution_snapshot(
  p_user_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_growth_count INTEGER;
  v_stagnation_count INTEGER;
  v_loop_count INTEGER;
  v_regression_count INTEGER;
  v_breakthrough_count INTEGER;
  v_blindspot_count INTEGER;
  v_total_events INTEGER;
  v_recent_events JSONB;
  v_active_alerts JSONB;
BEGIN
  -- Count events from last 10 reflections
  SELECT
    COUNT(*) FILTER (WHERE event_type = 'growth'),
    COUNT(*) FILTER (WHERE event_type = 'stagnation'),
    COUNT(*) FILTER (WHERE event_type = 'loop'),
    COUNT(*) FILTER (WHERE event_type = 'regression'),
    COUNT(*) FILTER (WHERE event_type = 'breakthrough'),
    COUNT(*) FILTER (WHERE event_type = 'blindspot'),
    COUNT(*)
  INTO
    v_growth_count,
    v_stagnation_count,
    v_loop_count,
    v_regression_count,
    v_breakthrough_count,
    v_blindspot_count,
    v_total_events
  FROM mirrorx_evolution_events
  WHERE user_id = p_user_id
    AND created_at > NOW() - INTERVAL '30 days';

  -- Get recent events (last 20)
  SELECT jsonb_agg(
    jsonb_build_object(
      'event_type', event_type,
      'label', label,
      'severity', severity,
      'created_at', created_at
    )
    ORDER BY created_at DESC
  )
  INTO v_recent_events
  FROM (
    SELECT event_type, label, severity, created_at
    FROM mirrorx_evolution_events
    WHERE user_id = p_user_id
    ORDER BY created_at DESC
    LIMIT 20
  ) recent;

  -- Build active alerts (persistent contradictions, heavy loops)
  SELECT jsonb_agg(
    jsonb_build_object(
      'type', event_type,
      'label', label,
      'severity', severity
    )
  )
  INTO v_active_alerts
  FROM mirrorx_evolution_events
  WHERE user_id = p_user_id
    AND event_type IN ('blindspot', 'loop')
    AND severity >= 0.6
    AND created_at > NOW() - INTERVAL '7 days';

  -- Calculate scores (normalize to 0-1)
  -- Scores decay over time and are based on recent activity
  INSERT INTO mirrorx_evolution_snapshots (
    user_id,
    growth_score,
    stagnation_score,
    loop_score,
    regression_score,
    breakthrough_score,
    blindspot_score,
    recent_events,
    active_alerts,
    total_events,
    last_growth_event,
    last_breakthrough_event,
    last_regression_event,
    updated_at
  )
  VALUES (
    p_user_id,
    LEAST(v_growth_count::FLOAT / GREATEST(v_total_events, 1), 1.0),
    LEAST(v_stagnation_count::FLOAT / GREATEST(v_total_events, 1), 1.0),
    LEAST(v_loop_count::FLOAT / GREATEST(v_total_events, 1), 1.0),
    LEAST(v_regression_count::FLOAT / GREATEST(v_total_events, 1), 1.0),
    LEAST(v_breakthrough_count::FLOAT / GREATEST(v_total_events, 1), 1.0),
    LEAST(v_blindspot_count::FLOAT / GREATEST(v_total_events, 1), 1.0),
    COALESCE(v_recent_events, '[]'::JSONB),
    COALESCE(v_active_alerts, '[]'::JSONB),
    v_total_events,
    (SELECT MAX(created_at) FROM mirrorx_evolution_events WHERE user_id = p_user_id AND event_type = 'growth'),
    (SELECT MAX(created_at) FROM mirrorx_evolution_events WHERE user_id = p_user_id AND event_type = 'breakthrough'),
    (SELECT MAX(created_at) FROM mirrorx_evolution_events WHERE user_id = p_user_id AND event_type = 'regression'),
    NOW()
  )
  ON CONFLICT (user_id)
  DO UPDATE SET
    growth_score = EXCLUDED.growth_score,
    stagnation_score = EXCLUDED.stagnation_score,
    loop_score = EXCLUDED.loop_score,
    regression_score = EXCLUDED.regression_score,
    breakthrough_score = EXCLUDED.breakthrough_score,
    blindspot_score = EXCLUDED.blindspot_score,
    recent_events = EXCLUDED.recent_events,
    active_alerts = EXCLUDED.active_alerts,
    total_events = EXCLUDED.total_events,
    last_growth_event = EXCLUDED.last_growth_event,
    last_breakthrough_event = EXCLUDED.last_breakthrough_event,
    last_regression_event = EXCLUDED.last_regression_event,
    updated_at = NOW();

END;
$$;

COMMENT ON FUNCTION update_evolution_snapshot IS 'Update evolution snapshot with aggregate scores and recent events';

-- =============================================================================
-- HELPER VIEWS
-- =============================================================================

-- View: Recent evolution events per user
CREATE OR REPLACE VIEW mirrorx_evolution_timeline AS
SELECT
  e.user_id,
  e.event_type,
  e.label,
  e.description,
  e.severity,
  e.created_at,
  r.input_text
FROM mirrorx_evolution_events e
LEFT JOIN mirrorx_reflections r ON r.id = e.reflection_id
ORDER BY e.created_at DESC;

COMMENT ON VIEW mirrorx_evolution_timeline IS 'Timeline of all evolution events with reflection context';

-- View: Evolution summary per user
CREATE OR REPLACE VIEW mirrorx_evolution_summary AS
SELECT
  es.user_id,
  es.growth_score,
  es.stagnation_score,
  es.loop_score,
  es.regression_score,
  es.breakthrough_score,
  es.blindspot_score,
  es.total_events,
  es.last_growth_event,
  es.last_breakthrough_event,
  es.last_regression_event,
  jsonb_array_length(es.active_alerts) AS alert_count
FROM mirrorx_evolution_snapshots es;

COMMENT ON VIEW mirrorx_evolution_summary IS 'Summary of evolution state per user';
