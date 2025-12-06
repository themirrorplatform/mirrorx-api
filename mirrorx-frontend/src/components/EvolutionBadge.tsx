import React from 'react';
import { motion } from 'motion/react';
import { TrendingUp, RotateCw, TrendingDown, Zap, Minus } from 'lucide-react';

export type EvolutionType = 'growth' | 'loop' | 'regression' | 'breakthrough' | 'stagnation';

interface EvolutionBadgeProps {
  type: EvolutionType;
  size?: 'sm' | 'md' | 'lg';
  animated?: boolean;
}

const evolutionConfig = {
  growth: {
    icon: TrendingUp,
    color: '#4ED4A7',
    glow: '0 0 20px rgba(78, 212, 167, 0.4)',
    label: 'Growth',
  },
  loop: {
    icon: RotateCw,
    color: '#F5A623',
    glow: '0 0 20px rgba(245, 166, 35, 0.4)',
    label: 'Loop',
  },
  regression: {
    icon: TrendingDown,
    color: '#F35D7F',
    glow: '0 0 20px rgba(243, 93, 127, 0.4)',
    label: 'Regression',
  },
  breakthrough: {
    icon: Zap,
    color: '#FFD700',
    glow: '0 0 30px rgba(255, 215, 0, 0.6)',
    label: 'Breakthrough',
  },
  stagnation: {
    icon: Minus,
    color: '#C4C4CF',
    glow: '0 0 10px rgba(196, 196, 207, 0.2)',
    label: 'Stagnation',
  },
};

export function EvolutionBadge({ type, size = 'md', animated = true }: EvolutionBadgeProps) {
  const config = evolutionConfig[type];
  const Icon = config.icon;
  
  const sizeClasses = {
    sm: 'w-5 h-5',
    md: 'w-6 h-6',
    lg: 'w-8 h-8',
  };
  
  const iconSizes = {
    sm: 12,
    md: 14,
    lg: 18,
  };
  
  return (
    <motion.div
      className={`${sizeClasses[size]} rounded-full flex items-center justify-center relative`}
      style={{
        background: `rgba(${parseInt(config.color.slice(1, 3), 16)}, ${parseInt(config.color.slice(3, 5), 16)}, ${parseInt(config.color.slice(5, 7), 16)}, 0.15)`,
        border: `1px solid ${config.color}40`,
        boxShadow: config.glow,
      }}
      initial={animated ? { scale: 0, opacity: 0 } : undefined}
      animate={animated ? { scale: 1, opacity: 1 } : undefined}
      transition={{ duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
      whileHover={{ scale: 1.15 }}
      title={config.label}
    >
      <motion.div
        animate={
          animated && type === 'loop'
            ? { rotate: 360 }
            : animated && type === 'breakthrough'
            ? { scale: [1, 1.2, 1] }
            : {}
        }
        transition={
          type === 'loop'
            ? { duration: 3, repeat: Infinity, ease: 'linear' }
            : type === 'breakthrough'
            ? { duration: 2, repeat: Infinity, ease: 'easeInOut' }
            : {}
        }
      >
        <Icon size={iconSizes[size]} style={{ color: config.color }} />
      </motion.div>
    </motion.div>
  );
}
