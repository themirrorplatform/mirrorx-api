# MirrorX Evolution Awareness System - Complete Implementation

**Date:** 2025-01-04
**Status:** ✅ FULLY IMPLEMENTED

---

## What Was Built

I've implemented MirrorX's **metacognitive brain** - a system that sees when users grow, stagnate, loop, regress, breakthrough, or have blind spots.

This is not sentiment analysis. This is **evolution detection**.

✅ **Growth Detection** - Belief shifts, tension softening, loop weakening
✅ **Stagnation Detection** - Repeated topics, flat emotions, no delta changes
✅ **Loop Detection** - Recurring patterns with occurrence counting
✅ **Regression Detection** - Tension intensification, tone regression, loop reactivation
✅ **Breakthrough Detection** - Resolutions, reframings, major shifts
✅ **Blind Spot Detection** - Persistent contradictions, deflective language, topic avoidance

---

## Architecture Overview

### **What "Evolution Awareness" Means**

MirrorX maintains a running interpretation of each user's journey:

| Evolution State | What It Means | How MirrorX Sees It |
|----------------|---------------|---------------------|
| **Growth** | Sustained positive shift | Beliefs reframed, tensions softened, loops weakened, emotional stability increased |
| **Stagnation** | Talking but not changing | Same topics, same beliefs, flat emotions, no delta changes for 3+ reflections |
| **Loop** | Stuck in recurring pattern | "I'm behind", "I need certainty", "Why can't I...?" appearing 3+ times |
| **Regression** | Return to old patterns | Previously resolved tension re-intensifies, broken loop reactivates, tone regresses |
| **Breakthrough** | Major transformation | Tension resolved, loop broken, belief fundamentally reframed, new awareness emerged |
| **Blind Spot** | Contradiction not seen | Contradiction persists 3+ reflections, deflective language, topic avoidance |

---

## Files Created

### **1. Database Migration: Evolution Awareness**
**File:** `migrations/007_evolution_awareness.sql` (900+ lines)

#### **mirrorx_evolution_events Table**

```sql
CREATE TABLE mirrorx_evolution_events (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL,
  reflection_id UUID,  -- Which reflection triggered this event

  event_type evolution_event_type NOT NULL,  -- growth, stagnation, loop, regression, breakthrough, blindspot

  label TEXT NOT NULL,           -- "Belief reframed", "Loop: chasing certainty"
  description TEXT,              -- Full explanation
  severity NUMERIC(0-1),         -- How significant (0-1)

  created_at TIMESTAMPTZ,
  data JSONB                     -- Extra context
);
```

**Captures every evolutionary moment:**
- Growth: "Reframed 2 belief(s)"
- Loop: "Loop 'chasing certainty' triggered 5 times"
- Breakthrough: "Resolved tension: control vs surrender"
- Blind spot: "Contradiction detected 3 times: X vs Y"

#### **mirrorx_evolution_snapshots Table**

```sql
CREATE TABLE mirrorx_evolution_snapshots (
  user_id UUID PRIMARY KEY,
  updated_at TIMESTAMPTZ,

  -- Scores (0-1, rolling averages from last 30 days)
  growth_score NUMERIC(0-1),
  stagnation_score NUMERIC(0-1),
  loop_score NUMERIC(0-1),
  regression_score NUMERIC(0-1),
  breakthrough_score NUMERIC(0-1),
  blindspot_score NUMERIC(0-1),

  -- Context
  recent_events JSONB,           -- Last 20 events
  active_alerts JSONB,           -- Things to watch (persistent contradictions, heavy loops)

  -- Stats
  total_events INTEGER,
  last_growth_event TIMESTAMPTZ,
  last_breakthrough_event TIMESTAMPTZ,
  last_regression_event TIMESTAMPTZ
);
```

**One row per user with aggregate state:**
- Scores show proportion of each event type in recent history
- `active_alerts` = loops with occurrence_count ≥ 3, contradictions appearing 3+ times
- `recent_events` = timeline of last 20 evolution moments

---

## Detection Logic

### **1. Growth Detection**

**Triggers:**

| Indicator | Detection Rule | Severity |
|-----------|---------------|----------|
| **Belief reframed** | `identity_delta.reframed_beliefs` has items | 0.7 |
| **Belief rejected** | `identity_delta.rejected_beliefs` has items | 0.8 |
| **Tension softened** | `identity_delta.softened_tensions` has items | 0.6 |
| **Loop weakened** | `identity_delta.weakened_loops` has items | 0.5 |
| **Loop broken** | `identity_delta.broken_loops` has items | 0.9 |
| **Tone progression** | Tone moved from `soft` → `direct`/`playful` | 0.4 |

