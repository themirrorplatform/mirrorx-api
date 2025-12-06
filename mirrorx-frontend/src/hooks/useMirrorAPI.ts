/**
 * MirrorX Frontend API Hooks
 * 
 * React hooks for calling backend API endpoints.
 * Place in src/hooks/useMirrorAPI.ts
 */

import { useState, useEffect, useCallback } from "react";
import type {
  MirrorbackRequest,
  MirrorbackResponse,
  ProfileResponse,
  ThreadsResponse,
  ThreadReflectionsResponse,
  ReflectionSummary,
  ThreadSummary,
  HealthResponse,
  ApiCallOptions,
} from "../types/mirrorx";

// ============================================================================
// CONFIGURATION
// ============================================================================

const API_BASE = import.meta.env.VITE_MIRRORX_API_BASE ?? "http://localhost:8000";

// Helper to get headers with user ID and optional offline mode
function getHeaders(userId: string, options?: ApiCallOptions): Record<string, string> {
  return {
    "Content-Type": "application/json",
    "X-User-Id": userId,
    ...(options?.offlineOnly ? { "X-Offline": "1" } : {}),
    ...(options?.headers ?? {}),
  };
}

// Error handling wrapper
async function handleApiResponse<T>(response: Response): Promise<T> {
  if (!response.ok) {
    let errorMsg = `HTTP ${response.status}`;
    try {
      const errorData = await response.json();
      errorMsg = errorData.detail || errorMsg;
    } catch {
      errorMsg = await response.text();
    }
    throw new Error(errorMsg);
  }

  try {
    return await response.json();
  } catch (e) {
    throw new Error("Failed to parse response");
  }
}

// ============================================================================
// MIRRORBACK HOOK
// ============================================================================

export interface UseMirrorbackState {
  loading: boolean;
  error: string | null;
  lastResponse: MirrorbackResponse | null;
}

export interface UseMirrorbackActions {
  sendReflection: (
    text: string,
    options?: ApiCallOptions,
  ) => Promise<MirrorbackResponse | null>;
  reset: () => void;
}

/**
 * useMirrorback
 * 
 * Hook for sending reflections and receiving mirrorbacks.
 * 
 * Usage:
 * ```tsx
 * const { sendReflection, loading, error, lastResponse } = useMirrorback("user-123");
 * 
 * async function handleSubmit(text: string) {
 *   await sendReflection(text, { conversationId: "thread-abc" });
 * }
 * ```
 */
export function useMirrorback(userId: string): UseMirrorbackState & UseMirrorbackActions {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [lastResponse, setLastResponse] = useState<MirrorbackResponse | null>(null);

  const sendReflection = useCallback(
    async (text: string, options?: ApiCallOptions): Promise<MirrorbackResponse | null> => {
      setLoading(true);
      setError(null);

      try {
        const body: MirrorbackRequest = {
          user_id: userId,
          text,
          conversation_id: options?.conversationId,
          offline_only: options?.offlineOnly ?? false,
        };

        const response = await fetch(`${API_BASE}/mirrorback`, {
          method: "POST",
          headers: getHeaders(userId, options),
          body: JSON.stringify(body),
        });

        const data = await handleApiResponse<MirrorbackResponse>(response);
        setLastResponse(data);
        return data;
      } catch (err: any) {
        const errorMessage = err.message || "Unknown error";
        setError(errorMessage);
        return null;
      } finally {
        setLoading(false);
      }
    },
    [userId],
  );

  const reset = useCallback(() => {
    setLoading(false);
    setError(null);
    setLastResponse(null);
  }, []);

  return {
    sendReflection,
    reset,
    loading,
    error,
    lastResponse,
  };
}

// ============================================================================
// PROFILE HOOKS
// ============================================================================

/**
 * useMirrorProfile
 * 
 * Hook for fetching the current user's profile.
 * Automatically fetches on mount.
 * 
 * Usage:
 * ```tsx
 * const { profile, loading, error, refetch } = useMirrorProfile("user-123");
 * 
 * return <div>{profile?.preferred_tone}</div>;
 * ```
 */
export function useMirrorProfile(userId: string) {
  const [profile, setProfile] = useState<ProfileResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchProfile = useCallback(async () => {
    setLoading(true);
    setError(null);

    try {
      const response = await fetch(`${API_BASE}/api/profile/me`, {
        headers: getHeaders(userId),
      });

      const data = await handleApiResponse<ProfileResponse>(response);
      setProfile(data);
    } catch (err: any) {
      setError(err.message);
      setProfile(null);
    } finally {
      setLoading(false);
    }
  }, [userId]);

  useEffect(() => {
    fetchProfile();
  }, [fetchProfile]);

  return { profile, loading, error, refetch: fetchProfile };
}

// ============================================================================
// THREAD HOOKS
// ============================================================================

/**
 * useMirrorThreads
 * 
 * Hook for fetching all conversation threads.
 * 
 * Usage:
 * ```tsx
 * const { threads, loading, error } = useMirrorThreads("user-123");
 * ```
 */
