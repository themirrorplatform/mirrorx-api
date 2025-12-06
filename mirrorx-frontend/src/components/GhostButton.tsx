import React from 'react';
import { motion } from 'motion/react';

interface GhostButtonProps {
  children: React.ReactNode;
  onClick?: () => void;
  icon?: React.ReactNode;
  size?: 'sm' | 'md' | 'lg';
  active?: boolean;
}

export function GhostButton({ children, onClick, icon, size = 'md', active = false }: GhostButtonProps) {
  const sizeClasses = {
    sm: 'px-3 py-1.5 text-xs',
    md: 'px-4 py-2 text-sm',
    lg: 'px-5 py-2.5 text-base',
  };
  
  return (
    <motion.button
      onClick={onClick}
      className={`
        relative rounded-full
        border transition-all duration-300
        ${sizeClasses[size]}
        ${
          active
            ? 'border-[#CBA35D]/60 bg-[#CBA35D]/10 text-[#CBA35D]'
            : 'border-[#30303A]/40 bg-transparent text-[#C4C4CF] hover:border-[#CBA35D]/30 hover:text-[#E5E5E5]'
        }
        flex items-center gap-2
      `}
      whileHover={{ scale: 1.05 }}
      whileTap={{ scale: 0.95 }}
    >
      {icon && <span className="flex-shrink-0">{icon}</span>}
      <span>{children}</span>
    </motion.button>
  );
}