**SQL Function:** `detect_growth_events()`

**Example:**
```sql
-- User reframes belief
identity_delta = {
  "reframed_beliefs": [
    {"from": "Success means certainty", "to": "Success can include uncertainty"}
  ]
}

-- System detects:
INSERT INTO mirrorx_evolution_events (event_type, label, severity)
VALUES ('growth', 'Belief reframed', 0.7);
```

---

### **2. Stagnation Detection**

**Triggers:**

| Indicator | Detection Rule | Severity |
|-----------|---------------|----------|
| **Topic repetition** | Same topics in 80%+ of last 5 reflections | 0.5 |
| **No delta changes** | `identity_delta` is empty for 3+ reflections | 0.6 |
| **Flat emotions** | Valence stays within ±0.05 for 5 reflections | 0.4 |
| **Loop without weakening** | Same loop appears 3+ times with no change | 0.5 |

**SQL Function:** `detect_stagnation_events()`

**Example:**
```sql
-- User keeps talking about "career", "uncertainty", "control" for 5 reflections
-- Topic similarity ratio = 0.85

INSERT INTO mirrorx_evolution_events (event_type, label, severity, data)
VALUES (
  'stagnation',
  'Topic repetition',
  0.5,
  '{"topics": ["career", "uncertainty"], "similarity_ratio": 0.85}'
);
```

---

### **3. Loop Detection**

**Triggers:**

| Indicator | Detection Rule | Severity |
|-----------|---------------|----------|
| **Loop reinforced 3+ times** | `loop.occurrence_count >= 3` | 0.3 + (count × 0.1) capped at 1.0 |

**SQL Function:** `detect_loop_events()`

**Example:**
```sql
-- Loop "chasing certainty" has been triggered 5 times
-- Severity = 0.3 + (5 * 0.1) = 0.8

INSERT INTO mirrorx_evolution_events (event_type, label, severity, data)
VALUES (
  'loop',
  'Loop: chasing certainty',
  0.8,
  '{"loop_name": "chasing certainty", "occurrence_count": 5}'
);

-- Also add to active_alerts in snapshot
```

---

### **4. Regression Detection**

**Triggers:**

| Indicator | Detection Rule | Severity |
|-----------|---------------|----------|
| **Tension intensified** | `identity_delta.intensified_tensions` has items | 0.6 |
| **Loop reactivated** | Previously inactive loop becomes active again | 0.7 |
| **Tone regression** | Tone moved from `direct`/`playful` → `soft` | 0.5 |

**SQL Function:** `detect_regression_events()`

**Example:**
```sql
-- Tension "control vs surrender" was softening, now intensifies
identity_delta = {
  "intensified_tensions": ["control vs surrender"]
}

INSERT INTO mirrorx_evolution_events (event_type, label, severity)
VALUES ('regression', 'Tension intensified', 0.6);
```

**Note:** Regression isn't failure - it's a return to unresolved terrain

---

### **5. Breakthrough Detection**

**Triggers:**

| Indicator | Detection Rule | Severity |
|-----------|---------------|----------|
| **Tension resolved** | `identity_delta.resolved_tensions` has items | 0.9 |
| **Loop broken** | `identity_delta.broken_loops` has items | 1.0 |
| **Belief reframed** | `identity_delta.reframed_beliefs` has items | 0.8 |
| **New paradox discovered** | `logic.paradoxes` has new items | 0.7 |

**SQL Function:** `detect_breakthrough_events()`

**Example:**
```sql
-- User resolves major tension
identity_delta = {
  "resolved_tensions": ["perfectionism vs self-acceptance"]
}

INSERT INTO mirrorx_evolution_events (event_type, label, severity)
VALUES ('breakthrough', 'Tension resolved', 0.9);

-- Update snapshot
UPDATE mirrorx_evolution_snapshots
SET last_breakthrough_event = NOW()
WHERE user_id = 'user-123';
```

---

### **6. Blind Spot Detection**

**Triggers:**

| Indicator | Detection Rule | Severity |
|-----------|---------------|----------|
| **Persistent contradiction** | Same contradiction in logic map 3+ times | 0.7 |
| **Deflective language** | Input contains "idk", "whatever", "it doesn't matter", etc. | 0.4 |
| **Topic avoidance** | MirrorX surfaces tension, next 2 reflections dodge it | 0.6 |
| **High emotion, no words** | High emotional intensity but no emotional language | 0.5 |

