/**
 * Tone-to-Tailwind Mapping System
 * 
 * Maps MirrorTone values to Tailwind classes for consistent visual language
 * based on emotional and procedural character.
 */

import type { MirrorTone } from "../types/mirrorx";

/**
 * Card border styling per tone
 * Combines border color, opacity, and shadow for cohesive feel
 */
export const toneCardBorder: Record<MirrorTone, string> = {
  soft: "border-mirror-calm/30 shadow-mirrorSoft",
  direct: "border-mirror-goldDeep/60 shadow-mirrorSoft",
  playful: "border-mirror-paradox/50 shadow-mirrorGlow",
  austere: "border-mirror-mist/40 shadow-none",
  silent: "border-mirror-line/40 shadow-mirrorInner",
  provocative: "border-mirror-ember/60 shadow-mirrorGlow",
};

/**
 * Accent text color per tone
 * Used for headers, labels, badges, and emphasis
 */
export const toneAccentText: Record<MirrorTone, string> = {
  soft: "text-mirror-calm",
  direct: "text-mirror-goldDeep",
  playful: "text-mirror-paradox",
  austere: "text-mirror-mist",
  silent: "text-mirror-mist",
  provocative: "text-mirror-ember",
};

/**
 * Button styling per tone
 * Primary action button appearance
 */
export const tonePrimaryButton: Record<MirrorTone, string> = {
  soft: "bg-gradient-to-r from-mirror-calm to-mirror-calmSoft text-mirror-void hover:shadow-mirrorSoft",
  direct: "bg-gradient-to-r from-mirror-goldDeep to-mirror-goldSoft text-mirror-void hover:shadow-mirrorGlow",
  playful: "bg-gradient-to-r from-mirror-paradox to-mirror-paradoxSoft text-mirror-void hover:shadow-mirrorGlow",
  austere: "bg-mirror-mist text-mirror-void hover:shadow-mirrorSoft",
  silent: "bg-mirror-mist text-mirror-void hover:shadow-mirrorInner",
  provocative: "bg-gradient-to-r from-mirror-ember to-mirror-emberSoft text-mirror-void hover:shadow-mirrorGlow",
};

/**
 * Background accent per tone
 * Used for highlights, overlays, and emphasis sections
 */
export const toneBgAccent: Record<MirrorTone, string> = {
  soft: "bg-mirror-calm/10",
  direct: "bg-mirror-goldDeep/10",
  playful: "bg-mirror-paradox/10",
  austere: "bg-mirror-mist/10",
  silent: "bg-mirror-line/10",
  provocative: "bg-mirror-ember/10",
};

/**
 * Border accent per tone
 * Used for input focus, active states
 */
export const toneBorderAccent: Record<MirrorTone, string> = {
  soft: "focus:border-mirror-calm focus:ring-mirror-calm/40",
  direct: "focus:border-mirror-goldDeep focus:ring-mirror-goldDeep/40",
  playful: "focus:border-mirror-paradox focus:ring-mirror-paradox/40",
  austere: "focus:border-mirror-mist focus:ring-mirror-mist/40",
  silent: "focus:border-mirror-line focus:ring-mirror-line/40",
  provocative: "focus:border-mirror-ember focus:ring-mirror-ember/40",
};

/**
 * Badge styling per tone
 * Small labels and tags
 */
export const toneBadge: Record<MirrorTone, string> = {
  soft: "bg-mirror-calm/20 text-mirror-calm border border-mirror-calm/40",
  direct: "bg-mirror-goldDeep/20 text-mirror-goldDeep border border-mirror-goldDeep/40",
  playful: "bg-mirror-paradox/20 text-mirror-paradox border border-mirror-paradox/40",
  austere: "bg-mirror-mist/20 text-mirror-mist border border-mirror-mist/40",
  silent: "bg-mirror-line/20 text-mirror-line border border-mirror-line/40",
  provocative: "bg-mirror-ember/20 text-mirror-ember border border-mirror-ember/40",
};

/**
 * Utility function to get all tone styles for a given tone
 */
export function getToneStyles(tone: MirrorTone) {
  return {
    cardBorder: toneCardBorder[tone],
    accentText: toneAccentText[tone],
    primaryButton: tonePrimaryButton[tone],
    bgAccent: toneBgAccent[tone],
    borderAccent: toneBorderAccent[tone],
    badge: toneBadge[tone],
  };
}