export function useMirrorThreads(userId: string) {
  const [threads, setThreads] = useState<ThreadSummary[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchThreads = useCallback(async () => {
    setLoading(true);
    setError(null);

    try {
      const response = await fetch(`${API_BASE}/api/threads`, {
        headers: getHeaders(userId),
      });

      const data = await handleApiResponse<ThreadsResponse>(response);
      setThreads(data.threads);
    } catch (err: any) {
      setError(err.message);
      setThreads([]);
    } finally {
      setLoading(false);
    }
  }, [userId]);

  useEffect(() => {
    fetchThreads();
  }, [fetchThreads]);

  return { threads, loading, error, refetch: fetchThreads };
}

/**
 * useMirrorThread
 * 
 * Hook for fetching a specific thread and its reflections.
 * 
 * Usage:
 * ```tsx
 * const { thread, reflections, loading, error } = useMirrorThread("user-123", "thread-abc");
 * ```
 */
export function useMirrorThread(userId: string, threadId: string) {
  const [thread, setThread] = useState<ThreadSummary | null>(null);
  const [reflections, setReflections] = useState<ReflectionSummary[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const fetchThread = useCallback(async () => {
    if (!threadId) {
      setThread(null);
      setReflections([]);
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const response = await fetch(`${API_BASE}/api/threads/${threadId}/reflections`, {
        headers: getHeaders(userId),
      });

      const data = await handleApiResponse<ThreadReflectionsResponse>(response);
      setThread(data.thread);
      setReflections(data.reflections);
    } catch (err: any) {
      setError(err.message);
      setThread(null);
      setReflections([]);
    } finally {
      setLoading(false);
    }
  }, [userId, threadId]);

  useEffect(() => {
    fetchThread();
  }, [fetchThread]);

  return { thread, reflections, loading, error, refetch: fetchThread };
}

// ============================================================================
// REFLECTION HOOKS
// ============================================================================

/**
 * useMirrorReflection
 * 
 * Hook for fetching a single reflection by ID.
 * 
 * Usage:
 * ```tsx
 * const { reflection, loading } = useMirrorReflection("user-123", "ref-xyz");
 * ```
 */
export function useMirrorReflection(userId: string, reflectionId: string) {
  const [reflection, setReflection] = useState<ReflectionSummary | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!reflectionId) {
      setReflection(null);
      return;
    }

    let cancelled = false;

    async function fetchReflection() {
      setLoading(true);
      setError(null);

      try {
        const url = `${API_BASE}/api/reflections/${reflectionId}`;
        const response = await fetch(url, {
          headers: getHeaders(userId),
        });

        const data = await handleApiResponse<ReflectionSummary>(response);
        if (!cancelled) setReflection(data);
      } catch (err: any) {
        if (!cancelled) {
          setError(err.message);
          setReflection(null);
        }
      } finally {
        if (!cancelled) setLoading(false);
      }
    }

    fetchReflection();
    return () => {
      cancelled = true;
    };
  }, [userId, reflectionId]);

  return { reflection, loading, error };
}

// ============================================================================
// HEALTH CHECK HOOK
// ============================================================================

/**
 * useMirrorHealth
 * 
 * Hook for checking API health and provider availability.
 * 
 * Usage:
 * ```tsx
 * const { health, loading, error } = useMirrorHealth();
 * 
 * if (health?.local_models_available) {
 *   // Show offline capabilities
 * }
 * ```
 */
export function useMirrorHealth() {
  const [health, setHealth] = useState<HealthResponse | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const checkHealth = useCallback(async () => {
    setLoading(true);
    setError(null);

    try {
      const response = await fetch(`${API_BASE}/api/health`);
      const data = await handleApiResponse<HealthResponse>(response);
      setHealth(data);
    } catch (err: any) {
      setError(err.message);
      setHealth(null);
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    checkHealth();
    // Poll health every 30 seconds
    const interval = setInterval(checkHealth, 30000);
    return () => clearInterval(interval);
  }, [checkHealth]);

  return { health, loading, error, refetch: checkHealth };
}

// ============================================================================
// BATCH REFLECTION HOOK
// ============================================================================

/**
 * useReflectionThread
 * 
 * Combined hook that manages a thread of reflections.
 * Handles sending new reflections and building up conversation history.
 * 
 * Usage:
 * ```tsx
 * const { reflections, sendReflection, loading } = useReflectionThread(
 *   "user-123",
 *   "thread-abc",
 * );
 * 
 * async function submit(text: string) {
 *   await sendReflection(text);
 * }
 * 
 * return reflections.map(r => (
 *   <div key={r.id}>
 *     <p className="user">{r.input_text}</p>
 *     <p className="mirror">{r.mirrorback_text}</p>
 *   </div>
 * ));
 * ```
 */
export function useReflectionThread(userId: string, threadId?: string) {
  const [reflections, setReflections] = useState<ReflectionSummary[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const conversationId = threadId ?? crypto.randomUUID();

  const sendReflection = useCallback(
    async (text: string, offlineOnly: boolean = false): Promise<MirrorbackResponse | null> => {
      setLoading(true);
      setError(null);

      try {
        const body: MirrorbackRequest = {
          user_id: userId,
          text,
          conversation_id: conversationId,
          offline_only: offlineOnly,
        };

        const response = await fetch(`${API_BASE}/mirrorback`, {
          method: "POST",
          headers: getHeaders(userId, { offlineOnly }),
          body: JSON.stringify(body),
        });

        const mirrorbackResponse = await handleApiResponse<MirrorbackResponse>(response);

        // Add to reflections list
        const newReflection: ReflectionSummary = {
          id: mirrorbackResponse.reflection_id,
          created_at: mirrorbackResponse.created_at,
          input_text: text,
          mirrorback_text: mirrorbackResponse.mirrorback,
          conversation_id: conversationId,
        };

        setReflections((prev) => [...prev, newReflection]);
        return mirrorbackResponse;
      } catch (err: any) {
        const errorMessage = err.message || "Unknown error";
        setError(errorMessage);
        return null;
      } finally {
        setLoading(false);
      }
    },
    [userId, conversationId],
  );

  const clearThread = useCallback(() => {
    setReflections([]);
    setError(null);
  }, []);

  return {
    reflections,
    sendReflection,
    clearThread,
    loading,
    error,
    conversationId,
  };
}
