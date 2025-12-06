-- Migration: Identity Delta Application Procedures
-- Created: 2025-01-04
-- Description: SQL procedures to apply IdentityDelta to the identity graph

-- =============================================================================
-- MAIN PROCEDURE: apply_identity_delta
-- =============================================================================

CREATE OR REPLACE FUNCTION apply_identity_delta(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_tension_id UUID;
  v_loop_id UUID;
  v_belief_id UUID;
BEGIN
  -- ==========================================================================
  -- TENSIONS
  -- ==========================================================================

  -- A. Insert new tensions
  INSERT INTO mirrorx_tensions (user_id, label, type, pole_a, pole_b, strength)
  SELECT
    p_user_id,
    (jt->>'label')::TEXT,
    COALESCE((jt->>'type')::tension_type, 'paradox'::tension_type),
    (jt->>'pole_a')::TEXT,
    (jt->>'pole_b')::TEXT,
    0.5
  FROM jsonb_array_elements(COALESCE(p_identity_delta->'new_tensions', '[]'::JSONB)) jt
  ON CONFLICT DO NOTHING;

  -- B. Intensify tensions
  UPDATE mirrorx_tensions
  SET
    strength = LEAST(strength + 0.1, 1.0),
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND resolved_at IS NULL
    AND label = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'intensified_tensions', '[]'::JSONB))
    );

  -- C. Soften tensions
  UPDATE mirrorx_tensions
  SET
    strength = GREATEST(strength - 0.1, 0.0),
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND resolved_at IS NULL
    AND label = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'softened_tensions', '[]'::JSONB))
    );

  -- D. Resolve tensions
  UPDATE mirrorx_tensions
  SET
    resolved_at = NOW(),
    strength = 0.0,
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND resolved_at IS NULL
    AND label = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'resolved_tensions', '[]'::JSONB))
    );

  -- E. Link reflection ↔ tensions
  INSERT INTO mirrorx_reflection_tensions (reflection_id, tension_id, role)
  SELECT
    p_reflection_id,
    t.id,
    CASE
      WHEN t.label = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'intensified_tensions', '[]'::JSONB)))
        THEN 'intensified'::tension_link_role
      WHEN t.label = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'softened_tensions', '[]'::JSONB)))
        THEN 'softened'::tension_link_role
      WHEN t.label = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'resolved_tensions', '[]'::JSONB)))
        THEN 'resolved'::tension_link_role
      ELSE 'touched'::tension_link_role
    END
  FROM mirrorx_tensions t
  WHERE t.user_id = p_user_id
    AND t.label = ANY(
      SELECT unnest(ARRAY(
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'new_tensions', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'intensified_tensions', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'softened_tensions', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'resolved_tensions', '[]'::JSONB) || '[]'::JSONB)
      ))
    )
  ON CONFLICT DO NOTHING;

  -- ==========================================================================
  -- LOOPS
  -- ==========================================================================

  -- A. Insert new loops
  INSERT INTO mirrorx_loops (user_id, name, occurrence_count, first_detected_at, last_detected_at)
  SELECT
    p_user_id,
    jsonb_array_elements_text(COALESCE(p_identity_delta->'new_loops', '[]'::JSONB)),
    1,
    NOW(),
    NOW()
  ON CONFLICT DO NOTHING;

  -- B. Reinforce loops
  UPDATE mirrorx_loops
  SET
    occurrence_count = occurrence_count + 1,
    last_detected_at = NOW(),
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND active = TRUE
    AND name = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'reinforced_loops', '[]'::JSONB))
    );

  -- C. Weaken loops
  UPDATE mirrorx_loops
  SET
    occurrence_count = GREATEST(occurrence_count - 1, 1),
    last_detected_at = NOW(),
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND active = TRUE
    AND name = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'weakened_loops', '[]'::JSONB))
    );

  -- D. Break loops
  UPDATE mirrorx_loops
  SET
    active = FALSE,
    last_detected_at = NOW(),
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND active = TRUE
    AND name = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'broken_loops', '[]'::JSONB))
    );

  -- E. Link reflection ↔ loops
  INSERT INTO mirrorx_reflection_loops (reflection_id, loop_id, status)
  SELECT
    p_reflection_id,
    l.id,
    CASE
      WHEN l.name = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'reinforced_loops', '[]'::JSONB)))
        THEN 'reinforced'::loop_link_status
      WHEN l.name = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'weakened_loops', '[]'::JSONB)))
        THEN 'weakened'::loop_link_status
      WHEN l.name = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'broken_loops', '[]'::JSONB)))
        THEN 'broken'::loop_link_status
      ELSE 'detected'::loop_link_status
    END
  FROM mirrorx_loops l
  WHERE l.user_id = p_user_id
    AND l.name = ANY(
      SELECT unnest(ARRAY(
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'new_loops', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'reinforced_loops', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'weakened_loops', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'broken_loops', '[]'::JSONB) || '[]'::JSONB)
      ))
    )
  ON CONFLICT DO NOTHING;

  -- ==========================================================================
  -- BELIEFS
  -- ==========================================================================

  -- A. Insert new beliefs
  INSERT INTO mirrorx_beliefs (user_id, text, status, first_seen_reflection_id, last_seen_reflection_id, importance)
  SELECT
    p_user_id,
    jsonb_array_elements_text(COALESCE(p_identity_delta->'new_beliefs', '[]'::JSONB)),
    'stated'::belief_status,
    p_reflection_id,
    p_reflection_id,
    0.5
  ON CONFLICT DO NOTHING;

  -- B. Soften beliefs
  UPDATE mirrorx_beliefs
  SET
    importance = GREATEST(importance - 0.1, 0.0),
    last_seen_reflection_id = p_reflection_id,
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND status NOT IN ('shifted', 'rejected')
    AND text = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'softened_beliefs', '[]'::JSONB))
    );

  -- C. Reframe beliefs (mark old as shifted, create new)
  -- Step 1: Mark old beliefs as shifted
  UPDATE mirrorx_beliefs b
  SET
    status = 'shifted'::belief_status,
    last_seen_reflection_id = p_reflection_id,
    updated_at = NOW()
  FROM (
    SELECT (jt->>'from')::TEXT AS old_text
    FROM jsonb_array_elements(COALESCE(p_identity_delta->'reframed_beliefs', '[]'::JSONB)) jt
  ) reframes
  WHERE b.user_id = p_user_id
    AND b.text = reframes.old_text
    AND b.status NOT IN ('shifted', 'rejected');

  -- Step 2: Insert new reframed beliefs
  INSERT INTO mirrorx_beliefs (user_id, text, status, first_seen_reflection_id, last_seen_reflection_id, importance)
  SELECT
    p_user_id,
    (jt->>'to')::TEXT,
    'stated'::belief_status,
    p_reflection_id,
    p_reflection_id,
    0.6
  FROM jsonb_array_elements(COALESCE(p_identity_delta->'reframed_beliefs', '[]'::JSONB)) jt
  ON CONFLICT DO NOTHING;

  -- D. Reject beliefs
  UPDATE mirrorx_beliefs
  SET
    status = 'rejected'::belief_status,
    importance = 0.0,
    last_seen_reflection_id = p_reflection_id,
    updated_at = NOW()
  WHERE user_id = p_user_id
    AND status NOT IN ('rejected')
    AND text = ANY(
      SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'rejected_beliefs', '[]'::JSONB))
    );

  -- E. Link reflection ↔ beliefs
  INSERT INTO mirrorx_reflection_beliefs (reflection_id, belief_id, status)
  SELECT
    p_reflection_id,
    b.id,
    CASE
      WHEN b.text = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'softened_beliefs', '[]'::JSONB)))
        THEN 'softened'::belief_link_status
      WHEN b.text = ANY(SELECT (jt->>'from')::TEXT FROM jsonb_array_elements(COALESCE(p_identity_delta->'reframed_beliefs', '[]'::JSONB)) jt)
        THEN 'reframed'::belief_link_status
      WHEN b.text = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'rejected_beliefs', '[]'::JSONB)))
        THEN 'rejected'::belief_link_status
      WHEN b.text = ANY(SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'new_beliefs', '[]'::JSONB)))
        THEN 'stated'::belief_link_status
      ELSE 'questioned'::belief_link_status
    END
  FROM mirrorx_beliefs b
  WHERE b.user_id = p_user_id
    AND b.text = ANY(
      SELECT unnest(ARRAY(
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'new_beliefs', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'softened_beliefs', '[]'::JSONB) || '[]'::JSONB)
        UNION
        SELECT (jt->>'from')::TEXT FROM jsonb_array_elements(COALESCE(p_identity_delta->'reframed_beliefs', '[]'::JSONB) || '[]'::JSONB) jt
        UNION
        SELECT jsonb_array_elements_text(COALESCE(p_identity_delta->'rejected_beliefs', '[]'::JSONB) || '[]'::JSONB)
      ))
    )
  ON CONFLICT DO NOTHING;

