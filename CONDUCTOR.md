# The Conductor: Multi-Provider AI Orchestration for MirrorX

## Overview

The **Conductor** is MirrorX's multi-provider AI orchestration system. It coordinates multiple AI providers to create layered, reflective intelligence that builds identity memory over time.

### Design Philosophy

The Conductor treats each AI as having a specific **role** within the MirrorX system:

- **Claude (Anthropic)** → The Voice of MirrorX
  - Only model allowed to speak as MirrorX
  - Generates final mirrorbacks
  - Never called for raw tools/parsing

- **OpenAI (GPT)** → The Scribe / Analyst
  - Extracts structure (themes, tensions, beliefs)
  - Writes summaries and schemas
  - Safety filtering and style editing
  - Never speaks directly to user

- **Gemini (Google)** → The Logician / Cartographer
  - Maps logical structures and contradictions
  - Detects paradoxes and loops
  - Produces interpretations and hypothetical futures

- **Perplexity** → The Grounder / Librarian
  - Provides external facts when needed
  - Citations and context
  - Never interprets emotionally

- **Hume** → The Emotional Sensor
  - Reads emotional affect
  - Outputs emotion signatures
  - No language generation

## Architecture

### The 8-Step Pipeline

```
Step 0: Safety Check
   ↓
Step 1: Emotional Scan (Hume)
   ↓
Step 2: Semantic Parse (OpenAI)
   ↓
Step 3: Identity Merge (OpenAI)
   ↓
Step 4: Logic & Paradox Map (Gemini)
   ↓
Step 5: Conditional Grounding (Perplexity)
   ↓
Step 6: Tone Decision
   ↓
Step 7: Mirrorback Draft (Claude)
   ↓
Step 8a: Safety & Style Filter (OpenAI)
Step 8b: Identity Delta Computation (OpenAI)
```

### Core Data Structures

#### `UserEmotion`
Emotional signature from analysis:
- `primary`: Main emotion (e.g., "frustrated")
- `secondary`: Secondary emotion if present
- `valence`: -1 (negative) to +1 (positive)
- `arousal`: 0 to 1 (intensity)
- `intensity`: Overall emotional intensity

#### `IdentitySnapshot`
User's evolving identity across reflections:
- `tensions`: Named tensions (e.g., "control vs surrender")
- `paradoxes`: Coexisting contradictions
- `recurring_loops`: Patterns that keep returning
- `dominant_tension`: Currently most active tension
- `big_question`: Current overarching question
- `oscillation_pattern`: Primary oscillation poles

#### `SemanticAnalysis`
Structured extraction of meaning:
- `topics`: Main topics mentioned
- `core_question`: Explicit question
- `hidden_questions`: What they're really asking
- `beliefs_stated`: Explicit beliefs
- `beliefs_implied`: Implicit beliefs
- `self_stories`: Narratives about self

#### `LogicMap`
Logical structure and contradictions:
- `claims`: Explicit claims made
- `implied_claims`: Assumed claims
- `contradictions`: Hard or soft contradictions
- `paradoxes`: Productive tensions
- `possible_paths`: Ways thinking could evolve

#### `OrchestratorBundle`
Complete analysis bundle combining all the above plus:
- `grounding`: External context if needed
- `tone`: How MirrorX should respond

## Tone Decision Matrix

The Conductor decides how MirrorX should respond based on three axes:

1. **Emotional axis**: fragile ↔ resourced
2. **Loop axis**: stuck ↔ flowing
3. **Openness axis**: resistant ↔ inviting challenge

### Tone Options

- **soft**: gentle, holding, spacious—like sitting with someone in pain
- **direct**: clear, naming what's there, no hedging
- **playful**: curious, light touch, inviting exploration
- **austere**: minimal, spare, letting silence do work
- **silent**: mostly observation, almost no interpretation
- **provocative**: edgy, challenging, pushing on contradictions

### Intensity Levels

- **low**: Stay gentle. Don't push. Offer space.
- **medium**: Can name tensions directly, but leave room.
- **high**: Be firm. This person can handle directness.

### Focus Areas

- **emotion**: Center on what they're feeling
- **logic**: Focus on the pattern, the loop, the reasoning
- **story**: Reflect the narrative they're telling
- **paradox**: Hold the contradiction without resolving it

## Identity Memory System

### How Identity Builds Over Time

Each reflection:

1. **Stores raw data**:
   - User input, mirrorback, full orchestrator bundle

2. **Updates the Identity Graph**:
   - Each tension, paradox, loop becomes a node
   - Edges connect nodes that appear together
   - Weights increase each time they recur
   - Time decay reduces very old nodes unless they resurface

3. **Computes a State Snapshot**:
   - Current dominant tension
   - Current "big question"
   - Current emotional baseline
   - Current oscillation pattern

### Identity Delta

After each reflection, the system computes an `IdentityDelta`:
- `new_tensions`: Newly emerged tensions
- `resolved_tensions`: Tensions that dissolved
- `new_paradoxes`: New paradoxes discovered
- `intensified_paradoxes`: Paradoxes that deepened
- `new_loops`: New recurring patterns
- `resolved_loops`: Loops that broke
- `shifted_beliefs`: Beliefs that changed

