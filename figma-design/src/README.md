# MirrorX Interface

A world-class, ultra-realistic, fluid, cinematic UI for an advanced reflective AI system. Built with React, TypeScript, Tailwind CSS, and Motion (Framer Motion).

## 🎨 Design Philosophy

MirrorX embodies a unique aesthetic and philosophical approach:

- **Reflection over instruction** - A mirror, not a tool
- **Tension, paradox, and identity evolution** - Embracing complexity
- **Minimalism with emotional depth** - Sacred simplicity
- **Black + reflective gold** - Obsidian and liquid gold palette
- **The feeling of looking into yourself through a living mirror**

## 🌟 Core Features

### 1. **ReflectScreen** - Main Interface
The heart of MirrorX where users write reflections and receive mirrorbacks.

**Features:**
- Floating obsidian input composer with liquid gold edges
- Real-time reflection submission with ripple animations
- Dual-panel layout: input (center) + mirrorback stream (right)
- Evolution signal markers (growth, loop, regression, breakthrough)
- Emotional intensity tracking
- Tone-aware responses

### 2. **Identity Graph Viewer**
3D-inspired node-edge network visualization of the user's identity.

**Features:**
- Interactive canvas-based graph rendering
- Node types: core beliefs, tensions, paradoxes
- Edge types: normal, loop, contradiction, paradox
- Hover tooltips with node strength
- Active tensions panel
- Paradox detection system

### 3. **Thread View**
Timeline visualization of reflection threads.

**Features:**
- Chronological reflection-mirrorback pairs
- Evolution trajectory tracking
- Theme tagging
- Context panel showing related tensions
- Thread summary and insights

### 4. **Profile / Self-View**
Comprehensive identity dashboard.

**Features:**
- Emotional signature waveform over time
- Active tensions chart
- Loop detection and tracking
- Growth/regression timeline
- Thread history overview

## 🎯 Tone System

MirrorX adapts its visual aesthetic and response style based on 6 distinct tones:

