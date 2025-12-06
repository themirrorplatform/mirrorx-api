// src/api/mirrorx.ts
export interface MirrorbackResponse {
  mirrorback: string;
  reflection: string;
  reflection_id: string;
  conversation_id: string | null;
  created_at: string;
  tensions?: any[];
  loops?: any[];
  evolution_signals?: any[];
  emotional_state?: Record<string, any>;
  [key: string]: any;
}

const API_BASE =
  import.meta.env.VITE_MIRRORX_API_BASE || "http://127.0.0.1:8000";

export async function sendReflection(params: {
  userId: string;
  text: string;
  conversationId?: string | null;
  offlineOnly?: boolean;
}): Promise<MirrorbackResponse> {
  const res = await fetch(`${API_BASE}/mirrorback`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      user_id: params.userId,
      text: params.text,
      conversation_id: params.conversationId ?? null,
      offline_only: params.offlineOnly ?? false,
    }),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`MirrorX error ${res.status}: ${text}`);
  }

  return res.json();
}

export async function getUserHistory(userId: string): Promise<any> {
  const res = await fetch(`${API_BASE}/api/user/${userId}/history`);
  
  if (!res.ok) {
    const text = await res.text();
    throw new Error(`History error ${res.status}: ${text}`);
  }
  
  return res.json();
}
