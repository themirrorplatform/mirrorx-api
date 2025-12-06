import React from "react";
import type { MirrorTone } from "../types/mirrorx";

interface AppShellProps {
  children: React.ReactNode;
  tone?: MirrorTone;
  sidebar: React.ReactNode;
}

/**
 * AppShell: Main layout container with sidebar + main content
 * 
 * Provides:
 * - Fixed sidebar (w-72) with gradient and backdrop blur
 * - Main content area (flex-1) with full viewport
 * - Noise texture overlay (optional enhancement)
 * - Dark theme foundation
 */
export const AppShell: React.FC<AppShellProps> = ({ 
  children, 
  sidebar, 
  tone = "soft" 
}) => {
  return (
    <div className="min-h-screen bg-mirror-void text-mirror-fog font-mirrorSans">
      {/* Noise texture backdrop */}
      <div className="fixed inset-0 bg-mirror-noise opacity-15 pointer-events-none" />
      
      <div className="relative z-10 flex h-screen">
        {/* Sidebar: Fixed width, gradient background, blend mode */}
        <aside className="w-72 border-r border-mirror-line/70 bg-gradient-to-b from-mirror-obsidian to-mirror-surface/80 backdrop-blur-xl px-5 py-6 flex flex-col gap-6 overflow-y-auto">
          {sidebar}
        </aside>

        {/* Main: Flex to fill remaining space */}
        <main className="flex-1 bg-mirror-obsidian/90 px-10 py-8 overflow-y-auto">
          {children}
        </main>
      </div>
    </div>
  );
};
