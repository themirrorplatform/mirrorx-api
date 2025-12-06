import React, { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { ActionButton } from './ActionButton';
import { Cloud, HardDrive } from 'lucide-react';

interface InputComposerProps {
  onSubmit: (content: string) => void;
  tone?: string;
  placeholder?: string;
  loading?: boolean;
  error?: string | null;
}

export function InputComposer({ onSubmit, tone, placeholder = "What's actually here?", loading = false, error = null }: InputComposerProps) {
  const [content, setContent] = useState('');
  const [isOffline, setIsOffline] = useState(false);
  const [isFocused, setIsFocused] = useState(false);
  
  const handleSubmit = () => {
    if (content.trim()) {
      onSubmit(content);
      setContent('');
    }
  };
  
  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && (e.metaKey || e.ctrlKey)) {
      handleSubmit();
    }
  };
  
  return (
    <motion.div
      className={`
        relative w-full max-w-2xl mx-auto
        mirror-glass mirror-reflection rounded-[2rem]
        border transition-all duration-500
        ${tone ? `tone-${tone}` : ''}
        ${isFocused ? 'border-[#CBA35D]/40' : 'border-[#30303A]/20'}
      `}
      style={{
        boxShadow: isFocused
          ? '0 0 40px rgba(203, 163, 93, 0.45), inset 0 0 30px rgba(255, 255, 255, 0.03)'
          : '0 24px 60px rgba(0, 0, 0, 0.65), inset 0 0 30px rgba(255, 255, 255, 0.03)',
      }}
      initial={{ opacity: 0, y: 40, scale: 0.95 }}
      animate={{ opacity: 1, y: 0, scale: 1 }}
      transition={{ duration: 0.7, ease: [0.23, 1, 0.32, 1] }}
    >
      <div className="mirror-noise absolute inset-0 rounded-[2rem] opacity-40" />
      
      <div className="relative p-8">
        <div className="mb-6">
          <h3 className="text-[#E5E5E5] mb-2">{placeholder}</h3>
          <p className="text-sm text-[#C4C4CF]/60">
            Write without direction. Let the mirror reflect what's beneath.
          </p>
        </div>
        
        <textarea
          value={content}
          onChange={(e) => setContent(e.target.value)}
          onFocus={() => setIsFocused(true)}
          onBlur={() => setIsFocused(false)}
          onKeyDown={handleKeyDown}
          placeholder="Begin typing..."
          className={`
            w-full min-h-[200px] max-h-[400px]
            bg-[#0B0B0D]/40 rounded-2xl
            border transition-all duration-300
            ${isFocused ? 'border-[#CBA35D]/30' : 'border-[#30303A]/15'}
            p-4 text-[#E5E5E5]
            placeholder:text-[#C4C4CF]/30
            resize-none
            focus:outline-none
          `}
          style={{
            boxShadow: isFocused ? 'inset 0 0 30px rgba(255, 255, 255, 0.03)' : 'none',
            caretColor: '#CBA35D',
          }}
        />
        
        <div className="flex items-center justify-between mt-6">
          <motion.button
            onClick={() => setIsOffline(!isOffline)}
            className={`
              flex items-center gap-2 px-4 py-2 rounded-2xl
              border transition-all duration-300 text-sm
              ${
                isOffline
                  ? 'border-[#30303A]/30 bg-[#181820]/40 text-[#C4C4CF]'
                  : 'border-[#CBA35D]/30 bg-[#CBA35D]/10 text-[#D8B57A]'
              }
            `}
            whileHover={{ scale: 1.05 }}
            whileTap={{ scale: 0.95 }}
          >
            {isOffline ? <HardDrive size={14} /> : <Cloud size={14} />}
            <span>{isOffline ? 'Local Only' : 'Cloud Sync'}</span>
          </motion.button>
          
          <div className="flex items-center gap-3">
            {error && (
              <span className="text-xs text-red-400 max-w-[200px] truncate">
                {error}
              </span>
            )}
            <AnimatePresence>
              {content.length > 0 && !error && (
                <motion.span
                  className="text-xs text-[#C4C4CF]/40"
                  initial={{ opacity: 0, x: -10 }}
                  animate={{ opacity: 1, x: 0 }}
                  exit={{ opacity: 0, x: -10 }}
                >
                  {content.length} characters
                </motion.span>
              )}
            </AnimatePresence>
            
            <ActionButton onClick={handleSubmit} disabled={!content.trim() || loading} withRipple>
              {loading ? 'Reflecting…' : 'Reflect'}
            </ActionButton>
          </div>
        </div>
        
        <p className="text-xs text-[#C4C4CF]/30 text-center mt-4">
          ⌘ + Enter to reflect
        </p>
      </div>
    </motion.div>
  );
}