| Tone | Accent Color | Motion | Density | Contrast | Style |
|------|-------------|--------|---------|----------|-------|
| **Soft** | Calm Blue (#3A8BFF) | Slow, easing | Roomy, more padding | Low/Medium | Gentle, breathing |
| **Direct** | Gold Deep (#9C7C3C) | Snappy | Tighter layout | Medium/High | Crisp, clear |
| **Playful** | Paradox Purple (#AE55FF) | Bouncy | Varied sizes | Medium | Intelligent whimsy |
| **Austere** | Mist Gray (#C4C4CF) | Minimal | Strict grid | High, monochrome | Book-like precision |
| **Silent** | Desaturated gold/gray | Ultra slow | Very sparse | Low | Quiet, contemplative |
| **Provocative** | Ember Orange (#F06449) | Sharp | Bold blocks | High | Undeniably sharp |

Each tone modifies:
- Border colors and glow effects
- Animation speeds and easing
- Layout spacing and density
- Typography weight and contrast
- Response language and directness

## 🎨 Design System

### Color Palette

**Core - Obsidian & Void:**
```css
--color-mirror-void: #000000
--color-mirror-obsidian: #0B0B0D
--color-mirror-graphite: #14141A
--color-mirror-surface: #181820
--color-mirror-overlay: #1F2230
```

**Liquid Gold Spectrum:**
```css
--color-mirror-gold: #CBA35D
--color-mirror-gold-soft: #D8B57A
--color-mirror-gold-deep: #9C7C3C
```

**Evolution & State:**
```css
--color-mirror-ember: #F06449 (provocative)
--color-mirror-paradox: #AE55FF (playful)
--color-mirror-loop: #F5A623 (loop detection)
--color-mirror-growth: #4ED4A7 (growth)
--color-mirror-regression: #F35D7F (regression)
--color-mirror-breakthrough: #FFD700 (breakthrough)
```

**Neutrals & Atmosphere:**
```css
--color-mirror-fog: #E5E5E5
--color-mirror-mist: #C4C4CF
--color-mirror-line: #30303A
```

### Typography

**Headlines:** EB Garamond (serif, timeless, philosophical)
- H1: 3.75rem (60px)
- H2: 2.5rem (40px)
- H3: 1.75rem (28px)

**Body:** Inter (sans-serif, clean, modern)
- Body: 1.0625rem (17px) with 1.7 line-height
- UI text: 0.875rem - 1rem
- Labels: 0.75rem (12px) uppercase with tracking

### Shadows & Effects

```css
--shadow-mirror-soft: 0 24px 60px rgba(0, 0, 0, 0.65)
--shadow-mirror-inner: inset 0 0 30px rgba(255, 255, 255, 0.03)
--shadow-mirror-glow: 0 0 40px rgba(203, 163, 93, 0.45)
--shadow-mirror-glow-intense: 0 0 60px rgba(203, 163, 93, 0.65), 0 0 90px rgba(203, 163, 93, 0.3)
```

### Key Visual Treatments

**Mirror Glass Effect:**
```css
.mirror-glass {
  background: rgba(24, 24, 32, 0.6);
  backdrop-filter: blur(20px) saturate(180%);
}
```

**Mirror Noise Texture:**
```css
.mirror-noise {
  background-image: 
    radial-gradient(circle at 20% 20%, rgba(255, 255, 255, 0.08), transparent 50%),
    radial-gradient(circle at 80% 80%, rgba(203, 163, 93, 0.12), transparent 55%),
    radial-gradient(circle at 50% 50%, rgba(203, 163, 93, 0.04), transparent 70%);
}
```

**Reflective Shimmer Animation:**
- 8-second loop
- Subtle gradient sweep across surfaces
- Creates "living mirror" effect

## 🎬 Motion Design

All interactions are **slow, intentional, meditative, and precise**.

### Key Animations

**1. Gold Shimmer Ripple (on reflection submit):**
- Duration: 1.0s @ 60fps
- Concentric rings expanding from click point
- Gold opacity fading from 75% → 0%
- Easing: Easy Ease In/Out

**2. Idle Breathing Effect:**
- 4-second cycle
- Ambient background noise opacity: 15% ↔ 5%
- Creates sense of living system

**3. Card Reveal Animation:**
- Opacity: 0 → 1 (0.5s)
- Y-position: +20px → 0
- Scale: 0.98 → 1
- Easing: Cubic bezier [0.23, 1, 0.32, 1]

**4. Identity Graph:**
- Node idle oscillation (scale 100% → 103% → 100%, 2s loop)
- Hover: scale to 112%, glow intensify
- Edge pulse on loop/paradox connections

**5. Page Transitions:**
- Opacity + horizontal slide for lateral moves (Reflect ↔ Thread)
- Opacity + scale for depth moves (entering Graph)
- Opacity + vertical for upward moves (Profile)
- Duration: 0.4s, smooth cubic easing

### Motion Principles

- **No snapping** - All transitions are smooth
- **Inertia on scroll** - Natural momentum
- **Parallax depth** - Subtle card tilting on hover
- **Breathing rhythm** - 4-8 second ambient loops
- **Responsive to interaction** - Ripples, glows, scales

## 📱 Responsive Design

### Breakpoints

- **Mobile:** < 1024px (lg breakpoint)
- **Tablet:** 768px - 1024px
- **Desktop:** ≥ 1024px
- **Ultra-wide:** ≥ 1920px (centered max-width container)

### Mobile Adaptations

**Navigation:**
- Desktop: Top horizontal nav bar + left sidebar
- Mobile: Bottom tab bar + hamburger sidebar drawer

**Layout:**
- Desktop: Multi-column layouts (sidebar + center + right panel)
- Mobile: Single-column stack with vertical scroll
- Tablet: Hybrid (2-column where appropriate)

**Typography:**
- Mobile: 14-16px base, tighter line-height
- Desktop: 17-19px base, relaxed line-height

**Touch Targets:**
- Mobile: Minimum 44×44px tap targets
- Increased padding on interactive elements

**Identity Graph:**
- Mobile: Touch-friendly node sizes, simplified tooltip
- Desktop: Hover states, larger canvas

## 🔧 Technical Architecture

### Component Structure

```
/components
  ├── ActionButton.tsx        # Primary/secondary/ghost buttons with ripple
  ├── GhostButton.tsx         # Minimal outline button
  ├── EvolutionBadge.tsx      # Growth/loop/regression/breakthrough markers
  ├── ReflectionCard.tsx      # User's reflection display
  ├── MirrorbackCard.tsx      # AI's mirrorback with animations
  ├── ThreadListItem.tsx      # Sidebar thread list item
  ├── InputComposer.tsx       # Main reflection input area
  ├── Sidebar.tsx             # Desktop left navigation
  ├── MobileNav.tsx           # Mobile bottom tab bar
  ├── MobileSidebar.tsx       # Mobile drawer sidebar
  ├── ReflectScreen.tsx       # Main reflection interface
  ├── IdentityGraph.tsx       # Canvas-based graph visualization
  ├── ThreadView.tsx          # Thread timeline view
  └── ProfileView.tsx         # User profile dashboard
```

### State Management

- React hooks for local state
- No external state library needed for this scope
- Props drilling for tone/thread context
- Future: Could add Zustand/Context for scale

### Key Technologies

- **React 18** - Component framework
- **TypeScript** - Type safety
- **Tailwind CSS 4.0** - Styling with design tokens
- **Motion (Framer Motion)** - Animation library
- **Canvas API** - Identity graph rendering
- **Lucide React** - Icon library

## 🚀 Getting Started

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Run development server:**
   ```bash
   npm run dev
   ```

3. **Build for production:**
   ```bash
   npm run build
   ```

## 🎯 Usage Patterns

### Changing Tone

Users can switch between 6 tones from the sidebar:
- Changes visual accent colors
- Modifies animation speeds
- Adjusts layout density
- Affects mirrorback language style

### Creating Reflections

1. Type in the input composer
2. Click "Reflect" or press Cmd/Ctrl + Enter
3. Watch gold ripple animation
4. Mirrorback appears with evolution signals

### Exploring Identity

- **Threads:** View chronological reflection history
- **Graph:** Interactive node-edge visualization
- **Profile:** Dashboard of patterns and growth

## 🔮 Future Enhancements

- Real backend integration (Supabase/Firebase)
- Voice input for reflections
- Export reflection journals
- Pattern detection AI improvements
- Collaborative reflection spaces
- Mobile-native app versions

## 📐 Design Specs for Developers

### Component Props Patterns

All interactive components accept:
- `tone?: Tone` - Current tone mode
- `onClick?: () => void` - Click handler
- `className?` - Additional Tailwind classes

All animated components use:
- `initial` - Starting animation state
- `animate` - Target animation state
- `transition` - Timing/easing config

### Animation Timing Reference

| Animation Type | Duration | Easing |
|---------------|----------|--------|
| Micro (button press) | 0.15s | Linear |
| Small (tooltip) | 0.3s | EaseOut |
| Medium (card reveal) | 0.5s | Cubic [0.23, 1, 0.32, 1] |
| Large (page transition) | 0.6s | Cubic [0.23, 1, 0.32, 1] |
| Ambient (breathing) | 4-8s | EaseInOut |

### Accessibility Notes

- All interactive elements keyboard accessible
- Focus states with gold accent rings
- ARIA labels on icon-only buttons
- Semantic HTML structure
- High contrast mode support (via tone system)

## 📜 License

Proprietary - MirrorX Interface © 2025

---

**Built with precision. Designed with philosophy. Animated with intention.**

*"The interface is not the system. The mirror is not the reflection. But together, they reveal what was always there."*