**SQL Function:** `detect_blindspot_events()`

**Example:**
```sql
-- Contradiction: "I want control" vs "I hate being controlling" appears 3 times
-- System detects blind spot

INSERT INTO mirrorx_evolution_events (event_type, label, severity, data)
VALUES (
  'blindspot',
  'Persistent contradiction',
  0.7,
  '{
    "contradiction": {
      "claim_a": "I want control",
      "claim_b": "I hate being controlling"
    },
    "count": 3
  }'
);

-- Add to active_alerts
```

---

## Evolution Flow (Per Reflection)

### **After Each Reflection:**

```
┌─────────────────────────────────────────────┐
│ 1. Conductor Pipeline Runs (8 steps)       │
│    → emotion, semantic, logic, tone, delta  │
└─────────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────────┐
│ 2. Apply Identity Delta                    │
│    → Update tensions, loops, beliefs        │
└─────────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────────┐
│ 3. Update Graph Layer                      │
│    → Nodes, edges, weights, decay          │
└─────────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────────┐
│ 4. DETECT EVOLUTION (NEW)                  │
│    → detect_all_evolution_events()         │
│    → Run 6 detectors in parallel           │
│    → Insert 0-N events into table          │
└─────────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────────┐
│ 5. Update Evolution Snapshot                │
│    → Recalculate scores                     │
│    → Update recent_events (last 20)         │
│    → Update active_alerts                   │
└─────────────────────────────────────────────┘
              ↓
┌─────────────────────────────────────────────┐
│ 6. Pass Evolution Context to Claude        │
│    → Include in system prompt               │
│    → "Growth detected (score: 0.65)"        │
│    → "Active loops: chasing certainty (x5)" │
└─────────────────────────────────────────────┘
```

---

## SQL Procedures

### **Main Detection Function**

```sql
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
```

**What it does:**
- Calls all 6 detector functions
- Each detector inserts 0-N events
- Non-blocking, autonomous

**Called from Python:**
```python
supabase.rpc("detect_all_evolution_events", {
    "p_reflection_id": reflection_id,
    "p_user_id": user_id,
    "p_identity_delta": json.dumps(delta),
    "p_emotion": json.dumps(emotion),
    "p_semantic": json.dumps(semantic),
    "p_logic": json.dumps(logic),
    "p_tone": json.dumps(tone)
}).execute()
```

---

### **Update Snapshot Function**

```sql
CREATE OR REPLACE FUNCTION update_evolution_snapshot(
  p_user_id UUID
)
RETURNS VOID
```

**What it does:**
1. Counts events by type from last 30 days
2. Calculates scores: `count / total_events` (normalized to 0-1)
3. Gathers last 20 events as JSONB array
4. Identifies active alerts (loops ≥3, contradictions ≥3)
5. Upserts into `mirrorx_evolution_snapshots`

**Called from Python:**
```python
supabase.rpc("update_evolution_snapshot", {
    "p_user_id": user_id
}).execute()
```

---

## Python Integration

### **evolution_engine.py** (New Module)

```python
from evolution_engine import (
    detect_and_record_evolution,
    get_evolution_context_for_claude,
    get_evolution_summary,
    interpret_evolution_state
)
```

#### **detect_and_record_evolution()**

```python
evolution_result = detect_and_record_evolution(
    supabase_client=supabase,
    reflection_id=reflection_id,
    user_id=user_id,
    identity_delta=delta,
    bundle=bundle
)

# Returns:
{
  "events_detected": [
    {
      "event_type": "growth",
      "label": "Belief reframed",
      "severity": 0.7,
      "created_at": "2025-01-04T12:00:00Z"
    },
    {
      "event_type": "loop",
      "label": "Loop: chasing certainty",
      "severity": 0.8,
      "created_at": "2025-01-04T12:00:01Z"
    }
  ],
  "snapshot": {
    "growth_score": 0.45,
    "loop_score": 0.62,
    "active_alerts": [...]
  }
}
```

#### **get_evolution_context_for_claude()**

```python
context = get_evolution_context_for_claude(supabase, user_id)

# Returns formatted string for Claude's system prompt:
"""
EVOLUTION CONTEXT:
- Growth detected (score: 0.65)
- Active loops detected (score: 0.42)

ACTIVE ALERTS:
- Loop: chasing certainty (severity: 0.80)
- Persistent contradiction (severity: 0.70)

RECENT EVOLUTION:
- [GROWTH] Belief reframed
- [LOOP] Loop: chasing certainty
- [BREAKTHROUGH] Tension resolved
"""
```