END;
$$;

COMMENT ON FUNCTION apply_identity_delta IS 'Applies an IdentityDelta JSONB to update tensions, loops, and beliefs';

-- =============================================================================
-- HELPER PROCEDURE: rebuild_identity_snapshot
-- =============================================================================

CREATE OR REPLACE FUNCTION rebuild_identity_snapshot(p_user_id UUID)
RETURNS VOID
LANGUAGE plpgsql
AS $$
DECLARE
  v_dominant_tension_id UUID;
  v_dominant_loop_id UUID;
  v_big_question TEXT;
  v_emotional_baseline JSONB;
  v_oscillation_pattern JSONB;
  v_stats JSONB;
BEGIN
  -- Find dominant tension (highest strength among active)
  SELECT id INTO v_dominant_tension_id
  FROM mirrorx_tensions
  WHERE user_id = p_user_id
    AND resolved_at IS NULL
  ORDER BY strength DESC
  LIMIT 1;

  -- Find dominant loop (highest occurrence count among active)
  SELECT id INTO v_dominant_loop_id
  FROM mirrorx_loops
  WHERE user_id = p_user_id
    AND active = TRUE
  ORDER BY occurrence_count DESC
  LIMIT 1;

  -- Extract current big question from most recent semantic analysis
  SELECT core_question INTO v_big_question
  FROM mirrorx_semantic_analyses sa
  JOIN mirrorx_reflections r ON r.id = sa.reflection_id
  WHERE r.user_id = p_user_id
    AND sa.core_question IS NOT NULL
  ORDER BY r.created_at DESC
  LIMIT 1;

  -- Calculate emotional baseline (avg valence, recent primary emotions)
  SELECT jsonb_build_object(
    'avg_valence', COALESCE(AVG(valence), 0),
    'avg_intensity', COALESCE(AVG(intensity), 0),
    'recent_emotions', jsonb_agg(primary_emotion)
  ) INTO v_emotional_baseline
  FROM (
    SELECT e.valence, e.intensity, e.primary_emotion
    FROM mirrorx_emotion_snapshots e
    JOIN mirrorx_reflections r ON r.id = e.reflection_id
    WHERE r.user_id = p_user_id
    ORDER BY r.created_at DESC
    LIMIT 10
  ) recent;

  -- Detect oscillation pattern (tensions with two poles that keep getting intensified/softened)
  SELECT jsonb_build_object(
    'primary_poles', jsonb_agg(DISTINCT jsonb_build_array(pole_a, pole_b))
  ) INTO v_oscillation_pattern
  FROM mirrorx_tensions
  WHERE user_id = p_user_id
    AND resolved_at IS NULL
    AND pole_a IS NOT NULL
    AND pole_b IS NOT NULL
  ORDER BY strength DESC
  LIMIT 3;

  -- Calculate stats
  SELECT jsonb_build_object(
    'total_reflections', COUNT(DISTINCT r.id),
    'active_tensions', (SELECT COUNT(*) FROM mirrorx_tensions WHERE user_id = p_user_id AND resolved_at IS NULL),
    'active_loops', (SELECT COUNT(*) FROM mirrorx_loops WHERE user_id = p_user_id AND active = TRUE),
    'total_beliefs', (SELECT COUNT(*) FROM mirrorx_beliefs WHERE user_id = p_user_id),
    'days_active', EXTRACT(DAY FROM NOW() - MIN(r.created_at))
  ) INTO v_stats
  FROM mirrorx_reflections r
  WHERE r.user_id = p_user_id;

  -- Upsert identity snapshot
  INSERT INTO mirrorx_identity_snapshots_v2 (
    user_id,
    updated_at,
    dominant_tension_id,
    dominant_loop_id,
    current_big_question,
    emotional_baseline,
    oscillation_pattern,
    stats
  ) VALUES (
    p_user_id,
    NOW(),
    v_dominant_tension_id,
    v_dominant_loop_id,
    v_big_question,
    v_emotional_baseline,
    v_oscillation_pattern,
    v_stats
  )
  ON CONFLICT (user_id) DO UPDATE SET
    updated_at = EXCLUDED.updated_at,
    dominant_tension_id = EXCLUDED.dominant_tension_id,
    dominant_loop_id = EXCLUDED.dominant_loop_id,
    current_big_question = EXCLUDED.current_big_question,
    emotional_baseline = EXCLUDED.emotional_baseline,
    oscillation_pattern = EXCLUDED.oscillation_pattern,
    stats = EXCLUDED.stats;

