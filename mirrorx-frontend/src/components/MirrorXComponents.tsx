/**
 * MirrorX Frontend Components
 * 
 * Example React components showing how to use the API hooks.
 * Place in src/components/
 */

import React, { useState } from "react";
import {
  useMirrorProfile,
  useReflectionThread,
  useMirrorHealth,
  useMirrorThreads,
} from "../hooks/useMirrorAPI";
import type { MirrorbackResponse } from "../types/mirrorx";

/**
 * ReflectScreen Component
 * 
 * Main reflection interface. Users type, get mirrorbacks, build thread history.
 * 
 * Usage:
 * ```tsx
 * <ReflectScreen userId="user-123" initialConversationId="thread-abc" />
 * ```
 */
interface ReflectScreenProps {
  userId: string;
  initialConversationId?: string;
  onReflectionComplete?: (reflection: MirrorbackResponse) => void;
}

export const ReflectScreen: React.FC<ReflectScreenProps> = ({
  userId,
  initialConversationId,
  onReflectionComplete,
}) => {
  const [input, setInput] = useState("");
  const [offlineMode, setOfflineMode] = useState(false);

  const { reflections, sendReflection, loading, error } = useReflectionThread(
    userId,
    initialConversationId,
  );

  async function handleSubmit(e: React.FormEvent) {
    e.preventDefault();
    if (!input.trim()) return;

    const result = await sendReflection(input, offlineMode);
    if (result) {
      setInput("");
      onReflectionComplete?.(result);
    }
  }

  return (
    <div className="reflect-screen">
      <div className="thread-header">
        <h2>Mirror</h2>
        {offlineMode && <span className="offline-badge">Offline Mode</span>}
      </div>

      <div className="thread-content">
        {reflections.length === 0 ? (
          <div className="empty-state">
            <p>Begin with what's here.</p>
            <p className="hint">Write what you notice, feel, or are sitting with.</p>
          </div>
        ) : (
          reflections.map((reflection) => (
            <div key={reflection.id} className="reflection-pair">
              <div className="user-input">
                <div className="label">You</div>
                <div className="text">{reflection.input_text}</div>
              </div>
              <div className="mirrorback">
                <div className="label">Mirror</div>
                <div className="text">{reflection.mirrorback_text}</div>
              </div>
            </div>
          ))
        )}
      </div>

      <form onSubmit={handleSubmit} className="composer">
        <textarea
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="Say what's actually here…"
          disabled={loading}
          rows={3}
        />
        <div className="composer-controls">
          <label className="offline-toggle">
            <input
              type="checkbox"
              checked={offlineMode}
              onChange={(e) => setOfflineMode(e.target.checked)}
              disabled={loading}
            />
            <span>Offline only</span>
          </label>
          <button type="submit" disabled={loading || !input.trim()}>
            {loading ? "Reflecting…" : "Reflect"}
          </button>
        </div>
      </form>

      {error && <div className="error-message">{error}</div>}
    </div>
  );
};

/**
 * ThreadListView Component
 * 
 * Shows past conversation threads.
 * 
 * Usage:
 * ```tsx
 * <ThreadListView userId="user-123" onSelectThread={handleSelectThread} />
 * ```
 */
interface ThreadListViewProps {
  userId: string;
  onSelectThread?: (threadId: string) => void;
}