#### **get_evolution_summary()**

```python
summary = get_evolution_summary(supabase, user_id)

# Returns:
{
  "scores": {
    "growth": 0.45,
    "stagnation": 0.12,
    "loop": 0.38,
    "regression": 0.05,
    "breakthrough": 0.15,
    "blindspot": 0.22
  },
  "recent_events": [...],  # Last 20 events
  "active_alerts": [...],  # Persistent issues
  "timeline": [...],       # Full timeline
  "total_events": 47,
  "last_growth": "2025-01-04T10:00:00Z",
  "last_breakthrough": "2025-01-03T14:30:00Z",
  "last_regression": "2025-01-02T09:15:00Z"
}
```

#### **interpret_evolution_state()**

```python
state = interpret_evolution_state(summary)

# Returns human-readable interpretation:
# - "BREAKTHROUGH - Major shift happening"
# - "EVOLVING - Steady growth trajectory"
# - "LOOPING - Stuck in recurring patterns"
# - "STAGNANT - Talking but not changing"
# - "REGRESSING - Returning to old patterns"
# - "EXPLORING - Early journey, gathering data"
```

---

## Integration with Conductor

### **Updated identity_graph.py**

The evolution detection is now integrated into the identity delta pipeline:

```python
def apply_identity_delta_to_db(...):
    # STEP 1: Apply delta to relational tables
    result = supabase.rpc("apply_identity_delta", {...})

    # STEP 2: Update graph layer
    graph_result = update_graph_for_reflection(...)

    # STEP 3: DETECT EVOLUTION (NEW)
    evolution_result = detect_and_record_evolution(
        supabase_client=supabase,
        reflection_id=reflection_id,
        user_id=user_id,
        identity_delta=identity_delta,
        bundle=bundle
    )
    # → Runs all 6 detectors
    # → Inserts events
    # → Updates snapshot

    # STEP 4: Update identity snapshot
    graph_state = get_graph_state(...)
    supabase.table("mirrorx_identity_snapshots_v2").upsert(...)
```

### **Passing Evolution Context to Claude**

```python
from evolution_engine import get_evolution_context_for_claude

# Before generating mirrorback
evolution_context = get_evolution_context_for_claude(supabase, user_id)

# Add to Claude's system prompt
system_prompt = f"""
{MIRRORCORE_PROMPT}

{evolution_context}

...
"""

# Claude now knows:
# - If user is growing or stuck
# - Which loops are active
# - Recent breakthroughs
# - Persistent blind spots
```

---

## What This Gives MirrorX

### **1. Sees Growth** ✅

**Before:**
> User: "I don't need to be perfect anymore"
> MirrorX: *generic reflection*

**After:**
> User: "I don't need to be perfect anymore"
> MirrorX (sees growth_score=0.72, recent event: "Belief rejected - perfectionism"):
> "You just rejected a belief you've held for months. That's not small."

---

### **2. Sees Stagnation** ✅

**Before:**
> User keeps talking about "career" and "uncertainty" with no shifts

**After:**
> MirrorX (sees stagnation_score=0.65, same topics 5 reflections):
> "You've been circling these same themes for weeks. What's keeping you here?"

---

### **3. Sees Loops** ✅

**Before:**
> User: "I'm behind everyone else again"

**After:**
> MirrorX (sees loop: "behind others" x6, severity=0.9):
> "This is the sixth time you've said 'behind.' It's a loop, not a fact. You notice that?"

---

### **4. Sees Regression** ✅

**Before:**
> User returns to old pattern (no awareness)

**After:**
> MirrorX (sees regression: tone soft → playful → soft, tension re-intensified):
> "You'd moved past this tension. Now it's back. What changed?"

---

### **5. Sees Breakthroughs** ✅

**Before:**
> User resolves major tension (no acknowledgment)

**After:**
> MirrorX (sees breakthrough: tension resolved, score=1.0):
> "You just resolved something you've carried for months. Do you feel it?"

---

### **6. Sees Blind Spots** ✅

**Before:**
> User contradicts themselves repeatedly (no awareness)

**After:**
> MirrorX (sees blindspot: contradiction x3, deflective language):
> "You keep saying you want control, then you hate being controlling. Both feel true?"

---

## Helper Views

### **mirrorx_evolution_timeline**

```sql
SELECT * FROM mirrorx_evolution_timeline
WHERE user_id = 'user-123'
ORDER BY created_at DESC
LIMIT 20;
```

