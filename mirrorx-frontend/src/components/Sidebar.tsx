import React from 'react';
import { motion } from 'motion/react';
import { ThreadListItem } from './ThreadListItem';
import { ActionButton } from './ActionButton';
import { Plus, Sparkles } from 'lucide-react';

export type Tone = 'soft' | 'direct' | 'playful' | 'austere' | 'silent' | 'provocative';

interface Thread {
  id: string;
  title: string;
  lastActive: string;
  reflectionCount: number;
}

interface SidebarProps {
  currentTone: Tone;
  threads: Thread[];
  activeThreadId?: string;
  onThreadSelect: (id: string) => void;
  onNewThread: () => void;
  onToneChange: (tone: Tone) => void;
  onClose?: () => void;
}

const toneColors: Record<Tone, string> = {
  soft: '#3A8BFF',
  direct: '#9C7C3C',
  playful: '#AE55FF',
  austere: '#C4C4CF',
  silent: '#30303A',
  provocative: '#F06449',
};

export function Sidebar({
  currentTone,
  threads,
  activeThreadId,
  onThreadSelect,
  onNewThread,
  onToneChange,
  onClose,
}: SidebarProps) {
  return (
    <motion.aside
      className="h-screen w-80 obsidian-gradient border-r border-[#30303A]/20 flex flex-col overflow-hidden backdrop-blur-xl"
      initial={{ x: -320 }}
      animate={{ x: 0 }}
      transition={{ duration: 0.6, ease: [0.23, 1, 0.32, 1] }}
    >
      {/* User Profile */}
      <div className="p-6 border-b border-[#30303A]/20">
        {/* Close button for desktop */}
        {onClose && (
          <button
            onClick={onClose}
            className="absolute top-4 right-4 p-2 rounded-xl border border-[#30303A]/30 text-[#C4C4CF] hover:text-[#CBA35D] hover:border-[#CBA35D]/30 transition-all"
          >
            <svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M12 4L4 12M4 4L12 12" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
            </svg>
          </button>
        )}
        
        <div className="flex items-center gap-4 mb-4">
          <motion.div
            className="w-14 h-14 rounded-full relative overflow-hidden"
            style={{
              background: 'linear-gradient(135deg, #14141A, #181820)',
              boxShadow: '0 0 30px rgba(203, 163, 93, 0.3), inset 0 0 30px rgba(255, 255, 255, 0.03)',
              border: '2px solid #CBA35D',
            }}
            whileHover={{ scale: 1.05 }}
          >
            <div className="absolute inset-0 flex items-center justify-center">
              <Sparkles size={24} className="text-[#CBA35D]" />
            </div>
          </motion.div>
          
          <div>
            <h3 className="text-[#E5E5E5] font-medium">Self</h3>
            <div
              className="inline-flex items-center gap-1.5 px-2 py-0.5 rounded-full border text-xs mt-1"
              style={{
                borderColor: `${toneColors[currentTone]}40`,
                backgroundColor: `${toneColors[currentTone]}15`,
                color: toneColors[currentTone],
              }}
            >
              <div
                className="w-1.5 h-1.5 rounded-full"
                style={{ backgroundColor: toneColors[currentTone] }}
              />
              <span className="capitalize">{currentTone}</span>
            </div>
          </div>
        </div>
        
        {/* Tone Selector */}
        <div className="grid grid-cols-3 gap-2">
          {(['soft', 'direct', 'playful', 'austere', 'silent', 'provocative'] as Tone[]).map((tone) => (
            <motion.button
              key={tone}
              onClick={() => onToneChange(tone)}
              className={`
                px-2 py-1.5 rounded-xl text-xs
                border transition-all duration-300
                ${
                  currentTone === tone
                    ? 'border-[#CBA35D]/50 bg-[#CBA35D]/10 text-[#CBA35D]'
                    : 'border-[#30303A]/20 text-[#C4C4CF]/60 hover:border-[#30303A]/40 hover:text-[#C4C4CF]'
                }
              `}
              whileHover={{ scale: 1.02 }}
              whileTap={{ scale: 0.98 }}
            >
              {tone}
            </motion.button>
          ))}
        </div>
      </div>
      
      {/* Threads List */}
      <div className="flex-1 overflow-y-auto p-4 space-y-2">
        <div className="flex items-center justify-between mb-3 px-2">
          <h4 className="text-xs uppercase tracking-wider text-[#C4C4CF]/50">Threads</h4>
          <span className="text-xs text-[#C4C4CF]/40">{threads.length}</span>
        </div>
        
        {threads.map((thread) => (
          <ThreadListItem
            key={thread.id}
            title={thread.title}
            lastActive={thread.lastActive}
            reflectionCount={thread.reflectionCount}
            isActive={thread.id === activeThreadId}
            onClick={() => onThreadSelect(thread.id)}
            tone={currentTone}
          />
        ))}
        
        {threads.length === 0 && (
          <div className="text-center py-12">
            <p className="text-sm text-[#C4C4CF]/40">No threads yet</p>
            <p className="text-xs text-[#C4C4CF]/30 mt-2">Start your first reflection</p>
          </div>
        )}
      </div>
      
      {/* New Thread Button */}
      <div className="p-4 border-t border-[#30303A]/20">
        <ActionButton onClick={onNewThread} fullWidth>
          <div className="flex items-center justify-center gap-2">
            <Plus size={18} />
            <span>New Reflection Thread</span>
          </div>
        </ActionButton>
      </div>
    </motion.aside>
  );
}
