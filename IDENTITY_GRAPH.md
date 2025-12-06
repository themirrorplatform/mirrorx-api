# MirrorX Identity Graph System

## Overview

The Identity Graph is MirrorX's **philosophical memory system** that transforms reflections into a living, evolving model of the user's identity.

Unlike traditional RAG or vector search, this system:
- **Tracks tensions** (paradoxes and conflicts) as they intensify, soften, or resolve
- **Detects loops** (recurring patterns) and counts how often they appear
- **Maps beliefs** as they're stated, questioned, reframed, or rejected
- **Links everything** to show which reflections touched which identity nodes
- **Builds snapshots** of "who the user is right now"

This is what makes MirrorX actually **remember**.

---

## Architecture

### Three-Layer System

```
┌─────────────────────────────────────────────────────────────┐
│ LAYER 1: ANALYTICS (per-reflection data)                   │
│  - mirrorx_emotion_snapshots                                │
│  - mirrorx_semantic_analyses                                │
│  - mirrorx_logic_maps                                       │
│  - mirrorx_tone_decisions                                   │
│  - mirrorx_grounding_contexts                               │
└─────────────────────────────────────────────────────────────┘
                           ↓
┌─────────────────────────────────────────────────────────────┐
│ LAYER 2: IDENTITY GRAPH (evolving over time)               │
│  - mirrorx_tensions (paradoxes, conflicts)                  │
│  - mirrorx_loops (recurring patterns)                       │
│  - mirrorx_beliefs (stories about self/world)               │
│                                                             │
│  + Link tables showing which reflections touched what       │
└─────────────────────────────────────────────────────────────┐
                           ↓
┌─────────────────────────────────────────────────────────────┐
│ LAYER 3: IDENTITY SNAPSHOT (current state)                 │
│  - mirrorx_identity_snapshots_v2                            │
│  - Dominant tension, big question, emotional baseline       │
│  - Oscillation pattern, stats                               │
└─────────────────────────────────────────────────────────────┘
```

---

## Database Schema

### Core Tables

#### `mirrorx_reflections`
Every interaction = one row
- `input_text`: What user said
- `mirrorback_text`: What MirrorX reflected back
- `has_grounding`, `is_regression`, `is_breakthrough`: Quick flags

#### `mirrorx_tensions`
Named paradoxes and conflicts
- `label`: "control vs surrender"
- `type`: paradox | conflict | identity | goal
- `pole_a`, `pole_b`: The two sides
- `strength`: 0-1, how central this is
- `resolved_at`: NULL if still active

#### `mirrorx_loops`
Recurring patterns
- `name`: "chasing certainty"
- `occurrence_count`: How many times detected
- `active`: TRUE if still happening
- `last_detected_at`: Most recent reflection

#### `mirrorx_beliefs`
Stories user tells
- `text`: "I'm always behind"
- `status`: stated | implied | questioned | shifted | rejected
- `importance`: 0-1, how central
- `first_seen_reflection_id`, `last_seen_reflection_id`: Timeline

### Link Tables

#### `mirrorx_reflection_tensions`
Which reflections touched which tensions
- `role`: touched | intensified | softened | resolved

#### `mirrorx_reflection_loops`
Which reflections detected which loops
- `status`: detected | reinforced | weakened | broken

#### `mirrorx_reflection_beliefs`
Which reflections mentioned which beliefs
- `status`: stated | questioned | softened | reframed | rejected

### Identity Snapshot

#### `mirrorx_identity_snapshots_v2`
One row per user, rebuilt after each reflection
- `dominant_tension_id`: Most active tension
- `dominant_loop_id`: Most frequent loop
- `current_big_question`: Overarching question they're wrestling with
- `emotional_baseline`: Avg valence, recent emotions (JSONB)
- `oscillation_pattern`: Which poles they swing between (JSONB)
- `stats`: Total reflections, days active, etc. (JSONB)

---

## How IdentityDelta Works

### The Delta Structure

After each reflection, OpenAI computes an `IdentityDelta`:

```json
{
  "new_tensions": [
    {
      "label": "control vs surrender",
      "type": "paradox",
      "pole_a": "control",
      "pole_b": "surrender"
    }
  ],
  "intensified_tensions": ["self-doubt vs ambition"],
  "softened_tensions": ["safety vs expansion"],
  "resolved_tensions": [],

  "new_loops": ["chasing certainty"],
  "reinforced_loops": ["self-criticism"],
  "weakened_loops": ["over-explaining"],
  "broken_loops": [],

  "new_beliefs": ["I can revisit things without failing"],
  "softened_beliefs": ["I'm always behind"],
  "reframed_beliefs": [
    {
      "from": "Success means certainty",
      "to": "Success can include uncertainty"
    }
  ],
  "rejected_beliefs": ["I must control everything"]
}
```