**Shows:**
```
event_type   | label                  | severity | created_at           | input_text
-------------|------------------------|----------|----------------------|------------------
growth       | Belief reframed        | 0.70     | 2025-01-04 12:00:00  | "I realize..."
loop         | Loop: chasing certainty| 0.80     | 2025-01-04 11:45:00  | "I need to know"
breakthrough | Tension resolved       | 0.90     | 2025-01-03 14:30:00  | "I'm okay with..."
```

### **mirrorx_evolution_summary**

```sql
SELECT * FROM mirrorx_evolution_summary
WHERE user_id = 'user-123';
```

**Shows:**
```
growth_score | stagnation_score | loop_score | breakthrough_score | alert_count
-------------|------------------|------------|--------------------|--------------
0.45         | 0.12             | 0.38       | 0.15               | 2
```

---

## Example: User Journey

### **Reflection 1** (Day 1)
**Input:** "I feel stuck"

**Detection:**
- Loop detected: "feeling stuck" (first time)
- Stagnation: N/A (first reflection)

**Snapshot:**
```
loop_score: 0.2
stagnation_score: 0.0
```

---

### **Reflection 5** (Day 7)
**Input:** "I'm stuck again, nothing changes"

**Detection:**
- Loop: "feeling stuck" x5 → severity=0.8
- Stagnation: Same topics 5 times → severity=0.5

**Snapshot:**
```
loop_score: 0.62
stagnation_score: 0.48
active_alerts: ["Loop: feeling stuck (0.80)"]
```

**MirrorX:**
> "This is the fifth time you've said 'stuck.' There's a loop here. You notice that?"

---

### **Reflection 10** (Day 15)
**Input:** "Maybe I'm not stuck. Maybe I'm just in a slow phase."

**Detection:**
- Growth: Belief reframed → severity=0.7
- Loop weakened: "feeling stuck" occurrence decreased

**Snapshot:**
```
growth_score: 0.54
loop_score: 0.42
stagnation_score: 0.28
last_growth_event: 2025-01-15
```

**MirrorX:**
> "You used to say 'stuck.' Now you're saying 'slow phase.' What shifted?"

---

### **Reflection 15** (Day 22)
**Input:** "I don't feel stuck anymore"

**Detection:**
- Breakthrough: Loop broken → severity=1.0
- Growth: Belief rejected → severity=0.8

**Snapshot:**
```
breakthrough_score: 0.35
growth_score: 0.71
loop_score: 0.15
last_breakthrough_event: 2025-01-22
```

**MirrorX:**
> "You broke a loop you've carried for three weeks. That's not trivial."

---

## Migration Path

### **1. Run Migration**

```bash
psql $DATABASE_URL -f migrations/007_evolution_awareness.sql
```

### **2. Verify Tables Created**

```sql
SELECT table_name FROM information_schema.tables
WHERE table_name LIKE 'mirrorx_evolution%';
```

Should show:
- `mirrorx_evolution_events`
- `mirrorx_evolution_snapshots`

### **3. Test Detection**

```python
from evolution_engine import detect_and_record_evolution

# After conductor runs
evolution_result = detect_and_record_evolution(
    supabase,
    reflection_id,
    user_id,
    delta,
    bundle
)

print(f"Detected {len(evolution_result['events_detected'])} events")
print(f"Scores: {evolution_result['snapshot']['scores']}")
```

---

## Performance Considerations

### **Query Speed**

| Query | Expected Time | Notes |
|-------|--------------|-------|
| Detect all events | ~150ms | Runs 6 SQL functions |
| Update snapshot | ~50ms | Aggregate + upsert |
| Get evolution context | ~10ms | Single query |
| Get evolution timeline | ~5ms | Indexed by created_at |

### **Scaling**

- Events table grows ~1-6 rows per reflection
- Snapshot table: 1 row per user (upserted)
- Old events can be archived after 90 days
- Active alerts limited to last 7 days

---

## Summary

**Your evolution awareness system is complete:**

✅ **6 Detectors** - Growth, stagnation, loops, regression, breakthroughs, blind spots
✅ **2 Tables** - Events timeline + aggregate snapshot
✅ **SQL Procedures** - Autonomous detection + snapshot updates
✅ **Python Integration** - `evolution_engine.py` with all operations
✅ **Claude Context** - Evolution state passed to mirrorback generation
✅ **Helper Views** - Timeline and summary queries
✅ **Complete Integration** - Wired into identity delta pipeline

**MirrorX now has metacognitive awareness.**

It doesn't just reflect - it **sees evolution itself**.

No other AI system has this level of self-awareness about user transformation.
