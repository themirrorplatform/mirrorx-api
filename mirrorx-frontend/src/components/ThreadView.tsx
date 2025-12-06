import React, { useState, useEffect } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { ReflectionCard } from './ReflectionCard';
import { MirrorbackCard } from './MirrorbackCard';
import { EvolutionType } from './EvolutionBadge';
import { Tone } from './Sidebar';
import { Calendar, TrendingUp, ChevronDown, ChevronUp } from 'lucide-react';
import { sendReflection, getUserHistory } from '../api/mirrorx';

interface ThreadItem {
  id: string;
  reflection: string;
  mirrorback: string;
  timestamp: string;
  date: string;
  evolutionSignals?: EvolutionType[];
  emotionalIntensity?: number;
}

interface ThreadData {
  id: string;
  title: string;
  createdAt: string;
  totalReflections: number;
  items: ThreadItem[];
  themes: string[];
}

interface ThreadViewProps {
  tone: Tone;
  userId: string;
}

export function ThreadView({ tone, userId }: ThreadViewProps) {
  const [selectedThread, setSelectedThread] = useState<ThreadData>(mockThread);
  const [isContextOpen, setIsContextOpen] = useState(false);
  
  const [draft, setDraft] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [conversationId, setConversationId] = useState<string | null>(null);
  const [historyLoading, setHistoryLoading] = useState(true);

  // Load user history on mount
  useEffect(() => {
    const loadHistory = async () => {
      try {
        setHistoryLoading(true);
        const historyData = await getUserHistory(userId);
        
        if (historyData && historyData.length > 0) {
          // Convert history data to thread items
          const items: ThreadItem[] = historyData.map((item: any) => ({
            id: item.reflection_id || item.id,
            reflection: item.text || item.reflection || '',
            mirrorback: item.mirrorback || '',
            timestamp: item.created_at || new Date().toISOString(),
            date: new Date(item.created_at || new Date()).toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
            evolutionSignals: (item.evolution_signals || []).map((s: any) => s.type || 'growth') as EvolutionType[],
            emotionalIntensity: item.emotional_state?.intensity ?? undefined,
          }));
          
          setSelectedThread(prev => ({
            ...prev,
            totalReflections: items.length,
            items: items.sort((a, b) => new Date(b.timestamp).getTime() - new Date(a.timestamp).getTime()),
          }));
        }
      } catch (err: any) {
        console.warn('Failed to load history:', err.message);
        // Keep using mock data if API fails
      } finally {
        setHistoryLoading(false);
      }
    };

    loadHistory();
  }, [userId]);

  async function handleSend() {
    if (!draft.trim()) return;

    setLoading(true);
    setError(null);

    try {
      const resp = await sendReflection({
        userId,
        text: draft,
        conversationId,
      });

      const newItem: ThreadItem = {
        id: resp.reflection_id,
        reflection: resp.reflection ?? draft,
        mirrorback: resp.mirrorback,
        timestamp: resp.created_at,
        date: new Date(resp.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
        evolutionSignals: (resp.evolution_signals ?? []).map((s: any) => s.type || 'growth') as EvolutionType[],
        emotionalIntensity: resp.emotional_state?.intensity ?? undefined,
      };

      setSelectedThread((prev) => ({
        ...prev,
        totalReflections: prev.totalReflections + 1,
        items: [newItem, ...prev.items],
      }));

      if (resp.conversation_id) {
        setConversationId(resp.conversation_id);
      }

      setDraft("");
    } catch (err: any) {
      console.error(err);
      setError(err.message || "Something went wrong.");
    } finally {
      setLoading(false);
    }
  }
  
  return (
    <div className="flex-1 h-screen overflow-hidden flex flex-col bg-black">
      {/* Header */}
      <motion.header
        className="border-b border-[#30303A]/20 px-4 lg:px-8 py-6 lg:py-6 mt-12 lg:mt-0"
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
      >
        <div className="flex flex-col lg:flex-row items-start justify-between gap-4 lg:gap-0">
          <div>
            <h1 className="text-[#E5E5E5] mb-2 text-3xl lg:text-[3.75rem]">
              {selectedThread.title}
            </h1>
            <div className="flex items-center gap-3 lg:gap-4 text-sm text-[#C4C4CF]/60">
              <div className="flex items-center gap-1.5">
                <Calendar size={14} />
                <span>Started {selectedThread.createdAt}</span>
              </div>
              <div className="flex items-center gap-1.5">
                <TrendingUp size={14} />
                <span>{selectedThread.totalReflections} reflections</span>
              </div>
            </div>
          </div>
          
          <div className="flex flex-wrap gap-2">
            {selectedThread.themes.map((theme, i) => (
              <motion.div
                key={i}
                className="px-3 py-1.5 rounded-full border border-[#CBA35D]/30 bg-[#CBA35D]/10 text-xs text-[#CBA35D]"
                initial={{ opacity: 0, scale: 0.8 }}
                animate={{ opacity: 1, scale: 1 }}
                transition={{ delay: i * 0.05 }}
              >
                {theme}
              </motion.div>
            ))}
          </div>
        </div>
      </motion.header>
      
      <div className="flex-1 overflow-hidden flex flex-col lg:flex-row">
        {/* Timeline View */}
        <div className="flex-1 overflow-y-auto px-4 lg:px-8 py-6 lg:py-8">
          {/* Reflection Composer */}
          <div className="max-w-4xl mx-auto mb-8">
            <div className="mirror-glass rounded-2xl p-6 border border-[#30303A]/40">
              <textarea
                className="w-full bg-transparent border border-[#30303A]/60 rounded-xl p-4 text-sm text-[#E5E5E5] placeholder:text-[#C4C4CF]/30 focus:outline-none focus:border-[#CBA35D]/70 resize-none"
                rows={4}
                placeholder="Drop your reflection here..."
                value={draft}
                onChange={(e) => setDraft(e.target.value)}
              />
              <div className="flex items-center justify-between gap-3 mt-4">
                {error && (
                  <p className="text-xs text-red-400 truncate max-w-[60%]">
                    {error}
                  </p>
                )}
                <button
                  onClick={handleSend}
                  disabled={loading}
                  className="ml-auto px-6 py-2.5 rounded-full bg-[#CBA35D] text-black text-sm font-medium hover:bg-[#D8B57A] transition disabled:opacity-60 disabled:cursor-not-allowed"
                >
                  {loading ? "Reflecting…" : "Mirror Back"}
                </button>
              </div>
            </div>
          </div>

          <div className="max-w-4xl mx-auto relative">
            {/* Timeline line */}
            <div
              className="hidden lg:block absolute left-8 top-0 bottom-0 w-px"
              style={{
                background: 'linear-gradient(to bottom, #CBA35D, rgba(48, 48, 58, 0.3), transparent)'
              }}
            />
            
            <div className="space-y-8 lg:space-y-12">
              {selectedThread.items.map((item, index) => (
                <motion.div
                  key={item.id}
                  className="relative lg:pl-20"
                  initial={{ opacity: 0, x: -20 }}
                  animate={{ opacity: 1, x: 0 }}
                  transition={{ delay: index * 0.1 }}
                >
                  {/* Timeline node - Desktop only */}
                  <motion.div
                    className="hidden lg:flex absolute left-6 top-8 w-5 h-5 rounded-full border-2 border-[#CBA35D] bg-[#0B0B0D] items-center justify-center"
                    whileHover={{ scale: 1.3 }}
                  >
                    <div className="w-2 h-2 rounded-full bg-[#CBA35D]" />
                  </motion.div>
                  
                  {/* Date label */}
                  <div className="flex items-center gap-2 mb-3 lg:absolute lg:left-0 lg:top-0 lg:mb-0 text-xs text-[#C4C4CF]/40 lg:w-16 lg:text-right lg:pr-10">
                    <Calendar size={12} className="lg:hidden" />
                    <span>{item.date}</span>
                  </div>
                  
                  {/* Content */}
                  <div className="space-y-4">
                    <ReflectionCard
                      content={item.reflection}
                      timestamp={item.timestamp}
                      tone={tone}
                    />
                    
                    <div className="lg:pl-8">
                      <MirrorbackCard
                        content={item.mirrorback}
                        timestamp={item.timestamp}
                        evolutionSignals={item.evolutionSignals}
                        emotionalIntensity={item.emotionalIntensity}
                        tone={tone}
                      />
                    </div>
                  </div>
                </motion.div>
              ))}
            </div>
            
            {/* Mobile Context Toggle Button */}
            <motion.button
              onClick={() => setIsContextOpen(!isContextOpen)}
              className="lg:hidden mt-8 mb-24 w-full p-4 rounded-2xl border border-[#CBA35D]/40 bg-[#0B0B0D]/90 backdrop-blur-xl flex items-center justify-between shadow-lg"
              style={{
                boxShadow: '0 0 20px rgba(203, 163, 93, 0.15)'
              }}
              whileTap={{ scale: 0.98 }}
              whileHover={{ borderColor: 'rgba(203, 163, 93, 0.6)' }}
            >
              <span className="text-sm uppercase tracking-wider text-[#CBA35D]">
                Thread Context
              </span>
              {isContextOpen ? (
                <ChevronUp size={18} className="text-[#CBA35D]" />
              ) : (
                <ChevronDown size={18} className="text-[#CBA35D]" />
              )}
            </motion.button>
            
            {/* Mobile Context Panel - Collapsible */}
            <AnimatePresence>
              {isContextOpen && (
                <motion.div
                  className="lg:hidden mt-4 mb-20"
                  initial={{ height: 0, opacity: 0 }}
                  animate={{ height: 'auto', opacity: 1 }}
                  exit={{ height: 0, opacity: 0 }}
                  transition={{ duration: 0.3, ease: [0.23, 1, 0.32, 1] }}
                >
                  <div className="space-y-6 overflow-hidden">
                    {/* Evolution Summary */}
                    <div className="mirror-glass rounded-2xl p-4 border border-[#30303A]/30">
                      <h4 className="text-sm text-[#E5E5E5] mb-4">Evolution Trajectory</h4>
                      
                      <div className="space-y-3">
                        {[
                          { type: 'Growth moments', count: 3, color: '#4ED4A7' },
                          { type: 'Loops detected', count: 2, color: '#F5A623' },
                          { type: 'Breakthroughs', count: 1, color: '#FFD700' },
                        ].map((stat, i) => (
                          <div key={i} className="flex items-center justify-between text-xs">
                            <span className="text-[#C4C4CF]/70">{stat.type}</span>
                            <div className="flex items-center gap-2">
                              <span className="text-[#E5E5E5]">{stat.count}</span>
                              <div
                                className="w-2 h-2 rounded-full"
                                style={{ backgroundColor: stat.color }}
                              />
                            </div>
                          </div>
                        ))}
                      </div>
                    </div>
                    
                    {/* Related Tensions */}
                    <div className="mirror-glass rounded-2xl p-4 border border-[#30303A]/30">
                      <h4 className="text-sm text-[#E5E5E5] mb-4">This thread touches:</h4>
                      
                      <div className="space-y-2.5">
                        {['Self-reliance', 'Vulnerability', 'Pattern recognition'].map((tension, i) => (
                          <motion.div
                            key={i}
                            className="px-3 py-2.5 rounded-xl bg-[#0B0B0D]/50 border border-[#30303A]/20 text-xs text-[#C4C4CF]/70"
                            whileHover={{ scale: 1.02, borderColor: 'rgba(203, 163, 93, 0.3)' }}
                          >
                            {tension}
                          </motion.div>
                        ))}
                      </div>
                    </div>
                    
                    {/* Thread Summary */}
                    <div className="p-4 rounded-2xl border border-[#3A8BFF]/20 bg-[#3A8BFF]/5">
                      <h4 className="text-xs uppercase tracking-wider text-[#3A8BFF] mb-3">
                        Summary
                      </h4>
                      <p className="text-xs text-[#C4C4CF]/70 leading-relaxed">
                        This thread explores the tension between awareness and action, circling around patterns of self-observation without change.
                      </p>
                    </div>
                  </div>
                </motion.div>
              )}
            </AnimatePresence>
          </div>
        </div>
        
        {/* Right Context Panel - Desktop Only */}
        <motion.div
          className="hidden lg:block w-80 border-l border-[#30303A]/20 p-6 overflow-y-auto"
          initial={{ x: 320 }}
          animate={{ x: 0 }}
          transition={{ duration: 0.6, ease: [0.23, 1, 0.32, 1] }}
        >
          <h3 className="text-sm uppercase tracking-wider text-[#CBA35D]/70 mb-6">
            Thread Context
          </h3>
          
          <div className="space-y-6">
            {/* Evolution Summary */}
            <div className="mirror-glass rounded-2xl p-4 border border-[#30303A]/30">
              <h4 className="text-sm text-[#E5E5E5] mb-4">Evolution Trajectory</h4>
              
              <div className="space-y-3">
                {[
                  { type: 'Growth moments', count: 3, color: '#4ED4A7' },
                  { type: 'Loops detected', count: 2, color: '#F5A623' },
                  { type: 'Breakthroughs', count: 1, color: '#FFD700' },
                ].map((stat, i) => (
                  <div key={i} className="flex items-center justify-between text-xs">
                    <span className="text-[#C4C4CF]/70">{stat.type}</span>
                    <div className="flex items-center gap-2">
                      <span className="text-[#E5E5E5]">{stat.count}</span>
                      <div
                        className="w-2 h-2 rounded-full"
                        style={{ backgroundColor: stat.color }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>
            
            {/* Related Tensions */}
            <div className="mirror-glass rounded-2xl p-4 border border-[#30303A]/30">
              <h4 className="text-sm text-[#E5E5E5] mb-4">This thread touches:</h4>
              
              <div className="space-y-2.5">
                {['Self-reliance', 'Vulnerability', 'Pattern recognition'].map((tension, i) => (
                  <motion.div
                    key={i}
                    className="px-3 py-2.5 rounded-xl bg-[#0B0B0D]/50 border border-[#30303A]/20 text-xs text-[#C4C4CF]/70"
                    whileHover={{ scale: 1.02, borderColor: 'rgba(203, 163, 93, 0.3)' }}
                  >
                    {tension}
                  </motion.div>
                ))}
              </div>
            </div>
            
            {/* Thread Summary */}
            <div className="p-4 rounded-2xl border border-[#3A8BFF]/20 bg-[#3A8BFF]/5">
              <h4 className="text-xs uppercase tracking-wider text-[#3A8BFF] mb-3">
                Summary
              </h4>
              <p className="text-xs text-[#C4C4CF]/70 leading-relaxed">
                This thread explores the tension between awareness and action, circling around patterns of self-observation without change.
              </p>
            </div>
          </div>
        </motion.div>
      </div>
    </div>
  );
}

// Mock data
const mockThread: ThreadData = {
  id: '1',
  title: 'The Awareness Paradox',
  createdAt: '2 weeks ago',
  totalReflections: 8,
  themes: ['Pattern Recognition', 'Change', 'Self-Observation'],
  items: [
    {
      id: '1',
      date: 'Dec 4',
      reflection: "I keep circling back to the same patterns. It's like I know what needs to change, but I can't seem to actually do it.",
      mirrorback: "Because awareness isn't the lever you think it is. You're treating it like a switch—see the pattern, flip it, done. But patterns exist in the body, in habit, in the thousand micro-decisions that happen before conscious thought even arrives.",
      timestamp: '2 hours ago',
      evolutionSignals: ['loop', 'growth'],
      emotionalIntensity: 0.72,
    },
    {
      id: '2',
      date: 'Dec 3',
      reflection: 'Maybe I need to stop analyzing and just... act differently. But every time I try, it feels fake.',
      mirrorback: "Of course it feels fake. You're performing change instead of allowing it. There's a difference between forcing yourself into a new behavior and actually shifting the internal logic that drives the old one.\n\nWhat if 'fake' is just unfamiliar? What if the real question is: can you tolerate discomfort long enough for new patterns to become natural?",
      timestamp: 'yesterday',
      evolutionSignals: ['breakthrough'],
      emotionalIntensity: 0.65,
    },
    {
      id: '3',
      date: 'Dec 1',
      reflection: 'I wonder if I actually want to change, or if I just want to feel like the kind of person who wants to change.',
      mirrorback: "Now you're getting somewhere. That's the real mirror.\n\nDesiring transformation and performing the desire for transformation are not the same thing. One requires risk. The other requires an audience.",
      timestamp: '3 days ago',
      evolutionSignals: ['growth', 'breakthrough'],
      emotionalIntensity: 0.88,
    },
  ],
};
