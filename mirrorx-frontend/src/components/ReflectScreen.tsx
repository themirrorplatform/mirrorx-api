import React, { useState } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { InputComposer } from './InputComposer';
import { ReflectionCard } from './ReflectionCard';
import { MirrorbackCard } from './MirrorbackCard';
import { EvolutionType } from './EvolutionBadge';
import { Tone } from './Sidebar';
import { ChevronDown, ChevronUp } from 'lucide-react';
import { sendReflection } from '../api/mirrorx';

interface ReflectionPair {
  id: string;
  reflection: string;
  mirrorback: string;
  timestamp: string;
  evolutionSignals?: EvolutionType[];
  emotionalIntensity?: number;
}

interface ReflectScreenProps {
  tone: Tone;
  threadId?: string;
  userId: string;
}

export function ReflectScreen({ tone, threadId, userId }: ReflectScreenProps) {
  const [pairs, setPairs] = useState<ReflectionPair[]>([
    {
      id: '1',
      reflection: "I keep circling back to the same patterns. It's like I know what needs to change, but I can't seem to actually do it. Why is awareness not enough?",
      mirrorback: "Because awareness isn't the lever you think it is. You're treating it like a switch—see the pattern, flip it, done. But patterns exist in the body, in habit, in the thousand micro-decisions that happen before conscious thought even arrives.\n\nYou're stuck in observation mode. Watching yourself repeat the loop, narrating it, maybe even understanding it. But understanding is just another form of circling. The real question isn't 'why can't I change?' It's 'what am I protecting by staying the same?'",
      timestamp: '2 hours ago',
      evolutionSignals: ['loop', 'growth'],
      emotionalIntensity: 0.72,
    },
  ]);
  const [isStreamOpen, setIsStreamOpen] = useState(false);
  const [conversationId, setConversationId] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  
  const handleReflect = async (content: string) => {
    setLoading(true);
    setError(null);
    
    try {
      const resp = await sendReflection({
        userId,
        text: content,
        conversationId: threadId ?? conversationId,
      });
      
      const newPair: ReflectionPair = {
        id: resp.reflection_id,
        reflection: resp.reflection ?? content,
        mirrorback: resp.mirrorback,
        timestamp: 'just now',
        evolutionSignals: (resp.evolution_signals ?? []).map((s: any) => s.type || 'growth') as EvolutionType[],
        emotionalIntensity: resp.emotional_state?.intensity ?? undefined,
      };
      
      if (resp.conversation_id) {
        setConversationId(resp.conversation_id);
      }
      
      setPairs([newPair, ...pairs]);
    } catch (err: any) {
      console.error('Error sending reflection:', err);
      setError(err.message || 'Failed to send reflection');
      
      // Still show user's reflection even if API fails (with placeholder mirrorback)
      const fallbackPair: ReflectionPair = {
        id: Date.now().toString(),
        reflection: content,
        mirrorback: "Unable to process reflection at this time. Please try again.",
        timestamp: 'just now',
      };
      setPairs([fallbackPair, ...pairs]);
    } finally {
      setLoading(false);
    }
  };
  
  return (
    <div className="flex-1 h-screen overflow-hidden flex flex-col bg-black">
      {/* Header */}
      <motion.header
        className="border-b border-[#30303A]/20 px-4 lg:px-8 py-6 lg:py-6 mt-12 lg:mt-0"
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5 }}
      >
        <h1 className="text-[#E5E5E5] mb-2 text-3xl lg:text-[3.75rem]">
          Reflection
        </h1>
        <p className="text-sm text-[#C4C4CF]/60">
          Write what's true. See what's beneath.
        </p>
      </motion.header>
      
      <div className="flex-1 overflow-hidden flex flex-col lg:flex-row">
        {/* Mobile Layout - Composer prioritized */}
        <div className="flex-1 flex flex-col lg:hidden overflow-hidden">
          {/* Input Composer - Takes space but not all */}
          <div className="flex-shrink-0 px-4 py-6 overflow-y-auto">
            <div className="w-full max-w-3xl">
              <InputComposer onSubmit={handleReflect} tone={tone} loading={loading} error={error} />
            </div>
          </div>
          
          {/* Spacer to push button to bottom */}
          <div className="flex-1 min-h-0" />
          
          {/* Mobile Stream Toggle Button - Fixed at bottom */}
          {pairs.length > 0 && (
            <motion.button
              onClick={() => setIsStreamOpen(!isStreamOpen)}
              className="flex-shrink-0 mx-4 mb-20 p-4 rounded-2xl border border-[#30303A]/30 bg-[#0B0B0D]/80 backdrop-blur-xl flex items-center justify-between"
              whileTap={{ scale: 0.98 }}
            >
              <div className="flex items-center gap-2">
                <span className="text-sm uppercase tracking-wider text-[#CBA35D]/70">
                  Reflection Stream
                </span>
                <span className="text-xs text-[#C4C4CF]/40">
                  {pairs.length} {pairs.length === 1 ? 'exchange' : 'exchanges'}
                </span>
              </div>
              {isStreamOpen ? (
                <ChevronDown size={18} className="text-[#CBA35D]" />
              ) : (
                <ChevronUp size={18} className="text-[#CBA35D]" />
              )}
            </motion.button>
          )}
          
          {/* Mobile Stream Panel - Collapsible */}
          <AnimatePresence>
            {isStreamOpen && (
              <motion.div
                className="overflow-hidden"
                initial={{ height: 0 }}
                animate={{ height: '60vh' }}
                exit={{ height: 0 }}
                transition={{ duration: 0.4, ease: [0.23, 1, 0.32, 1] }}
              >
                <div className="h-full overflow-y-auto px-4 pb-20 space-y-4 border-t border-[#30303A]/20">
                  <div className="sticky top-0 bg-black/95 backdrop-blur-sm py-4 z-10">
                    <h3 className="text-xs uppercase tracking-wider text-[#CBA35D]/70">
                      Your Reflections
                    </h3>
                  </div>
                  
                  <AnimatePresence mode="popLayout">
                    {pairs.map((pair, index) => (
                      <motion.div
                        key={pair.id}
                        className="space-y-4"
                        layout
                        initial={{ opacity: 0, scale: 0.9 }}
                        animate={{ opacity: 1, scale: 1 }}
                        exit={{ opacity: 0, scale: 0.9 }}
                        transition={{ duration: 0.4, delay: index * 0.05 }}
                      >
                        <ReflectionCard
                          content={pair.reflection}
                          timestamp={pair.timestamp}
                          tone={tone}
                        />
                        
                        <MirrorbackCard
                          content={pair.mirrorback}
                          timestamp={pair.timestamp}
                          evolutionSignals={pair.evolutionSignals}
                          emotionalIntensity={pair.emotionalIntensity}
                          tone={tone}
                        />
                        
                        {index < pairs.length - 1 && (
                          <div className="h-px w-full bg-gradient-to-r from-transparent via-[#30303A]/20 to-transparent my-4" />
                        )}
                      </motion.div>
                    ))}
                  </AnimatePresence>
                </div>
              </motion.div>
            )}
          </AnimatePresence>
        </div>
        
        {/* Desktop Layout - Original side-by-side */}
        <div className="hidden lg:flex flex-1 overflow-hidden">
          {/* Center - Input Composer */}
          <div className="flex-1 flex flex-col items-center overflow-y-auto px-8 py-12">
            <div className="w-full max-w-3xl space-y-8">
              <InputComposer onSubmit={handleReflect} tone={tone} loading={loading} error={error} />
            </div>
          </div>
          
          {/* Right - Mirrorback Stream */}
          <motion.div
            className="w-[480px] border-l border-[#30303A]/10 overflow-y-auto p-6 space-y-6"
            initial={{ x: 480 }}
            animate={{ x: 0 }}
            transition={{ duration: 0.6, ease: [0.23, 1, 0.32, 1], delay: 0.2 }}
          >
            <div className="sticky top-0 bg-black/95 backdrop-blur-sm pb-4 z-10">
              <h3 className="text-sm uppercase tracking-wider text-[#CBA35D]/70">
                Reflection Stream
              </h3>
              <p className="text-xs text-[#C4C4CF]/40 mt-1">
                {pairs.length} {pairs.length === 1 ? 'exchange' : 'exchanges'}
              </p>
            </div>
            
            <AnimatePresence mode="popLayout">
              {pairs.map((pair, index) => (
                <motion.div
                  key={pair.id}
                  className="space-y-4"
                  layout
                  initial={{ opacity: 0, scale: 0.9 }}
                  animate={{ opacity: 1, scale: 1 }}
                  exit={{ opacity: 0, scale: 0.9 }}
                  transition={{ duration: 0.4, delay: index * 0.05 }}
                >
                  <ReflectionCard
                    content={pair.reflection}
                    timestamp={pair.timestamp}
                    tone={tone}
                  />
                  
                  <MirrorbackCard
                    content={pair.mirrorback}
                    timestamp={pair.timestamp}
                    evolutionSignals={pair.evolutionSignals}
                    emotionalIntensity={pair.emotionalIntensity}
                    tone={tone}
                  />
                  
                  {index < pairs.length - 1 && (
                    <div className="h-px w-full bg-gradient-to-r from-transparent via-[#30303A]/20 to-transparent my-6" />
                  )}
                </motion.div>
              ))}
            </AnimatePresence>
          </motion.div>
        </div>
      </div>
    </div>
  );
}

