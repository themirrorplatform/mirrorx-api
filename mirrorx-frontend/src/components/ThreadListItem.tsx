import React from 'react';
import { motion } from 'motion/react';
import { MessageCircle } from 'lucide-react';

interface ThreadListItemProps {
  title: string;
  lastActive: string;
  reflectionCount: number;
  isActive?: boolean;
  onClick?: () => void;
  tone?: string;
}

export function ThreadListItem({
  title,
  lastActive,
  reflectionCount,
  isActive = false,
  onClick,
  tone,
}: ThreadListItemProps) {
  return (
    <motion.button
      onClick={onClick}
      className={`
        w-full text-left p-4 rounded-2xl
        border transition-all duration-300
        relative overflow-hidden group
        ${tone ? `tone-${tone}` : ''}
        ${
          isActive
            ? 'bg-[#181820]/60 border-[#CBA35D]/30'
            : 'bg-transparent border-[#30303A]/15 hover:border-[#CBA35D]/20 hover:bg-[#181820]/30'
        }
      `}
      whileHover={{ x: 4 }}
      whileTap={{ scale: 0.98 }}
    >
      {isActive && (
        <motion.div
          className="absolute left-0 top-0 bottom-0 w-1 rounded-r-full bg-gradient-to-b from-[#9C7C3C] via-[#CBA35D] to-[#D8B57A]"
          layoutId="activeThread"
        />
      )}
      
      <div className="flex items-start justify-between mb-2">
        <h4
          className={`
            font-medium tracking-tight
            ${isActive ? 'text-[#E5E5E5]' : 'text-[#C4C4CF] group-hover:text-[#E5E5E5]'}
          `}
        >
          {title}
        </h4>
        
        <div
          className={`
            flex items-center gap-1 px-2 py-0.5 rounded-full
            text-xs border
            ${
              isActive
                ? 'bg-[#CBA35D]/15 border-[#CBA35D]/30 text-[#CBA35D]'
                : 'bg-[#0B0B0D]/50 border-[#30303A]/20 text-[#C4C4CF]/60'
            }
          `}
        >
          <MessageCircle size={10} />
          <span>{reflectionCount}</span>
        </div>
      </div>
      
      <p className="text-xs text-[#C4C4CF]/50">{lastActive}</p>
    </motion.button>
  );
}
