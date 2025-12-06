import React from 'react';
import { motion } from 'motion/react';
import { Tone } from './Sidebar';
import { User, TrendingUp, RotateCw, Zap, TrendingDown } from 'lucide-react';

interface ProfileViewProps {
  tone: Tone;
}

interface TensionData {
  name: string;
  value: number;
}

interface LoopData {
  name: string;
  occurrences: number;
  lastSeen: string;
}

export function ProfileView({ tone }: ProfileViewProps) {
  const tensions: TensionData[] = [
    { name: 'Independence vs Connection', value: 0.85 },
    { name: 'Authenticity vs Protection', value: 0.72 },
    { name: 'Control vs Trust', value: 0.68 },
    { name: 'Action vs Reflection', value: 0.55 },
  ];
  
  const loops: LoopData[] = [
    { name: 'Awareness without action', occurrences: 12, lastSeen: '2 hours ago' },
    { name: 'Seeking external validation', occurrences: 8, lastSeen: '3 days ago' },
    { name: 'Overthinking before starting', occurrences: 15, lastSeen: 'yesterday' },
  ];
  
  const emotionalSignature = [
    { time: 'Week 1', valence: 0.4, arousal: 0.6 },
    { time: 'Week 2', valence: 0.5, arousal: 0.5 },
    { time: 'Week 3', valence: 0.6, arousal: 0.7 },
    { time: 'Week 4', valence: 0.7, arousal: 0.5 },
  ];
  
  return (
    <div className="flex-1 h-screen overflow-hidden flex flex-col bg-black">
      {/* Header */}
      <motion.header
        className="border-b border-[#30303A]/20 px-4 lg:px-8 py-6 lg:py-6 mt-12 lg:mt-0"
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
      >
        <h1 className="text-[#E5E5E5] mb-2 text-3xl lg:text-[3.75rem]">
          Self-View
        </h1>
        <p className="text-sm text-[#C4C4CF]/60">
          Your evolving identity, patterns, and growth trajectory
        </p>
      </motion.header>
      
      <div className="flex-1 overflow-y-auto">
        <div className="max-w-7xl mx-auto p-4 lg:p-8">
          {/* Top Section - User Info */}
          <motion.div
            className="mirror-glass rounded-2xl p-6 lg:p-8 mb-6 lg:mb-8 border border-[#30303A]/30"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
          >
            <div className="flex items-start gap-4 lg:gap-6 mb-4 lg:mb-6">
              <div
                className="w-16 h-16 lg:w-20 lg:h-20 rounded-full flex items-center justify-center relative flex-shrink-0"
                style={{
                  background: 'radial-gradient(circle at 30% 30%, rgba(203, 163, 93, 0.15), rgba(11, 11, 13, 0.8))',
                  border: '1px solid rgba(203, 163, 93, 0.3)',
                }}
              >
                <User size={28} className="text-[#CBA35D]" />
              </div>
              
              <div className="flex-1 min-w-0">
                <h2 className="text-lg lg:text-xl text-[#E5E5E5] mb-3">Current Self-Story</h2>
                <p className="text-sm lg:text-base text-[#C4C4CF]/70 leading-relaxed">
                  Someone navigating the space between knowing and doing, between independence and connection. 
                  Aware of patterns but still learning how awareness translates to change. Growing.
                </p>
              </div>
            </div>
            
            <div className="flex flex-wrap items-center gap-3">
              <div className="px-4 py-2 rounded-full border border-[#CBA35D]/30 bg-[#CBA35D]/10 text-sm text-[#CBA35D] capitalize">
                Preferred tone: {tone}
              </div>
              <div className="px-4 py-2 rounded-full border border-[#3A8BFF]/30 bg-[#3A8BFF]/10 text-sm text-[#3A8BFF]">
                Openness: High
              </div>
            </div>
          </motion.div>
          
          {/* Four Quadrants */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-4 lg:gap-6 mb-6 lg:mb-8">
            {/* Tensions Chart */}
            <motion.div
              className="mirror-glass rounded-xl p-6 border border-[#30303A]/30"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.1 }}
            >
              <h3 className="text-sm uppercase tracking-wider text-[#CBA35D]/70 mb-6">
                Active Tensions
              </h3>
              
              <div className="space-y-4">
                {tensions.map((tension, i) => (
                  <div key={i}>
                    <div className="flex items-center justify-between text-sm mb-2">
                      <span className="text-[#E5E5E5]">{tension.name}</span>
                      <span className="text-[#CBA35D] text-xs">{Math.round(tension.value * 100)}%</span>
                    </div>
                    <div className="h-2 bg-[#181820] rounded-full overflow-hidden">
                      <motion.div
                        className="h-full rounded-full"
                        style={{
                          background: 'linear-gradient(90deg, #CBA35D, #CBA35D)',
                        }}
                        initial={{ width: 0 }}
                        animate={{ width: `${tension.value * 100}%` }}
                        transition={{ duration: 1, delay: 0.2 + i * 0.1 }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </motion.div>
            
            {/* Emotional Signature */}
            <motion.div
              className="mirror-glass rounded-xl p-6 border border-[#30303A]/30"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.2 }}
            >
              <h3 className="text-sm uppercase tracking-wider text-[#CBA35D]/70 mb-6">
                Emotional Signature
              </h3>
              
              <div className="relative h-48">
                <svg className="w-full h-full" viewBox="0 0 300 180" preserveAspectRatio="none">
                  <defs>
                    <linearGradient id="waveGradient" x1="0%" y1="0%" x2="0%" y2="100%">
                      <stop offset="0%" stopColor="var(--color-mirror-gold)" stopOpacity="0.4" />
                      <stop offset="100%" stopColor="var(--color-mirror-gold)" stopOpacity="0.0" />
                    </linearGradient>
                  </defs>
                  
                  {/* Waveform path */}
                  <motion.path
                    d={`M 0 ${180 - emotionalSignature[0].valence * 150} 
                        L 100 ${180 - emotionalSignature[1].valence * 150} 
                        L 200 ${180 - emotionalSignature[2].valence * 150} 
                        L 300 ${180 - emotionalSignature[3].valence * 150}`}
                    stroke="var(--color-mirror-gold)"
                    strokeWidth="3"
                    fill="none"
                    initial={{ pathLength: 0 }}
                    animate={{ pathLength: 1 }}
                    transition={{ duration: 2, ease: 'easeOut' }}
                  />
                  
                  {/* Area under curve */}
                  <motion.path
                    d={`M 0 ${180 - emotionalSignature[0].valence * 150} 
                        L 100 ${180 - emotionalSignature[1].valence * 150} 
                        L 200 ${180 - emotionalSignature[2].valence * 150} 
                        L 300 ${180 - emotionalSignature[3].valence * 150}
                        L 300 180 L 0 180 Z`}
                    fill="url(#waveGradient)"
                    initial={{ opacity: 0 }}
                    animate={{ opacity: 1 }}
                    transition={{ duration: 1, delay: 0.5 }}
                  />
                  
                  {/* Data points */}
                  {emotionalSignature.map((point, i) => (
                    <motion.circle
                      key={i}
                      cx={i * 100}
                      cy={180 - point.valence * 150}
                      r="4"
                      fill="var(--color-mirror-gold)"
                      initial={{ scale: 0 }}
                      animate={{ scale: 1 }}
                      transition={{ delay: 0.3 + i * 0.1 }}
                    />
                  ))}
                </svg>
                
                <div className="absolute bottom-0 left-0 right-0 flex justify-between text-xs text-[#C4C4CF]/40">
                  {emotionalSignature.map((point, i) => (
                    <span key={i}>{point.time}</span>
                  ))}
                </div>
              </div>
              
              <div className="mt-4 pt-4 border-t border-[#30303A]/20 text-xs text-[#C4C4CF]/60">
                Overall trend: Gradual increase in emotional valence with fluctuating arousal
              </div>
            </motion.div>
            
            {/* Loops & Regressions */}
            <motion.div
              className="mirror-glass rounded-xl p-6 border-[#30303A]/30"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.3 }}
            >
              <h3 className="text-sm uppercase tracking-wider text-[#F5A623]/70 mb-6 flex items-center gap-2">
                <RotateCw size={14} />
                Detected Loops
              </h3>
              
              <div className="space-y-3">
                {loops.map((loop, i) => (
                  <motion.div
                    key={i}
                    className="p-3 rounded-lg bg-[#0B0B0D]/50 border border-[#F5A623]/20"
                    whileHover={{ borderColor: 'rgba(245, 166, 35, 0.4)' }}
                  >
                    <div className="flex items-start justify-between mb-1">
                      <span className="text-sm text-[#E5E5E5]">{loop.name}</span>
                      <div className="flex items-center gap-1 text-[#F5A623] text-xs">
                        <RotateCw size={10} />
                        <span>{loop.occurrences}×</span>
                      </div>
                    </div>
                    <span className="text-xs text-[#C4C4CF]/40">Last seen: {loop.lastSeen}</span>
                  </motion.div>
                ))}
              </div>
            </motion.div>
            
            {/* Growth Markers */}
            <motion.div
              className="mirror-glass rounded-xl p-6 border border-[#30303A]/30"
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.4 }}
            >
              <h3 className="text-sm uppercase tracking-wider text-[#4ED4A7]/70 mb-6 flex items-center gap-2">
                <TrendingUp size={14} />
                Growth Timeline
              </h3>
              
              <div className="space-y-4">
                {[
                  { type: 'breakthrough', icon: Zap, label: 'Breakthrough: Action vs awareness', date: 'Dec 3' },
                  { type: 'growth', icon: TrendingUp, label: 'Growth: Recognizing performance', date: 'Dec 1' },
                  { type: 'regression', icon: TrendingDown, label: 'Regression: Self-criticism loop', date: 'Nov 28' },
                ].map((marker, i) => {
                  const Icon = marker.icon;
                  const colors = {
                    breakthrough: 'var(--color-mirror-breakthrough)',
                    growth: 'var(--color-mirror-growth)',
                    regression: 'var(--color-mirror-regression)',
                  };
                  
                  return (
                    <motion.div
                      key={i}
                      className="flex items-start gap-3"
                      initial={{ opacity: 0, x: -10 }}
                      animate={{ opacity: 1, x: 0 }}
                      transition={{ delay: 0.5 + i * 0.1 }}
                    >
                      <div
                        className="w-8 h-8 rounded-full flex items-center justify-center flex-shrink-0"
                        style={{
                          backgroundColor: `${colors[marker.type as keyof typeof colors]}20`,
                          border: `1px solid ${colors[marker.type as keyof typeof colors]}`,
                        }}
                      >
                        <Icon size={14} style={{ color: colors[marker.type as keyof typeof colors] }} />
                      </div>
                      <div className="flex-1">
                        <p className="text-sm text-[#E5E5E5]">{marker.label}</p>
                        <span className="text-xs text-[#C4C4CF]/40">{marker.date}</span>
                      </div>
                    </motion.div>
                  );
                })}
              </div>
            </motion.div>
          </div>
          
          {/* Thread History */}
          <motion.div
            className="mirror-glass rounded-xl p-6 border border-[#30303A]/30 mb-20 lg:mb-0"
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ delay: 0.5 }}
          >
            <h3 className="text-sm uppercase tracking-wider text-[#CBA35D]/70 mb-6">
              Thread History
            </h3>
            
            {/* Horizontal scrollable container */}
            <div className="overflow-x-auto -mx-6 px-6 scrollbar-custom">
              <div className="flex gap-4 lg:gap-6 min-w-max pb-2">
                {[
                  { title: 'The Awareness Paradox', reflections: 8, started: '2 weeks ago' },
                  { title: 'Connection & Independence', reflections: 12, started: '3 weeks ago' },
                  { title: 'Fear of Being Seen', reflections: 6, started: '1 month ago' },
                  { title: 'Control & Trust', reflections: 10, started: '1 month ago' },
                  { title: 'Perfectionism Loop', reflections: 5, started: '2 months ago' },
                ].map((thread, i) => (
                  <motion.div
                    key={i}
                    className="w-64 lg:w-80 flex-shrink-0 p-5 rounded-2xl bg-[#0B0B0D]/50 border border-[#30303A]/20 hover:border-[#CBA35D]/30 transition-all cursor-pointer"
                    initial={{ opacity: 0, x: -20 }}
                    animate={{ opacity: 1, x: 0 }}
                    transition={{ delay: 0.6 + i * 0.05 }}
                    whileHover={{ scale: 1.02, borderColor: 'rgba(203, 163, 93, 0.4)' }}
                  >
                    <h4 className="text-base lg:text-lg text-[#E5E5E5] mb-4">{thread.title}</h4>
                    <div className="flex items-center justify-between text-sm text-[#C4C4CF]/60">
                      <span>{thread.reflections} reflections</span>
                      <span>{thread.started}</span>
                    </div>
                  </motion.div>
                ))}
              </div>
            </div>
          </motion.div>
        </div>
      </div>
    </div>
  );
}
