import React from "react";
import type { GraphNode, GraphEdge, MirrorTone } from "../types/mirrorx";
import { toneAccentText } from "../styles/toneStyles";

interface IdentityGraphPanelProps {
  nodes: GraphNode[];
  edges: GraphEdge[];
  tone: MirrorTone;
}

/**
 * IdentityGraphPanel: Visual node-and-edge graph
 * 
 * Features:
 * - SVG-based graph rendering
 * - Colored edges by type (paradox, contradiction, etc.)
 * - Variable node sizes based on weight
 * - Gradient backdrop with tone accent
 * - Overlay title bar
 * 
 * Node colors:
 * - tension: #CBA35D (gold)
 * - loop: #F5A623 (orange)
 * - belief: #4ED4A7 (teal)
 * - other: #C4C4CF (mist)
 */
export const IdentityGraphPanel: React.FC<IdentityGraphPanelProps> = ({
  nodes,
  edges,
  tone,
}) => {
  return (
    <div className="relative w-full h-full bg-mirror-obsidian rounded-mirrorXl border border-mirror-line/70 shadow-mirrorSoft overflow-hidden">
      {/* Backdrop gradient */}
      <div className="absolute inset-0 bg-gradient-radial from-mirror-goldDeep/10 via-transparent to-transparent pointer-events-none" />

      {/* SVG Graph */}
      <svg className="w-full h-full">
        {/* Edges: Lines between nodes */}
        {edges.map((e) => {
          const src = nodes.find((n) => n.id === e.source);
          const tgt = nodes.find((n) => n.id === e.target);
          if (!src || !tgt) return null;

          // Color by edge type
          const edgeColor =
            e.type === "paradox_between_beliefs"
              ? "#AE55FF" // paradox (purple)
              : e.type === "contradiction_between_beliefs"
              ? "#F06449" // contradiction (red)
              : "#CBA35D"; // default (gold)

          return (
            <line
              key={e.id}
              x1={src.x}
              y1={src.y}
              x2={tgt.x}
              y2={tgt.y}
              stroke={edgeColor}
              strokeOpacity={0.3 + Math.min(e.weight, 0.7)}
              strokeWidth={1 + e.weight * 2}
              strokeLinecap="round"
            />
          );
        })}

        {/* Nodes: Circles with labels */}
        {nodes.map((n) => {
          const radius = 6 + n.weight * 10;
          const fill =
            n.type === "tension"
              ? "#CBA35D"
              : n.type === "loop"
              ? "#F5A623"
              : n.type === "belief"
              ? "#4ED4A7"
              : "#C4C4CF";

          return (
            <g key={n.id}>
              <circle
                cx={n.x}
                cy={n.y}
                r={radius}
                fill={fill}
                fillOpacity={0.9}
                stroke="#000"
                strokeOpacity={0.6}
              />
              <text
                x={n.x + radius + 4}
                y={n.y + 3}
                fontSize="10"
                className="pointer-events-none select-none"
                fill="#E5E5E5"
              >
                {n.label}
              </text>
            </g>
          );
        })}
      </svg>

      {/* Top overlay: Title + tone badge */}
      <div className="absolute top-0 left-0 right-0 px-5 py-3 flex items-center justify-between bg-gradient-to-b from-mirror-obsidian/90 to-transparent pointer-events-none">
        <div>
          <div className="text-[11px] uppercase tracking-[0.2em] text-mirror-mist/80 font-medium">
            Identity Graph
          </div>
          <div className="text-xs text-mirror-mist/60">
            Tensions, loops, and themes in your reflections.
          </div>
        </div>
        <div className={`text-[11px] uppercase tracking-[0.2em] ${toneAccentText[tone]} font-medium`}>
          {tone}
        </div>
      </div>
    </div>
  );
};