### SQL Application

The delta is applied via `apply_identity_delta()` stored procedure:

1. **Tensions**
   - `new_tensions` → INSERT new rows, set `strength=0.5`
   - `intensified_tensions` → UPDATE `strength = strength + 0.1` (cap at 1.0)
   - `softened_tensions` → UPDATE `strength = strength - 0.1` (floor at 0)
   - `resolved_tensions` → UPDATE `resolved_at = NOW()`, `strength = 0`
   - Create links in `mirrorx_reflection_tensions`

2. **Loops**
   - `new_loops` → INSERT new rows, set `occurrence_count=1`
   - `reinforced_loops` → UPDATE `occurrence_count = occurrence_count + 1`
   - `weakened_loops` → UPDATE `occurrence_count = occurrence_count - 1`
   - `broken_loops` → UPDATE `active = FALSE`
   - Create links in `mirrorx_reflection_loops`

3. **Beliefs**
   - `new_beliefs` → INSERT new rows, set `status='stated'`
   - `softened_beliefs` → UPDATE `importance = importance - 0.1`
   - `reframed_beliefs` → UPDATE old belief `status='shifted'`, INSERT new belief
   - `rejected_beliefs` → UPDATE `status='rejected'`, `importance=0`
   - Create links in `mirrorx_reflection_beliefs`

4. **Rebuild Snapshot**
   - Find dominant tension (highest strength)
   - Find dominant loop (highest occurrence_count)
   - Calculate emotional baseline (avg valence from last 10 reflections)
   - Detect oscillation pattern (tensions with two poles that keep swinging)
   - Update `mirrorx_identity_snapshots_v2`

---

## What This Enables

### 1. MirrorX Actually Remembers

**Before (with simple snapshots):**
- User: "I feel stuck again"
- MirrorX: *generic reflection about feeling stuck*

**After (with identity graph):**
- User: "I feel stuck again"
- MirrorX: "This is the **fourth time** you've used the word 'stuck.' The pattern around 'chasing certainty' keeps returning—you notice that?"

### 2. Contradictions Become Trackable

**Scenario:**
- Reflection 1: "I want to take risks"
- Reflection 5: "I need everything to be safe"

**System detects:**
- New tension: "risk vs safety" (conflict type)
- Links both reflections to this tension
- Tone decision becomes: **direct, medium, paradox**
- MirrorX: "You said you wanted risk five reflections ago. Now you're asking for safety. What's alive in that swing?"

### 3. Loops Get Counted and Named

**Scenario:**
- User keeps saying "I'm behind everyone else" in different words
- System increments `occurrence_count` on the loop
- After 4-5 occurrences, tone shifts to **direct**
- MirrorX: "You've circled back to this—'being behind'—at least five times now. It's a loop, not a fact. What would it mean to let go of tracking your position?"

### 4. Beliefs Evolve Visibly

**Timeline:**
- Week 1: "Success means having certainty"
- Week 3: Semantic analysis detects questioning this
- Week 5: Reframed to "Success can include uncertainty"
- Link table shows the journey across reflections

**MirrorX can say:**
- "You used to believe X. Now you're saying Y. How does that shift feel?"

### 5. Oscillation Becomes Visible

**Pattern:**
- User swings between "I need control" and "I need to let go"
- Identity snapshot tracks this as `oscillation_pattern: ["control", "surrender"]`
- Tone decision uses this to avoid pushing one pole
- MirrorX: "You move between control and surrender often. Both feel true for you?"

---

## Code Flow

### On Each Reflection

```python
# 1. User submits reflection
user_input = "I feel stuck in the same patterns again"

# 2. Conductor runs 8-step pipeline
result = await conductor.handle_reflection(user_id, user_input)

# Result contains:
# - mirrorback (final response)
# - bundle (emotion, semantic, logic, tone, grounding)
# - identity_updated (IdentitySnapshot)

# 3. OpenAI computes identity delta
delta = await compute_identity_delta(
    identity=current_identity,
    text=user_input,
    final_mirrorback=result.mirrorback,
    semantic=bundle.semantic,
    logic=bundle.logic,
    emotion=bundle.emotion
)

# Delta contains:
# - new_tensions, intensified_tensions, softened_tensions, resolved_tensions
# - new_loops, reinforced_loops, weakened_loops, broken_loops
# - new_beliefs, softened_beliefs, reframed_beliefs, rejected_beliefs

# 4. Apply delta to database via SQL procedure
apply_identity_delta_to_db(
    supabase,
    reflection_id,
    user_id,
    delta,
    bundle
)

# This SQL procedure:
# - Inserts analytics (emotion, semantic, logic, tone, grounding)
# - Applies delta (tensions, loops, beliefs)
# - Creates link tables
# - Rebuilds identity snapshot
```

### On Next Reflection

