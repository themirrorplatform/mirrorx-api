import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import { LoginScreen } from './components/LoginScreen';
import { Sidebar, Tone } from './components/Sidebar';
import { MobileNav } from './components/MobileNav';
import { MobileSidebar } from './components/MobileSidebar';
import { ReflectScreen } from './components/ReflectScreen';
import { IdentityGraph } from './components/IdentityGraph';
import { ThreadView } from './components/ThreadView';
import { ProfileView } from './components/ProfileView';
import { Network, MessageSquare, User, Eye, Menu, LogOut } from 'lucide-react';

type View = 'reflect' | 'graph' | 'thread' | 'profile';

interface Thread {
  id: string;
  title: string;
  lastActive: string;
  reflectionCount: number;
}

function AppContent() {
  const { user, loading: authLoading, signOut } = useAuth();
  const [currentView, setCurrentView] = useState<View>('reflect');
  const [currentTone, setCurrentTone] = useState<Tone>('direct');
  const [activeThreadId, setActiveThreadId] = useState<string>('1');
  const [isMobileSidebarOpen, setIsMobileSidebarOpen] = useState(false);
  const [isDesktopSidebarOpen, setIsDesktopSidebarOpen] = useState(false);
  const [threads, setThreads] = useState<Thread[]>([
    {
      id: '1',
      title: 'The Awareness Paradox',
      lastActive: '2 hours ago',
      reflectionCount: 8,
    },
    {
      id: '2',
      title: 'Connection & Independence',
      lastActive: 'yesterday',
      reflectionCount: 12,
    },
    {
      id: '3',
      title: 'Fear of Being Seen',
      lastActive: '3 days ago',
      reflectionCount: 6,
    },
  ]);
  
  const [showBreathingEffect, setShowBreathingEffect] = useState(true);

  // Show login if not authenticated
  if (authLoading) {
    return (
      <div className="min-h-screen bg-gradient-to-br from-slate-900 to-slate-800 flex items-center justify-center">
        <div className="text-white text-lg">Loading...</div>
      </div>
    );
  }

  if (!user) {
    return <LoginScreen />;
  }
  useEffect(() => {
    const interval = setInterval(() => {
      setShowBreathingEffect((prev) => !prev);
    }, 4000);
    return () => clearInterval(interval);
  }, []);
  
  // Tone-specific color and glow configurations
  const toneConfig = {
    soft: { color: 'rgba(58, 139, 255, 0.25)', glow: 'rgba(58, 139, 255, 0.45)' },
    direct: { color: 'rgba(203, 163, 93, 0.25)', glow: 'rgba(203, 163, 93, 0.5)' },
    playful: { color: 'rgba(174, 85, 255, 0.25)', glow: 'rgba(174, 85, 255, 0.45)' },
    austere: { color: 'rgba(196, 196, 207, 0.15)', glow: 'rgba(196, 196, 207, 0.3)' },
    silent: { color: 'rgba(48, 48, 58, 0.2)', glow: 'rgba(48, 48, 58, 0.35)' },
    provocative: { color: 'rgba(240, 100, 73, 0.3)', glow: 'rgba(240, 100, 73, 0.5)' }
  };
  
  const handleNewThread = () => {
    const newThread: Thread = {
      id: Date.now().toString(),
      title: 'Untitled Reflection',
      lastActive: 'just now',
      reflectionCount: 0,
    };
    setThreads([newThread, ...threads]);
    setActiveThreadId(newThread.id);
    setCurrentView('reflect');
  };
  
  const handleThreadSelect = (id: string) => {
    setActiveThreadId(id);
    setCurrentView('thread');
  };
  
  const navigationItems = [
    { id: 'reflect' as View, icon: MessageSquare, label: 'Reflect' },
    { id: 'thread' as View, icon: Eye, label: 'Threads' },
    { id: 'graph' as View, icon: Network, label: 'Identity' },
    { id: 'profile' as View, icon: User, label: 'Self' },
  ];
  
  return (
    <div className="w-screen h-screen overflow-hidden bg-black flex">
      {/* Tone-aware ambient background effect */}
      <motion.div
        className="fixed inset-0 pointer-events-none z-0"
        animate={{
          opacity: showBreathingEffect ? 0.2 : 0.08,
        }}
        transition={{ duration: 4, ease: 'easeInOut' }}
      >
        <div 
          className="w-full h-full"
          style={{
            background: `radial-gradient(circle at 30% 40%, ${toneConfig[currentTone].color}, transparent 60%)`
          }}
        />
      </motion.div>
      
      {/* Desktop Sidebar - Collapsible */}
      <AnimatePresence>
        {isDesktopSidebarOpen && (
          <motion.div
            className="hidden lg:block fixed left-0 top-0 bottom-0 z-50"
            initial={{ x: -320 }}
            animate={{ x: 0 }}
            exit={{ x: -320 }}
            transition={{ duration: 0.5, ease: [0.23, 1, 0.32, 1] }}
          >
            <Sidebar
              currentTone={currentTone}
              threads={threads}
              activeThreadId={activeThreadId}
              onThreadSelect={handleThreadSelect}
              onNewThread={handleNewThread}
              onToneChange={setCurrentTone}
              onClose={() => setIsDesktopSidebarOpen(false)}
            />
          </motion.div>
        )}
      </AnimatePresence>
      
      {/* Desktop Sidebar Trigger Button */}
      {!isDesktopSidebarOpen && (
        <motion.button
          onClick={() => setIsDesktopSidebarOpen(true)}
          className="hidden lg:flex fixed right-4 top-4 z-40 p-3 rounded-2xl border border-[#30303A]/30 text-[#C4C4CF] hover:text-[#CBA35D] hover:border-[#CBA35D]/30 transition-all duration-300 backdrop-blur-xl"
          style={{ background: 'rgba(11, 11, 13, 0.8)' }}
          whileHover={{ scale: 1.05, x: -4 }}
          whileTap={{ scale: 0.95 }}
          initial={{ opacity: 0, x: 20 }}
          animate={{ opacity: 1, x: 0 }}
          transition={{ delay: 0.5 }}
        >
          <Menu size={20} />
        </motion.button>
      )}
      
      {/* Mobile Sidebar */}
      <MobileSidebar
        isOpen={isMobileSidebarOpen}
        onClose={() => setIsMobileSidebarOpen(false)}
        currentTone={currentTone}
        threads={threads}
        activeThreadId={activeThreadId}
        onThreadSelect={handleThreadSelect}
        onNewThread={handleNewThread}
        onToneChange={setCurrentTone}
      />
      
      {/* Mobile Navigation */}
      <MobileNav
        currentView={currentView}
        onViewChange={setCurrentView}
        onMenuOpen={() => setIsMobileSidebarOpen(true)}
        currentTone={currentTone}
      />
      
      {/* Main Content */}
      <div className="flex-1 flex flex-col relative z-10">
        {/* Desktop Top Navigation */}
        <motion.nav
          className="hidden lg:block border-b border-[#30303A]/20 px-6 py-4 obsidian-gradient"
          initial={{ y: -60 }}
          animate={{ y: 0 }}
          transition={{ duration: 0.6, ease: [0.23, 1, 0.32, 1] }}
        >
          <div className="flex items-center justify-between">
            <div className="flex items-center gap-2">
              {navigationItems.map((item) => {
                const Icon = item.icon;
                const isActive = currentView === item.id;
                
                return (
                  <motion.button
                    key={item.id}
                    onClick={() => setCurrentView(item.id)}
                    className={`
                      relative px-5 py-2.5 rounded-2xl
                      flex items-center gap-2
                      transition-all duration-300
                      ${
                        isActive
                          ? 'text-[#CBA35D]'
                          : 'text-[#C4C4CF] hover:text-[#E5E5E5]'
                      }
                    `}
                    whileHover={{ scale: 1.05 }}
                    whileTap={{ scale: 0.95 }}
                  >
                    {isActive && (
                      <motion.div
                        layoutId="activeNav"
                        className="absolute inset-0 rounded-2xl border border-[#CBA35D]/30 bg-[#CBA35D]/10"
                        transition={{ type: 'spring', bounce: 0.2, duration: 0.6 }}
                      />
                    )}
                    
                    <Icon size={18} className="relative z-10" />
                    <span className="relative z-10 text-sm font-medium">{item.label}</span>
                  </motion.button>
                );
              })}
            </div>
            
            {/* User Profile Section */}
            <div className="flex items-center gap-3">
              <span className="text-sm text-[#C4C4CF]">{user.email}</span>
              <motion.button
                onClick={() => signOut()}
                className="px-4 py-2 rounded-lg bg-[#3A3A47] hover:bg-[#4A4A57] text-[#C4C4CF] text-sm font-medium transition-colors flex items-center gap-2"
                whileHover={{ scale: 1.05 }}
                whileTap={{ scale: 0.95 }}
              >
                <LogOut size={16} />
                Sign Out
              </motion.button>
            </div>
          </div>
        </motion.nav>
        
        {/* View Content with transitions */}
        <div className="flex-1 overflow-hidden relative pt-[60px] pb-[80px] lg:pt-0 lg:pb-0">
          <AnimatePresence mode="wait">
            {currentView === 'reflect' && (
              <motion.div
                key="reflect"
                className="absolute inset-0"
                initial={{ opacity: 0, x: -20 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: 20 }}
                transition={{ duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
              >
                <ReflectScreen tone={currentTone} threadId={activeThreadId} userId={user.id} />
              </motion.div>
            )}
            
            {currentView === 'thread' && (
              <motion.div
                key="thread"
                className="absolute inset-0"
                initial={{ opacity: 0, x: -20 }}
                animate={{ opacity: 1, x: 0 }}
                exit={{ opacity: 0, x: 20 }}
                transition={{ duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
              >
                <ThreadView tone={currentTone} userId={user.id} />
              </motion.div>
            )}
            
            {currentView === 'graph' && (
              <motion.div
                key="graph"
                className="absolute inset-0"
                initial={{ opacity: 0, scale: 0.95 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 1.05 }}
                transition={{ duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
              >
                <IdentityGraph tone={currentTone} />
              </motion.div>
            )}
            
            {currentView === 'profile' && (
              <motion.div
                key="profile"
                className="absolute inset-0"
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                exit={{ opacity: 0, y: -20 }}
                transition={{ duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
              >
                <ProfileView tone={currentTone} />
              </motion.div>
            )}
          </AnimatePresence>
        </div>
      </div>
      
      {/* Tone-aware ambient glow effect */}
      <div className="fixed inset-0 pointer-events-none z-0">
        <motion.div
          className="absolute top-1/4 left-1/4 w-96 h-96 rounded-full blur-[140px]"
          style={{ background: `radial-gradient(circle, ${toneConfig[currentTone].glow}, transparent)` }}
          animate={{
            scale: [1, 1.3, 1],
            opacity: [0.4, 0.6, 0.4],
          }}
          transition={{
            duration: currentTone === 'silent' ? 12 : currentTone === 'playful' ? 6 : 8,
            repeat: Infinity,
            ease: 'easeInOut',
          }}
        />
        <motion.div
          className="absolute bottom-1/4 right-1/4 w-96 h-96 rounded-full blur-[140px]"
          style={{ background: `radial-gradient(circle, ${toneConfig[currentTone].color}, transparent)` }}
          animate={{
            scale: [1.3, 1, 1.3],
            opacity: [0.3, 0.5, 0.3],
          }}
          transition={{
            duration: currentTone === 'silent' ? 14 : currentTone === 'playful' ? 7 : 10,
            repeat: Infinity,
            ease: 'easeInOut',
          }}
        />
      </div>
    </div>
  );
}

export default function App() {
  return (
    <AuthProvider>
      <AppContent />
    </AuthProvider>
  );
}