-- Migration: Integrate Graph Layer with Identity Delta
-- Created: 2025-01-04
-- Description: Update the apply_identity_delta procedure to also update the graph layer

-- =============================================================================
-- UPDATED: apply_identity_delta (now updates graph too)
-- =============================================================================

CREATE OR REPLACE FUNCTION apply_identity_delta(
  p_reflection_id UUID,
  p_user_id UUID,
  p_identity_delta JSONB
)
RETURNS TABLE(
  tension_ids UUID[],
  loop_ids UUID[],
  belief_ids UUID[]
)
LANGUAGE plpgsql
AS $$
DECLARE
  v_delta_obj JSONB;
  v_new_tension JSONB;
  v_tension_label TEXT;
  v_tension_id UUID;
  v_tension_ids UUID[] := ARRAY[]::UUID[];

  v_new_loop TEXT;
  v_loop_id UUID;
  v_loop_ids UUID[] := ARRAY[]::UUID[];

  v_new_belief TEXT;
  v_belief_id UUID;
  v_belief_ids UUID[] := ARRAY[]::UUID[];
BEGIN
  v_delta_obj := p_identity_delta;

  -- ===========================================================================
  -- TENSIONS
  -- ===========================================================================

  -- New tensions
  FOR v_new_tension IN SELECT * FROM jsonb_array_elements(v_delta_obj->'new_tensions')
  LOOP
    v_tension_label := v_new_tension->>'label';

    -- Check if tension already exists
    SELECT id INTO v_tension_id
    FROM mirrorx_tensions
    WHERE user_id = p_user_id AND label = v_tension_label;

    IF v_tension_id IS NULL THEN
      -- Create new tension
      INSERT INTO mirrorx_tensions (user_id, label, type, pole_a, pole_b, strength)
      VALUES (
        p_user_id,
        v_tension_label,
        COALESCE((v_new_tension->>'type')::tension_type, 'paradox'::tension_type),
        v_new_tension->>'pole_a',
        v_new_tension->>'pole_b',
        0.5
      )
      RETURNING id INTO v_tension_id;
    END IF;

    v_tension_ids := array_append(v_tension_ids, v_tension_id);

    -- Link: reflection touched tension
    INSERT INTO mirrorx_reflection_tensions (reflection_id, tension_id, role)
    VALUES (p_reflection_id, v_tension_id, 'touched')
    ON CONFLICT DO NOTHING;
  END LOOP;

  -- Intensified tensions
  FOR v_tension_label IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'intensified_tensions')
  LOOP
    UPDATE mirrorx_tensions
    SET strength = LEAST(strength + 0.1, 1.0), updated_at = NOW()
    WHERE user_id = p_user_id AND label = v_tension_label
    RETURNING id INTO v_tension_id;

    IF v_tension_id IS NOT NULL THEN
      v_tension_ids := array_append(v_tension_ids, v_tension_id);

      INSERT INTO mirrorx_reflection_tensions (reflection_id, tension_id, role)
      VALUES (p_reflection_id, v_tension_id, 'intensified')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- Softened tensions
  FOR v_tension_label IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'softened_tensions')
  LOOP
    UPDATE mirrorx_tensions
    SET strength = GREATEST(strength - 0.1, 0.0), updated_at = NOW()
    WHERE user_id = p_user_id AND label = v_tension_label
    RETURNING id INTO v_tension_id;

    IF v_tension_id IS NOT NULL THEN
      v_tension_ids := array_append(v_tension_ids, v_tension_id);

      INSERT INTO mirrorx_reflection_tensions (reflection_id, tension_id, role)
      VALUES (p_reflection_id, v_tension_id, 'softened')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- Resolved tensions
  FOR v_tension_label IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'resolved_tensions')
  LOOP
    UPDATE mirrorx_tensions
    SET resolved_at = NOW(), strength = 0.0, updated_at = NOW()
    WHERE user_id = p_user_id AND label = v_tension_label
    RETURNING id INTO v_tension_id;

    IF v_tension_id IS NOT NULL THEN
      v_tension_ids := array_append(v_tension_ids, v_tension_id);

      INSERT INTO mirrorx_reflection_tensions (reflection_id, tension_id, role)
      VALUES (p_reflection_id, v_tension_id, 'resolved')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- ===========================================================================
  -- LOOPS
  -- ===========================================================================

  -- New loops
  FOR v_new_loop IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'new_loops')
  LOOP
    -- Check if loop exists
    SELECT id INTO v_loop_id
    FROM mirrorx_loops
    WHERE user_id = p_user_id AND name = v_new_loop;

    IF v_loop_id IS NULL THEN
      -- Create new loop
      INSERT INTO mirrorx_loops (user_id, name, occurrence_count, last_detected_at)
      VALUES (p_user_id, v_new_loop, 1, NOW())
      RETURNING id INTO v_loop_id;
    END IF;

    v_loop_ids := array_append(v_loop_ids, v_loop_id);

    INSERT INTO mirrorx_reflection_loops (reflection_id, loop_id, status)
    VALUES (p_reflection_id, v_loop_id, 'detected')
    ON CONFLICT DO NOTHING;
  END LOOP;

  -- Reinforced loops
  FOR v_new_loop IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'reinforced_loops')
  LOOP
    UPDATE mirrorx_loops
    SET occurrence_count = occurrence_count + 1, last_detected_at = NOW(), updated_at = NOW()
    WHERE user_id = p_user_id AND name = v_new_loop
    RETURNING id INTO v_loop_id;

    IF v_loop_id IS NOT NULL THEN
      v_loop_ids := array_append(v_loop_ids, v_loop_id);

      INSERT INTO mirrorx_reflection_loops (reflection_id, loop_id, status)
      VALUES (p_reflection_id, v_loop_id, 'reinforced')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- Weakened loops
  FOR v_new_loop IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'weakened_loops')
  LOOP
    UPDATE mirrorx_loops
    SET occurrence_count = GREATEST(occurrence_count - 1, 0), updated_at = NOW()
    WHERE user_id = p_user_id AND name = v_new_loop
    RETURNING id INTO v_loop_id;

    IF v_loop_id IS NOT NULL THEN
      v_loop_ids := array_append(v_loop_ids, v_loop_id);

      INSERT INTO mirrorx_reflection_loops (reflection_id, loop_id, status)
      VALUES (p_reflection_id, v_loop_id, 'weakened')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- Broken loops
  FOR v_new_loop IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'broken_loops')
  LOOP
    UPDATE mirrorx_loops
    SET active = FALSE, updated_at = NOW()
    WHERE user_id = p_user_id AND name = v_new_loop
    RETURNING id INTO v_loop_id;

    IF v_loop_id IS NOT NULL THEN
      v_loop_ids := array_append(v_loop_ids, v_loop_id);

      INSERT INTO mirrorx_reflection_loops (reflection_id, loop_id, status)
      VALUES (p_reflection_id, v_loop_id, 'broken')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- ===========================================================================
  -- BELIEFS
  -- ===========================================================================

  -- New beliefs
  FOR v_new_belief IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'new_beliefs')
  LOOP
    -- Check if belief exists
    SELECT id INTO v_belief_id
    FROM mirrorx_beliefs
    WHERE user_id = p_user_id AND text = v_new_belief;

    IF v_belief_id IS NULL THEN
      -- Create new belief
      INSERT INTO mirrorx_beliefs (
        user_id, text, status, first_seen_reflection_id, last_seen_reflection_id, importance
      )
      VALUES (p_user_id, v_new_belief, 'stated', p_reflection_id, p_reflection_id, 0.5)
      RETURNING id INTO v_belief_id;
    ELSE
      -- Update last_seen
      UPDATE mirrorx_beliefs
      SET last_seen_reflection_id = p_reflection_id, updated_at = NOW()
      WHERE id = v_belief_id;
    END IF;

    v_belief_ids := array_append(v_belief_ids, v_belief_id);

    INSERT INTO mirrorx_reflection_beliefs (reflection_id, belief_id, status)
    VALUES (p_reflection_id, v_belief_id, 'stated')
    ON CONFLICT DO NOTHING;
  END LOOP;

  -- Softened beliefs
  FOR v_new_belief IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'softened_beliefs')
  LOOP
    UPDATE mirrorx_beliefs
    SET importance = GREATEST(importance - 0.1, 0.0), updated_at = NOW()
    WHERE user_id = p_user_id AND text = v_new_belief
    RETURNING id INTO v_belief_id;

    IF v_belief_id IS NOT NULL THEN
      v_belief_ids := array_append(v_belief_ids, v_belief_id);

      INSERT INTO mirrorx_reflection_beliefs (reflection_id, belief_id, status)
      VALUES (p_reflection_id, v_belief_id, 'softened')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- Rejected beliefs
  FOR v_new_belief IN SELECT * FROM jsonb_array_elements_text(v_delta_obj->'rejected_beliefs')
  LOOP
    UPDATE mirrorx_beliefs
    SET status = 'rejected', importance = 0.0, updated_at = NOW()
    WHERE user_id = p_user_id AND text = v_new_belief
    RETURNING id INTO v_belief_id;

    IF v_belief_id IS NOT NULL THEN
      v_belief_ids := array_append(v_belief_ids, v_belief_id);

      INSERT INTO mirrorx_reflection_beliefs (reflection_id, belief_id, status)
      VALUES (p_reflection_id, v_belief_id, 'rejected')
      ON CONFLICT DO NOTHING;
    END IF;
  END LOOP;

  -- ===========================================================================
  -- RETURN IDs for graph update
  -- ===========================================================================

  RETURN QUERY SELECT v_tension_ids, v_loop_ids, v_belief_ids;
END;
$$;

COMMENT ON FUNCTION apply_identity_delta IS 'Apply identity delta and return IDs for graph layer update';
