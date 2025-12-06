import React from 'react';
import { motion } from 'motion/react';
import { MessageSquare, Network, User, Eye, Menu } from 'lucide-react';
import { Tone } from './Sidebar';

type View = 'reflect' | 'graph' | 'thread' | 'profile';

interface MobileNavProps {
  currentView: View;
  onViewChange: (view: View) => void;
  onMenuOpen: () => void;
  currentTone: Tone;
}

export function MobileNav({ currentView, onViewChange, onMenuOpen, currentTone }: MobileNavProps) {
  const navItems = [
    { id: 'reflect' as View, icon: MessageSquare, label: 'Reflect' },
    { id: 'thread' as View, icon: Eye, label: 'Threads' },
    { id: 'graph' as View, icon: Network, label: 'Identity' },
    { id: 'profile' as View, icon: User, label: 'Self' },
  ];
  
  return (
    <>
      {/* Minimalist Top Bar */}
      <motion.div
        className="fixed top-0 left-0 right-0 z-50 backdrop-blur-md border-b border-[#30303A]/10 px-4 py-2.5 flex items-center justify-between lg:hidden"
        style={{ background: 'rgba(11, 11, 13, 0.7)' }}
        initial={{ y: -60, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        transition={{ duration: 0.5, ease: [0.23, 1, 0.32, 1] }}
      >
        <button
          onClick={onMenuOpen}
          className="p-2 rounded-2xl text-[#C4C4CF]/60 hover:text-[#CBA35D] active:text-[#CBA35D] transition-colors"
        >
          <Menu size={18} />
        </button>
        
        <motion.h2 
          className="text-xs uppercase tracking-[0.2em] text-[#CBA35D]/80"
          animate={{ opacity: [0.7, 1, 0.7] }}
          transition={{ duration: 3, repeat: Infinity, ease: 'easeInOut' }}
        >
          MirrorX
        </motion.h2>
        
        <div className="w-10" />
      </motion.div>
      
      {/* Bottom Navigation */}
      <motion.nav
        className="fixed bottom-0 left-0 right-0 z-50 backdrop-blur-xl border-t border-[#30303A]/10 lg:hidden"
        style={{ background: 'rgba(11, 11, 13, 0.85)' }}
        initial={{ y: 100 }}
        animate={{ y: 0 }}
        transition={{ duration: 0.5, ease: [0.23, 1, 0.32, 1] }}
      >
        <div className="flex items-center justify-around px-2 py-2">
          {navItems.map((item) => {
            const Icon = item.icon;
            const isActive = currentView === item.id;
            
            return (
              <motion.button
                key={item.id}
                onClick={() => onViewChange(item.id)}
                className={`
                  relative flex flex-col items-center gap-1 px-4 py-2 rounded-2xl
                  transition-all duration-300
                  ${isActive ? 'text-[#CBA35D]' : 'text-[#C4C4CF]/70'}
                `}
                whileTap={{ scale: 0.9 }}
              >
                {isActive && (
                  <motion.div
                    layoutId="activeMobileNav"
                    className="absolute inset-0 bg-[#CBA35D]/10 rounded-2xl border border-[#CBA35D]/20"
                    transition={{ type: 'spring', bounce: 0.2, duration: 0.6 }}
                  />
                )}
                
                <Icon size={20} className="relative z-10" />
                <span className="text-[10px] relative z-10 uppercase tracking-wide">{item.label}</span>
              </motion.button>
            );
          })}
        </div>
      </motion.nav>
    </>
  );
}