// Mock mirrorback generator
function generateMirrorback(reflection: string, tone: Tone): string {
  const responses: Record<Tone, string[]> = {
    soft: [
      "What I'm hearing is a tension between wanting and allowing. You're noticing something important here—there's a gentleness that might be needed.\n\nConsider: what if the resistance itself is trying to tell you something? Not as an obstacle, but as information.",
    ],
    direct: [
      "You're dancing around the real question. Cut through the narrative and ask: what are you actually avoiding?\n\nThe pattern you're describing isn't random. It's serving something. Find that something.",
    ],
    playful: [
      "Ooh, interesting loop you've got there. It's like you're playing hide and seek with yourself, and you keep looking in the same closet.\n\nWhat if the answer isn't hiding where you think it is? What if it's in a completely different room?",
    ],
    austere: [
      "The pattern exists. You observe it. Observation continues.\n\nWhat changes between observation and action? Locate that gap.",
    ],
    silent: [
      "...\n\nThe space between knowing and doing—what lives there?",
    ],
    provocative: [
      "So you're aware. Congratulations. And you're still stuck. Which means awareness is your comfort zone, not your solution.\n\nMaybe you don't actually want to change. Maybe you want to feel noble about noticing. Prove me wrong.",
    ],
  };
  
  const toneResponses = responses[tone];
  return toneResponses[Math.floor(Math.random() * toneResponses.length)];
}

function getRandomSignals(): EvolutionType[] {
  const allSignals: EvolutionType[] = ['growth', 'loop', 'regression', 'breakthrough', 'stagnation'];
  const count = Math.random() > 0.5 ? 1 : 2;
  const shuffled = [...allSignals].sort(() => Math.random() - 0.5);
  return shuffled.slice(0, count);
}
