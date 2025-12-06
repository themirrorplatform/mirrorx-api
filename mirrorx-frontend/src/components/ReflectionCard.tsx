import React from 'react';
import { motion } from 'motion/react';
import { Clock } from 'lucide-react';

interface ReflectionCardProps {
  content: string;
  timestamp: string;
  tone?: string;
}

export function ReflectionCard({ content, timestamp, tone }: ReflectionCardProps) {
  return (
    <motion.div
      className={`
        mirror-glass rounded-[1.5rem] p-5
        border border-[#30303A]/20
        relative overflow-hidden
        ${tone ? `tone-${tone}` : ''}
      `}
      style={{
        boxShadow: '0 24px 60px rgba(0, 0, 0, 0.65)',
      }}
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5, ease: [0.23, 1, 0.32, 1] }}
    >
      <div className="absolute top-0 left-0 w-full h-1 bg-gradient-to-r from-transparent via-[#C4C4CF]/15 to-transparent" />
      
      <div className="flex items-start justify-between mb-3">
        <span className="text-xs tracking-[0.1em] uppercase text-[#C4C4CF]/60">Your Reflection</span>
        <div className="flex items-center gap-1.5 text-[#C4C4CF]/50 text-xs">
          <Clock size={12} />
          <span>{timestamp}</span>
        </div>
      </div>
      
      <p className="text-[#E5E5E5]/90 leading-relaxed whitespace-pre-wrap">
        {content}
      </p>
    </motion.div>
  );
}
