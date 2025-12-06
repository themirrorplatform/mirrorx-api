-- Migration: Central Router Tables for MirrorX
-- Created: 2025-01-04
-- Description: Tables for cross-model tracking, contradiction resolution, and finalization control

-- =============================================================================
-- MODEL OUTPUTS: Full trace of every worker's output
-- =============================================================================

CREATE TABLE IF NOT EXISTS mirrorx_model_outputs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  model_name TEXT NOT NULL,          -- 'claude', 'gpt', 'gemini', 'perplexity', 'hume'
  role TEXT NOT NULL,                -- 'emotion', 'semantic', 'logic', 'grounding', 'mirrorback_draft', 'safety_filter', 'identity_delta'
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  raw_output JSONB NOT NULL,         -- entire response from the model
  used_in_final BOOLEAN DEFAULT TRUE,
  discarded_reason TEXT,

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_model_outputs_reflection ON mirrorx_model_outputs(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_model_outputs_model ON mirrorx_model_outputs(model_name);
CREATE INDEX IF NOT EXISTS idx_mirrorx_model_outputs_role ON mirrorx_model_outputs(role);
CREATE INDEX IF NOT EXISTS idx_mirrorx_model_outputs_created ON mirrorx_model_outputs(created_at DESC);

COMMENT ON TABLE mirrorx_model_outputs IS 'Full trace of every AI worker output per reflection';
COMMENT ON COLUMN mirrorx_model_outputs.model_name IS 'Which AI model produced this output';
COMMENT ON COLUMN mirrorx_model_outputs.role IS 'What role this output served in the pipeline';
COMMENT ON COLUMN mirrorx_model_outputs.used_in_final IS 'Whether this output was used in the final mirrorback';
COMMENT ON COLUMN mirrorx_model_outputs.discarded_reason IS 'Why this output was discarded (if applicable)';

-- =============================================================================
-- CONTRADICTION RESOLUTIONS: How contradictions are handled
-- =============================================================================

CREATE TYPE resolution_mode AS ENUM ('auto', 'user_override', 'deferred');

CREATE TABLE IF NOT EXISTS mirrorx_contradiction_resolutions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES mirrorx_reflections(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  source TEXT NOT NULL,              -- 'logic_map', 'cross_model', 'belief_contradiction', etc.
  summary TEXT NOT NULL,             -- short description: "control vs surrender in career choice"

  options JSONB NOT NULL,            -- array of possible stances/positions
  chosen_option JSONB,               -- which stance was selected

  mode resolution_mode NOT NULL DEFAULT 'auto',
  resolved_by TEXT,                  -- 'system', 'admin', user_id
  notes TEXT,

  metadata JSONB DEFAULT '{}'::JSONB
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_contradiction_resolutions_reflection ON mirrorx_contradiction_resolutions(reflection_id);
CREATE INDEX IF NOT EXISTS idx_mirrorx_contradiction_resolutions_mode ON mirrorx_contradiction_resolutions(mode);
CREATE INDEX IF NOT EXISTS idx_mirrorx_contradiction_resolutions_source ON mirrorx_contradiction_resolutions(source);

COMMENT ON TABLE mirrorx_contradiction_resolutions IS 'Tracks how contradictions are detected and resolved';
COMMENT ON COLUMN mirrorx_contradiction_resolutions.source IS 'Where contradiction was detected (logic_map, cross_model, etc.)';
COMMENT ON COLUMN mirrorx_contradiction_resolutions.options IS 'Possible stances or resolutions';
COMMENT ON COLUMN mirrorx_contradiction_resolutions.chosen_option IS 'The selected resolution';
COMMENT ON COLUMN mirrorx_contradiction_resolutions.mode IS 'Whether auto-resolved, manually overridden, or deferred';

-- =============================================================================
-- REFLECTION FINALIZATION: Control over when responses are sent
-- =============================================================================

ALTER TABLE mirrorx_reflections
  ADD COLUMN IF NOT EXISTS is_final BOOLEAN DEFAULT TRUE,
  ADD COLUMN IF NOT EXISTS finalization_mode resolution_mode DEFAULT 'auto',
  ADD COLUMN IF NOT EXISTS reviewed_by TEXT,
  ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMPTZ;

COMMENT ON COLUMN mirrorx_reflections.is_final IS 'Whether this reflection has been finalized and sent to user';
COMMENT ON COLUMN mirrorx_reflections.finalization_mode IS 'How finalization was decided (auto/user_override/deferred)';
COMMENT ON COLUMN mirrorx_reflections.reviewed_by IS 'Who reviewed/approved this reflection';
COMMENT ON COLUMN mirrorx_reflections.reviewed_at IS 'When this reflection was reviewed';

-- =============================================================================
-- WORKER CONFIGURATIONS: Router decision rules
-- =============================================================================

CREATE TABLE IF NOT EXISTS mirrorx_worker_configs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  name TEXT NOT NULL UNIQUE,         -- 'default', 'light_mode', 'full_analysis', etc.
  description TEXT,

  active_workers JSONB NOT NULL,     -- {"hume": true, "gpt": true, "gemini": false, ...}
  worker_params JSONB DEFAULT '{}'::JSONB,  -- per-worker parameters

  conditions JSONB DEFAULT '{}'::JSONB,     -- when to use this config
  priority INTEGER DEFAULT 0,

  is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX IF NOT EXISTS idx_mirrorx_worker_configs_name ON mirrorx_worker_configs(name);
CREATE INDEX IF NOT EXISTS idx_mirrorx_worker_configs_priority ON mirrorx_worker_configs(priority DESC);

COMMENT ON TABLE mirrorx_worker_configs IS 'Configuration profiles for router worker selection';
COMMENT ON COLUMN mirrorx_worker_configs.active_workers IS 'Which workers to activate in this config';
COMMENT ON COLUMN mirrorx_worker_configs.conditions IS 'Conditions for when to use this config';

-- Insert default configs
INSERT INTO mirrorx_worker_configs (name, description, active_workers, priority)
VALUES
  ('full_analysis', 'All workers enabled for complete analysis',
   '{"hume": true, "gpt": true, "gemini": true, "perplexity": true, "claude": true}'::JSONB,
   100),
  ('light_mode', 'Skip Gemini and Perplexity for faster responses',
   '{"hume": true, "gpt": true, "gemini": false, "perplexity": false, "claude": true}'::JSONB,
   50),
  ('emergency_mode', 'Only safety check and direct response',
   '{"hume": false, "gpt": true, "gemini": false, "perplexity": false, "claude": true}'::JSONB,
   10)
ON CONFLICT (name) DO NOTHING;

-- =============================================================================
-- HELPER VIEWS
-- =============================================================================

-- View: Reflections pending review
CREATE OR REPLACE VIEW mirrorx_reflections_pending_review AS
SELECT
  r.id,
  r.user_id,
  r.input_text,
  r.mirrorback_text,
  r.created_at,
  r.finalization_mode,
  COUNT(DISTINCT cr.id) AS contradiction_count
FROM mirrorx_reflections r
LEFT JOIN mirrorx_contradiction_resolutions cr ON cr.reflection_id = r.id AND cr.mode = 'deferred'
WHERE r.is_final = FALSE
  AND r.finalization_mode = 'deferred'
GROUP BY r.id
ORDER BY r.created_at DESC;

COMMENT ON VIEW mirrorx_reflections_pending_review IS 'Reflections awaiting manual review before finalization';

-- View: Model outputs with reflection context
CREATE OR REPLACE VIEW mirrorx_model_outputs_with_context AS
SELECT
  mo.id,
  mo.reflection_id,
  mo.model_name,
  mo.role,
  mo.created_at,
  mo.used_in_final,
  mo.discarded_reason,
  r.input_text,
  r.user_id
FROM mirrorx_model_outputs mo
JOIN mirrorx_reflections r ON r.id = mo.reflection_id
ORDER BY mo.created_at DESC;

COMMENT ON VIEW mirrorx_model_outputs_with_context IS 'Model outputs with reflection context for debugging';

-- View: Contradiction resolution summary
CREATE OR REPLACE VIEW mirrorx_contradiction_resolution_summary AS
SELECT
  cr.id,
  cr.reflection_id,
  cr.source,
  cr.summary,
  cr.mode,
  cr.resolved_by,
  cr.created_at,
  cr.updated_at,
  r.user_id,
  r.input_text
FROM mirrorx_contradiction_resolutions cr
JOIN mirrorx_reflections r ON r.id = cr.reflection_id
ORDER BY cr.created_at DESC;

COMMENT ON VIEW mirrorx_contradiction_resolution_summary IS 'Summary of all contradiction resolutions with context';

-- =============================================================================
-- STORED PROCEDURES
-- =============================================================================

-- Log a model output
CREATE OR REPLACE FUNCTION log_model_output(
  p_reflection_id UUID,
  p_model_name TEXT,
  p_role TEXT,
  p_raw_output JSONB,
  p_used_in_final BOOLEAN DEFAULT TRUE,
  p_discarded_reason TEXT DEFAULT NULL
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
  v_output_id UUID;
BEGIN
  INSERT INTO mirrorx_model_outputs (
    reflection_id,
    model_name,
    role,
    raw_output,
    used_in_final,
    discarded_reason
  ) VALUES (
    p_reflection_id,
    p_model_name,
    p_role,
    p_raw_output,
    p_used_in_final,
    p_discarded_reason
  )
  RETURNING id INTO v_output_id;

  RETURN v_output_id;
END;
$$;

COMMENT ON FUNCTION log_model_output IS 'Log a model output for a reflection';

-- Log a contradiction resolution
CREATE OR REPLACE FUNCTION log_contradiction_resolution(
  p_reflection_id UUID,
  p_source TEXT,
  p_summary TEXT,
  p_options JSONB,
  p_chosen_option JSONB DEFAULT NULL,
  p_mode resolution_mode DEFAULT 'auto'::resolution_mode,
  p_resolved_by TEXT DEFAULT 'system'
)
RETURNS UUID
LANGUAGE plpgsql
AS $$
DECLARE
  v_resolution_id UUID;
BEGIN
  INSERT INTO mirrorx_contradiction_resolutions (
    reflection_id,
    source,
    summary,
    options,
    chosen_option,
    mode,
    resolved_by
  ) VALUES (
    p_reflection_id,
    p_source,
    p_summary,
    p_options,
    p_chosen_option,
    p_mode,
    p_resolved_by
  )
  RETURNING id INTO v_resolution_id;

  RETURN v_resolution_id;
END;
$$;

COMMENT ON FUNCTION log_contradiction_resolution IS 'Log a contradiction resolution for a reflection';

-- Finalize a reflection
CREATE OR REPLACE FUNCTION finalize_reflection(
  p_reflection_id UUID,
  p_reviewed_by TEXT DEFAULT 'system',
  p_override_mirrorback TEXT DEFAULT NULL
)
RETURNS VOID
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE mirrorx_reflections
  SET
    is_final = TRUE,
    finalization_mode = CASE
      WHEN p_override_mirrorback IS NOT NULL THEN 'user_override'::resolution_mode
      ELSE finalization_mode
    END,
    reviewed_by = p_reviewed_by,
    reviewed_at = NOW(),
    mirrorback_text = COALESCE(p_override_mirrorback, mirrorback_text)
  WHERE id = p_reflection_id;
END;
$$;

COMMENT ON FUNCTION finalize_reflection IS 'Mark a reflection as finalized and optionally override the mirrorback';