```python
# 1. Get identity context from database
context = get_identity_context_from_db(supabase, user_id)

# Context contains:
# - tensions: ["control vs surrender", "certainty vs flow"]
# - loops: ["chasing certainty (x5)", "self-criticism (x3)"]
# - beliefs: ["I'm always behind", "Success means certainty"]
# - last_reflections: [last 5 mirrorbacks]
# - big_question: "Why does it matter if I succeed?"

# 2. Pass to conductor
# Conductor uses this to inform:
# - Semantic merge: "Is this a recurring theme?"
# - Logic map: "Is this a contradiction with past beliefs?"
# - Tone decision: "Heavy loops detected → direct tone"
# - Claude prompt: "User keeps returning to X"
```

---

## Querying the Identity Graph

### Active Tensions for a User
```sql
SELECT label, pole_a, pole_b, strength
FROM mirrorx_tensions
WHERE user_id = $1
  AND resolved_at IS NULL
ORDER BY strength DESC;
```

### When a Loop Last Appeared
```sql
SELECT l.name, l.occurrence_count, l.last_detected_at
FROM mirrorx_loops l
WHERE l.user_id = $1
  AND l.active = TRUE
ORDER BY l.last_detected_at DESC;
```

### Belief Evolution Timeline
```sql
SELECT
  b.text,
  b.status,
  r.created_at,
  rb.status AS link_status
FROM mirrorx_beliefs b
JOIN mirrorx_reflection_beliefs rb ON rb.belief_id = b.id
JOIN mirrorx_reflections r ON r.id = rb.reflection_id
WHERE b.user_id = $1
  AND b.text LIKE '%success%'
ORDER BY r.created_at ASC;
```

### Which Reflections Intensified a Tension
```sql
SELECT
  r.input_text,
  r.mirrorback_text,
  r.created_at,
  rt.role
FROM mirrorx_reflections r
JOIN mirrorx_reflection_tensions rt ON rt.reflection_id = r.id
JOIN mirrorx_tensions t ON t.id = rt.tension_id
WHERE t.user_id = $1
  AND t.label = 'control vs surrender'
  AND rt.role = 'intensified'
ORDER BY r.created_at DESC;
```

---

## What This Gives You That No Other AI Has

### 1. Philosophical Memory
Not "the user likes X" (like OpenAI Memory).
But "the user oscillates between X and Y, has believed Z for 3 weeks, and loops back to A every time."

### 2. Temporal Identity
Not a static profile.
But an **evolving graph** that shows **when** tensions resolved, **when** loops broke, **how** beliefs shifted.

### 3. Contradiction Tracking
The system doesn't smooth over contradictions.
It **names them**, **tracks them**, and uses them to inform tone and response.

### 4. Pattern Detection
The system sees:
- "This is the 5th time you've said this"
- "You've never resolved this tension"
- "You used to believe X, now you believe Y"
- "You swing between A and B but never settle"

### 5. No Advice, Ever
The system tracks identity **without prescribing change**.
It mirrors evolution without claiming to know the "right" answer.

---

## Migration Path

### 1. Run Migrations
```bash
psql $DATABASE_URL -f migrations/002_identity_graph_schema.sql
psql $DATABASE_URL -f migrations/003_identity_delta_procedures.sql
```

### 2. Ensure Users Exist
```python
from identity_graph import ensure_user_exists
ensure_user_exists(supabase, user_id)
```

### 3. Create Reflection Records
```python
from identity_graph import create_reflection_record
reflection_id = create_reflection_record(
    supabase,
    user_id,
    input_text,
    mirrorback_text
)
```

### 4. Apply Delta After Conductor
```python
from identity_graph import apply_identity_delta_to_db

# After conductor runs:
apply_identity_delta_to_db(
    supabase,
    reflection_id,
    user_id,
    delta,
    bundle
)
```

### 5. Retrieve Context Before Next Reflection
```python
from identity_graph import get_identity_context_from_db

context = get_identity_context_from_db(supabase, user_id)
# Use context in conductor
```

---

## Future Enhancements

- **Visual identity graph**: Show nodes and edges in UI
- **Tension heatmap**: Visualize which tensions are most active
- **Loop timeline**: Show when loops appeared and broke
- **Belief evolution graph**: Trace how beliefs shifted over time
- **Multi-user patterns**: Find common tensions across users
- **Predictive analysis**: "Based on your pattern, you might be heading toward..."

---

## Why This Matters

Traditional AI memory systems store facts:
- "User prefers dark mode"
- "User works as an engineer"
- "User mentioned their dog"

MirrorX stores **identity**:
- "User oscillates between control and surrender"
- "User keeps looping back to 'being behind'"
- "User used to believe success meant certainty, now questions that"
- "User has resolved their tension around 'safety vs growth'"

This is **philosophical memory**.
This is what makes MirrorX truly reflective.
