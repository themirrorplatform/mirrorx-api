import React from 'react';
import { motion } from 'motion/react';
import { EvolutionBadge, EvolutionType } from './EvolutionBadge';

interface MirrorbackCardProps {
  content: string;
  timestamp: string;
  evolutionSignals?: EvolutionType[];
  emotionalIntensity?: number;
  tone?: string;
}

export function MirrorbackCard({
  content,
  timestamp,
  evolutionSignals = [],
  emotionalIntensity = 0.5,
  tone,
}: MirrorbackCardProps) {
  const paragraphs = content.split('\n\n');
  
  return (
    <motion.div
      className={`
        mirror-glass rounded-[1.5rem] p-6
        border border-[#CBA35D]/15
        relative overflow-hidden
        ${tone ? `tone-${tone}` : ''}
      `}
      style={{
        boxShadow: '0 24px 60px rgba(0, 0, 0, 0.65)',
      }}
      initial={{ opacity: 0, y: 20 }}
      animate={{ opacity: 1, y: 0 }}
      transition={{ duration: 0.5, ease: [0.23, 1, 0.32, 1], delay: 0.3 }}
    >
      {/* Gold accent line */}
      <motion.div
        className="absolute top-0 left-0 w-full h-[2px]"
        style={{
          background: 'linear-gradient(90deg, transparent, var(--color-mirror-gold), transparent)',
        }}
        initial={{ scaleX: 0 }}
        animate={{ scaleX: 1 }}
        transition={{ duration: 0.8, delay: 0.2 }}
      />
      
      <div className="flex items-start justify-between mb-4">
        <span className="text-xs tracking-[0.1em] uppercase text-[#CBA35D]/70">Mirrorback</span>
        
        {evolutionSignals.length > 0 && (
          <div className="flex gap-2">
            {evolutionSignals.map((signal, i) => (
              <EvolutionBadge key={i} type={signal} size="sm" />
            ))}
          </div>
        )}
      </div>
      
      <div className="space-y-4">
        {paragraphs.map((paragraph, index) => (
          <div key={index}>
            <motion.p
              className="text-[#E5E5E5] leading-relaxed"
              initial={{ opacity: 0, x: -10 }}
              animate={{ opacity: 1, x: 0 }}
              transition={{ duration: 0.5, delay: 0.3 + index * 0.1 }}
            >
              {paragraph}
            </motion.p>
            
            {index < paragraphs.length - 1 && (
              <motion.div
                className="h-[1px] w-full relative mt-4"
                initial={{ scaleX: 0 }}
                animate={{ scaleX: 1 }}
                transition={{ duration: 0.6, delay: 0.4 + index * 0.1 }}
              >
                <div
                  className="absolute inset-0"
                  style={{
                    background: 'linear-gradient(90deg, transparent, var(--color-mirror-gold-deep) 20%, var(--color-mirror-gold) 50%, var(--color-mirror-gold-deep) 80%, transparent)',
                    opacity: 0.2,
                  }}
                />
              </motion.div>
            )}
          </div>
        ))}
      </div>
      
      {/* Emotional intensity bar */}
      <motion.div
        className="mt-6 pt-4 border-t border-[#30303A]/20"
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        transition={{ delay: 0.7 }}
      >
        <div className="flex items-center justify-between text-xs text-[#C4C4CF]/50 mb-2">
          <span>Emotional resonance</span>
          <span>{timestamp}</span>
        </div>
        <div className="h-1 bg-[#0B0B0D] rounded-full overflow-hidden">
          <motion.div
            className="h-full rounded-full"
            style={{
              background: `linear-gradient(90deg, var(--color-mirror-calm), var(--color-mirror-gold), var(--color-mirror-ember))`,
              width: `${emotionalIntensity * 100}%`,
            }}
            initial={{ width: 0 }}
            animate={{ width: `${emotionalIntensity * 100}%` }}
            transition={{ duration: 1, delay: 0.8, ease: 'easeOut' }}
          />
        </div>
      </motion.div>
    </motion.div>
  );
}
