/**
 * MirrorX Frontend Types
 * 
 * TypeScript definitions matching backend Pydantic schemas.
 * Place in src/types/mirrorx.ts
 */

// ============================================================================
// TONE SYSTEM
// ============================================================================

export type MirrorTone =
  | "soft"
  | "direct"
  | "playful"
  | "austere"
  | "silent"
  | "provocative";

// ============================================================================
// IDENTITY GRAPH TYPES
// ============================================================================

export interface GraphNode {
  id: string;
  type: "reflection" | "tension" | "loop" | "belief" | "theme" | "paradox" | "contradiction";
  label: string;
  weight: number;
  x: number;
  y: number;
}

export interface GraphEdge {
  id: string;
  source: string;
  target: string;
  type:
    | "reflection_touches_tension"
    | "reflection_expresses_belief"
    | "reflection_activates_loop"
    | "reflection_in_theme"
    | "tension_relates_to_loop"
    | "tension_anchors_belief"
    | "paradox_between_beliefs"
    | "contradiction_between_beliefs";
  weight: number;
}

// ============================================================================
// MIRRORBACK ENDPOINT TYPES
// ============================================================================

export interface TensionSummary {
  label: string;
  strength: number; // 0-1
  type: string; // 'polarity' | 'conflict' | 'ambivalence'
}

export interface LoopMarker {
  loop: string;
  last_seen?: string | null;
}

export interface EvolutionSignal {
  type: string; // 'growth' | 'loop' | 'regression' | 'breakthrough' | 'blindspot' | 'stagnation'
  label: string;
  severity: number; // 0-1
}

export interface EmotionalState {
  average_valence?: number | null; // -1 to 1
  average_arousal?: number | null; // 0 to 1
  volatility?: number | null; // 0 to 1
  recent_primary_emotions?: string[] | null;
  intensity?: number | null; // 0 to 1
}

export interface MirrorbackRequest {
  user_id: string;
  text: string;
  conversation_id?: string;
  offline_only?: boolean;
}

export interface MirrorbackResponse {
  reflection_id: string;
  conversation_id: string;
  mirrorback: string;
  created_at: string;

  tensions: TensionSummary[];
  loops: LoopMarker[];
  evolution_signals: EvolutionSignal[];
  emotional_state: EmotionalState | null;

  lint_passed: boolean;
  lint_violations: string[];
}

// ============================================================================
// PROFILE ENDPOINT TYPES
// ============================================================================

export interface ThreadHistoryEntry {
  thread_id: string;
  title: string;
  last_active: string;
  reflection_count: number;
}

export interface ProfileResponse {
  user_id: string;
  preferred_tone: string;
  openness_level: number; // 0-1

  tensions_summary: TensionSummary[];
  contradictions_summary: Record<string, any>[];
  themes: Record<string, any>[];

  emotional_signature: EmotionalState | null;

  regression_markers: LoopMarker[];
  progression_markers: Record<string, any>[];

  thread_history: ThreadHistoryEntry[];

  created_at?: string | null;
  updated_at?: string | null;
}

// ============================================================================
// THREAD ENDPOINT TYPES
// ============================================================================

export interface ThreadSummary {
  id: string;
  title: string;
  last_active: string | null;
  reflection_count: number;
  created_at?: string | null;
}

export interface ThreadsResponse {
  threads: ThreadSummary[];
}

export interface ReflectionSummary {
  id: string;
  created_at: string;
  input_text: string;
  mirrorback_text: string | null;
  conversation_id: string;
}

export interface ThreadReflectionsResponse {
  thread: ThreadSummary;
  reflections: ReflectionSummary[];
}

// ============================================================================
// HEALTH & STATUS
// ============================================================================

export interface HealthResponse {
  status: "ok" | "degraded" | "down";
  orchestrator: "conductor" | "legacy" | "unknown";
  local_models_available: boolean;
  providers: Record<string, boolean>;
  timestamp: string;
}

export interface ErrorResponse {
  detail: string;
  code?: string;
  status_code: number;
}

// ============================================================================
// UTILITY TYPES
// ============================================================================

export interface ApiCallOptions {
  conversationId?: string;
  offlineOnly?: boolean;
  headers?: Record<string, string>;
}

export interface LoadingState {
  isLoading: boolean;
  error: string | null;
  data: any | null;
}

// ============================================================================
// USER CONTEXT
// ============================================================================

export interface User {
  id: string;
  email?: string;
  displayName?: string;
  avatar?: string;
}

export interface UserContext {
  user: User | null;
  isAuthenticated: boolean;
  profile: ProfileResponse | null;
}
