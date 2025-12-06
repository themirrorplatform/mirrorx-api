import React from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { X, Plus, Sparkles } from 'lucide-react';
import { ThreadListItem } from './ThreadListItem';
import { Tone } from './Sidebar';

interface Thread {
  id: string;
  title: string;
  lastActive: string;
  reflectionCount: number;
}

interface MobileSidebarProps {
  isOpen: boolean;
  onClose: () => void;
  currentTone: Tone;
  threads: Thread[];
  activeThreadId?: string;
  onThreadSelect: (id: string) => void;
  onNewThread: () => void;
  onToneChange: (tone: Tone) => void;
}

const toneColors: Record<Tone, string> = {
  soft: '#3A8BFF',
  direct: '#9C7C3C',
  playful: '#AE55FF',
  austere: '#C4C4CF',
  silent: '#30303A',
  provocative: '#F06449',
};

export function MobileSidebar({
  isOpen,
  onClose,
  currentTone,
  threads,
  activeThreadId,
  onThreadSelect,
  onNewThread,
  onToneChange,
}: MobileSidebarProps) {
  return (
    <AnimatePresence>
      {isOpen && (
        <>
          {/* Backdrop */}
          <motion.div
            className="fixed inset-0 bg-black/70 backdrop-blur-sm z-40 lg:hidden"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={onClose}
          />
          
          {/* Sidebar */}
          <motion.div
            className="fixed top-0 left-0 bottom-0 w-80 max-w-[85vw] obsidian-gradient border-r border-[#30303A]/15 z-50 flex flex-col overflow-hidden lg:hidden backdrop-blur-xl"
            initial={{ x: -320 }}
            animate={{ x: 0 }}
            exit={{ x: -320 }}
            transition={{ type: 'spring', damping: 30, stiffness: 300 }}
          >
            {/* Header */}
            <div className="p-6 border-b border-[#30303A]/15">
              <div className="flex items-center justify-between mb-6">
                <h2 className="text-lg text-[#CBA35D] uppercase tracking-wider">MirrorX</h2>
                <button
                  onClick={onClose}
                  className="p-2 rounded-2xl border border-[#30303A]/25 text-[#C4C4CF] hover:text-[#CBA35D] transition-colors"
                >
                  <X size={20} />
                </button>
              </div>
              
              <div className="flex items-center gap-4 mb-4">
                <div
                  className="w-12 h-12 rounded-full flex items-center justify-center"
                  style={{
                    background: 'linear-gradient(135deg, #14141A, #181820)',
                    boxShadow: '0 0 20px rgba(203, 163, 93, 0.3)',
                    border: '2px solid #CBA35D',
                  }}
                >
                  <Sparkles size={20} className="text-[#CBA35D]" />
                </div>
                
                <div>
                  <h3 className="text-[#E5E5E5] text-sm">Self</h3>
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
                  <button
                    key={tone}
                    onClick={() => onToneChange(tone)}
                    className={`
                      px-2 py-1.5 rounded-xl text-xs
                      border transition-all duration-300
                      ${
                        currentTone === tone
                          ? 'border-[#CBA35D]/50 bg-[#CBA35D]/10 text-[#CBA35D]'
                          : 'border-[#30303A]/15 text-[#C4C4CF]/60'
                      }
                    `}
                  >
                    {tone}
                  </button>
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
                  onClick={() => {
                    onThreadSelect(thread.id);
                    onClose();
                  }}
                  tone={currentTone}
                />
              ))}
            </div>
            
            {/* New Thread Button */}
            <div className="p-4 border-t border-[#30303A]/15">
              <button
                onClick={() => {
                  onNewThread();
                  onClose();
                }}
                className="w-full px-5 py-3 rounded-2xl gold-gradient text-black flex items-center justify-center gap-2"
              >
                <Plus size={18} />
                <span className="text-sm font-medium tracking-wide">New Thread</span>
              </button>
            </div>
          </motion.div>
        </>
      )}
    </AnimatePresence>
  );
}