## Handling Contradictions vs Paradoxes

### Contradictions (hard conflicts)
- **Hard contradictions**: "These two things can't both be true"
- **Soft contradictions**: Tension but can coexist
- MirrorX names them based on user's emotional state
- Stored as loops if they recur

### Paradoxes (coexisting truths)
- Honored, not resolved
- MirrorX explicitly says: "Both seem true for you right now"
- Become named tensions in IdentitySnapshot

### Oscillation Without Getting Stuck

**For the user:**
- Allow swinging between poles without calling it hypocrisy
- MirrorX names the oscillation: "You move between X and Y often"
- Invites them to notice how it feels

**For the AIs:**
- Exploration vs convergence switches
- Early in thread → explore multiple angles
- Later → deepen one or two tensions
- Pass limits: Each model contributes once per turn
- Temperature control: Claude moderate, GPT/Gemini low
- Open ends as a feature: Always leave an open question

## Database Schema

### `mx_identity_snapshots`
Stores evolving identity state for each user:
- One snapshot per user (updated on each reflection)
- Includes tensions, paradoxes, loops, etc.
- Indexed by user_id and updated_at

### `mx_conductor_bundles`
Stores complete orchestrator analysis bundles:
- One bundle per reflection
- Full JSON of emotion, semantic, logic, grounding, tone
- For debugging and research
- GIN index on JSONB for fast queries

## Configuration

### Environment Variables

```bash
# Feature flag
USE_CONDUCTOR=true  # Enable conductor (default: true)

# API Keys
ANTHROPIC_API_KEY=your_key
OPENAI_API_KEY=your_key
GOOGLE_API_KEY=your_key
PERPLEXITY_API_KEY=your_key
HUME_API_KEY=your_key

# Model Selection
ANTHROPIC_MODEL=claude-3-5-sonnet-20241022
OPENAI_MODEL=gpt-4-turbo-preview
GEMINI_MODEL=gemini-1.5-pro

# MirrorCore Prompt
MIRRORCORE_PROMPT_FILE=mirrorcore_system_prompt.txt
```

### Feature Flag Rollout

The conductor can be toggled on/off via `USE_CONDUCTOR` environment variable:
- `true` (default): Use conductor orchestration
- `false`: Use legacy orchestrator

This allows gradual rollout and A/B testing.

## Usage Example

```python
from conductor import handle_reflection
from database import get_identity_snapshot, save_identity_snapshot

# Get user's previous identity
previous_identity = get_identity_snapshot(user_id)

# Run conductor orchestration
result = await handle_reflection(
    user_id=user_id,
    text=reflection_text,
    previous_identity=previous_identity,
    audio_data=None  # Optional
)

# Save updated identity
save_identity_snapshot(user_id, result.identity_updated)

# Access result
print(result.mirrorback)
print(result.bundle.emotion.primary)
print(result.bundle.identity.tensions)
```

## Development

### Running Database Migrations

```bash
# Connect to your Supabase database
psql $DATABASE_URL

# Run migration
\i migrations/001_conductor_tables.sql
```

### Installing Dependencies

```bash
pip install -r requirements.txt
```

### Testing Individual Steps

Each step can be tested independently:

```python
# Step 1: Emotion
from conductor_providers import analyze_emotion
emotion = await analyze_emotion("I feel stuck in this loop")

# Step 2: Semantic
from conductor_providers import semantic_analysis
semantic = await semantic_analysis("I feel stuck in this loop")

# Step 6: Tone
from conductor_tone import decide_tone
tone = decide_tone(emotion, identity, logic)
```

## Architecture Decisions

### Why Multi-Provider?

1. **Specialization**: Each AI has different strengths
2. **Redundancy**: Fallbacks if one provider fails
3. **Richness**: Layered analysis creates deeper insight
4. **Flexibility**: Can swap providers without changing architecture

### Why Identity Memory?

1. **Continuity**: MirrorX remembers who you've been
2. **Patterns**: Detect loops and recurring themes
3. **Evolution**: Track how beliefs and tensions shift
4. **Personalization**: Respond based on your unique journey

### Why Tone Decision Matrix?

1. **Context-appropriate**: Respond differently to fragile vs resourced states
2. **Oscillation-aware**: Detect when someone is stuck vs flowing
3. **Safety**: Gentler with high distress
4. **Challenge**: More provocative when user can handle it

## Future Enhancements

- [ ] Audio input support for richer emotion detection
- [ ] Local LLM integration for private reasoning
- [ ] Visual identity mapping (graph visualization)
- [ ] Multi-turn dialogue memory
- [ ] Pattern prediction ("You might be heading toward...")
- [ ] Collaboration mode (multiple users reflecting together)

## Contributing

When adding new providers or steps:

1. Add data structures to `conductor_models.py`
2. Implement provider functions in `conductor_providers.py`
3. Update orchestration in `conductor.py`
4. Add database migrations if needed
5. Update this documentation

## License

Part of the MirrorX project.