export const ThreadListView: React.FC<ThreadListViewProps> = ({
  userId,
  onSelectThread,
}) => {
  const { threads, loading, error, refetch } = useMirrorThreads(userId);

  if (loading) return <div className="loading">Loading threads…</div>;
  if (error) return <div className="error">Failed to load threads: {error}</div>;

  return (
    <div className="thread-list">
      <div className="header">
        <h3>Conversations</h3>
        <button onClick={() => refetch()} className="refresh-btn">
          ↻
        </button>
      </div>

      {threads.length === 0 ? (
        <div className="empty-state">
          <p>No conversations yet.</p>
          <p className="hint">Start a new reflection to begin.</p>
        </div>
      ) : (
        <ul className="thread-items">
          {threads.map((thread: any) => (
            <li
              key={thread.id}
              className="thread-item"
              onClick={() => onSelectThread?.(thread.id)}
            >
              <div className="thread-title">{thread.title}</div>
              <div className="thread-meta">
                <span className="count">{thread.reflection_count} reflections</span>
                <span className="date">
                  {thread.last_active ? new Date(thread.last_active).toLocaleDateString() : "—"}
                </span>
              </div>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
};

/**
 * ProfileCard Component
 * 
 * Displays user profile with tensions, loops, themes.
 * 
 * Usage:
 * ```tsx
 * <ProfileCard userId="user-123" />
 * ```
 */
interface ProfileCardProps {
  userId: string;
}

export const ProfileCard: React.FC<ProfileCardProps> = ({ userId }) => {
  const { profile, loading, error } = useMirrorProfile(userId);

  if (loading) return <div className="loading">Loading profile…</div>;
  if (error || !profile)
    return <div className="error">Failed to load profile</div>;

  return (
    <div className="profile-card">
      <div className="profile-header">
        <h2>{profile.user_id}</h2>
        <div className="tone-label">{profile.preferred_tone}</div>
      </div>

      {profile.tensions_summary.length > 0 && (
        <section className="tensions-section">
          <h4>Tensions Held</h4>
          <ul className="tension-list">
            {profile.tensions_summary.map((tension, idx) => (
              <li key={idx} className="tension-item">
                <div className="tension-label">{tension.label}</div>
                <div className="tension-meter">
                  <div
                    className="tension-bar"
                    data-strength={tension.strength}
                  />
                </div>
              </li>
            ))}
          </ul>
        </section>
      )}

      {profile.regression_markers.length > 0 && (
        <section className="loops-section">
          <h4>Recursive Patterns</h4>
          <ul className="loop-list">
            {profile.regression_markers.map((loop, idx) => (
              <li key={idx} className="loop-item">
                <span className="loop-icon">↻</span>
                <span>{loop.loop}</span>
              </li>
            ))}
          </ul>
        </section>
      )}

      {profile.emotional_signature && (
        <section className="emotional-section">
          <h4>Emotional Signature</h4>
          <div className="emotional-summary">
            {profile.emotional_signature.average_valence !== undefined &&
              profile.emotional_signature.average_valence !== null && (
              <div className="stat">
                <span>Valence:</span>
                <span className="value">
                  {(profile.emotional_signature.average_valence * 100).toFixed(0)}%
                </span>
              </div>
            )}
            {profile.emotional_signature.average_arousal !== undefined &&
              profile.emotional_signature.average_arousal !== null && (
              <div className="stat">
                <span>Arousal:</span>
                <span className="value">
                  {(profile.emotional_signature.average_arousal * 100).toFixed(0)}%
                </span>
              </div>
            )}
            {profile.emotional_signature.recent_primary_emotions &&
              profile.emotional_signature.recent_primary_emotions.length > 0 && (
              <div className="stat">
                <span>Recent:</span>
                <span className="value">
                  {profile.emotional_signature.recent_primary_emotions.join(", ")}
                </span>
              </div>
            )}
          </div>
        </section>
      )}

      <div className="profile-meta">
        <small>Openness: {(profile.openness_level * 100).toFixed(0)}%</small>
      </div>
    </div>
  );
};

/**
 * HealthIndicator Component
 * 
 * Shows system status and provider availability.
 * 
 * Usage:
 * ```tsx
 * <HealthIndicator />
 * ```
 */
export const HealthIndicator: React.FC = () => {
  const { health, loading } = useMirrorHealth();

  if (loading || !health) return null;

  const statusClass = `status-${health.status}`;
  const iconMap = {
    ok: "✓",
    degraded: "⚠",
    down: "✕",
  };

  return (
    <div className={`health-indicator ${statusClass}`}>
      <span className="status-icon">{iconMap[health.status]}</span>

      <div className="status-info">
        <div className="status-text">
          {health.status === "ok" && "All systems operational"}
          {health.status === "degraded" && "Some services degraded"}
          {health.status === "down" && "System offline"}
        </div>

        {health.local_models_available && (
          <div className="local-available">Local models available</div>
        )}

        <div className="provider-list">
          {Object.entries(health.providers).map(([provider, available]) => (
            <span
              key={provider}
              className={`provider-badge ${available ? "available" : "unavailable"}`}
            >
              {provider} {available ? "✓" : "✕"}
            </span>
          ))}
        </div>
      </div>
    </div>
  );
};

/**
 * MirrorXApp Component
 * 
 * Complete app layout integrating all components.
 * 
 * Usage:
 * ```tsx
 * <MirrorXApp userId="user-123" />
 * ```
 */
interface MirrorXAppProps {
  userId: string;
}

export const MirrorXApp: React.FC<MirrorXAppProps> = ({ userId }) => {
  const [selectedThreadId, setSelectedThreadId] = useState<string | undefined>();
  const [activeTab, setActiveTab] = useState<"reflect" | "threads" | "profile">("reflect");

  return (
    <div className="mirrorx-app">
      <header className="app-header">
        <h1>MirrorX</h1>
        <HealthIndicator />
      </header>

      <div className="app-content">
        <nav className="app-nav">
          <button
            className={`nav-btn ${activeTab === "reflect" ? "active" : ""}`}
            onClick={() => setActiveTab("reflect")}
          >
            Reflect
          </button>
          <button
            className={`nav-btn ${activeTab === "threads" ? "active" : ""}`}
            onClick={() => setActiveTab("threads")}
          >
            Threads
          </button>
          <button
            className={`nav-btn ${activeTab === "profile" ? "active" : ""}`}
            onClick={() => setActiveTab("profile")}
          >
            Profile
          </button>
        </nav>

        <main className="app-main">
          {activeTab === "reflect" && (
            <ReflectScreen
              userId={userId}
              initialConversationId={selectedThreadId}
            />
          )}

          {activeTab === "threads" && (
            <ThreadListView
              userId={userId}
              onSelectThread={(id) => {
                setSelectedThreadId(id);
                setActiveTab("reflect");
              }}
            />
          )}

          {activeTab === "profile" && <ProfileCard userId={userId} />}
        </main>
      </div>
    </div>
  );
};

// Export for use in other files
export default MirrorXApp;