END;
$$;

COMMENT ON FUNCTION rebuild_identity_snapshot IS 'Rebuilds the identity snapshot for a user after applying delta';

-- =============================================================================
-- CONVENIENCE FUNCTION: process_reflection_complete
-- =============================================================================

CREATE OR REPLACE FUNCTION process_reflection_complete(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB,
  p_emotion JSONB,
  p_semantic JSONB,
  p_logic JSONB,
  p_grounding JSONB,
  p_tone JSONB
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
  -- Insert analytics bundles
  INSERT INTO mirrorx_emotion_snapshots (reflection_id, primary_emotion, secondary_emotion, valence, arousal, intensity, raw)
  VALUES (
    p_reflection_id,
    p_emotion->>'primary',
    p_emotion->>'secondary',
    (p_emotion->>'valence')::NUMERIC,
    (p_emotion->>'arousal')::NUMERIC,
    (p_emotion->>'intensity')::NUMERIC,
    p_emotion
  );

  INSERT INTO mirrorx_semantic_analyses (reflection_id, core_question, hidden_question, topics, explicit_beliefs, implicit_beliefs, self_stories)
  VALUES (
    p_reflection_id,
    p_semantic->>'core_question',
    p_semantic->'hidden_questions'->>0,
    COALESCE(p_semantic->'topics', '[]'::JSONB),
    COALESCE(p_semantic->'beliefs_stated', '[]'::JSONB),
    COALESCE(p_semantic->'beliefs_implied', '[]'::JSONB),
    COALESCE(p_semantic->'self_stories', '[]'::JSONB)
  );

  INSERT INTO mirrorx_logic_maps (reflection_id, claims, implied_claims, contradictions, paradoxes, possible_paths)
  VALUES (
    p_reflection_id,
    COALESCE(p_logic->'claims', '[]'::JSONB),
    COALESCE(p_logic->'implied_claims', '[]'::JSONB),
    COALESCE(p_logic->'contradictions', '[]'::JSONB),
    COALESCE(p_logic->'paradoxes', '[]'::JSONB),
    COALESCE(p_logic->'possible_paths', '[]'::JSONB)
  );

  INSERT INTO mirrorx_grounding_contexts (reflection_id, needed, retrieved_facts, citations)
  VALUES (
    p_reflection_id,
    COALESCE((p_grounding->>'needed')::BOOLEAN, FALSE),
    COALESCE(p_grounding->'retrieved_facts', '[]'::JSONB),
    COALESCE(p_grounding->'citations', '[]'::JSONB)
  );

  INSERT INTO mirrorx_tone_decisions (reflection_id, tone, intensity, focus)
  VALUES (
    p_reflection_id,
    (p_tone->>'mirror_tone')::mirror_tone,
    (p_tone->>'intensity')::tone_intensity,
    (p_tone->>'focus')::tone_focus
  );

  -- Apply identity delta
  PERFORM apply_identity_delta(p_reflection_id, p_user_id, p_identity_delta);

  -- Rebuild identity snapshot
  PERFORM rebuild_identity_snapshot(p_user_id);

END;
$$;

COMMENT ON FUNCTION process_reflection_complete IS 'Complete processing: insert analytics, apply delta, rebuild snapshot';
