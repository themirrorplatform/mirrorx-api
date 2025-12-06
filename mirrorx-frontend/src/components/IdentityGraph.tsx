import React, { useState, useRef, useEffect } from 'react';
import { motion, AnimatePresence } from 'motion/react';
import { Tone } from './Sidebar';

interface Node {
  id: string;
  label: string;
  x: number;
  y: number;
  type: 'core' | 'belief' | 'tension' | 'paradox';
  strength: number;
}

interface Edge {
  from: string;
  to: string;
  type: 'normal' | 'loop' | 'contradiction' | 'paradox';
  strength: number;
}

interface Tension {
  name: string;
  strength: number;
  description: string;
}

interface IdentityGraphProps {
  tone: Tone;
}

export function IdentityGraph({ tone }: IdentityGraphProps) {
  const canvasRef = useRef<HTMLCanvasElement>(null);
  const [hoveredNode, setHoveredNode] = useState<Node | null>(null);
  const [selectedView, setSelectedView] = useState<'graph' | 'tensions' | 'loops'>('graph');
  
  const nodes: Node[] = [
    { id: '1', label: 'Self-Reliance', x: 400, y: 300, type: 'core', strength: 0.9 },
    { id: '2', label: 'Need for Connection', x: 600, y: 250, type: 'tension', strength: 0.7 },
    { id: '3', label: 'Fear of Vulnerability', x: 500, y: 450, type: 'belief', strength: 0.8 },
    { id: '4', label: 'Desire for Authenticity', x: 700, y: 400, type: 'paradox', strength: 0.85 },
    { id: '5', label: 'Control', x: 300, y: 200, type: 'core', strength: 0.75 },
    { id: '6', label: 'Trust Issues', x: 350, y: 450, type: 'belief', strength: 0.6 },
  ];
  
  const edges: Edge[] = [
    { from: '1', to: '2', type: 'contradiction', strength: 0.8 },
    { from: '1', to: '3', type: 'normal', strength: 0.7 },
    { from: '2', to: '4', type: 'paradox', strength: 0.9 },
    { from: '3', to: '4', type: 'contradiction', strength: 0.85 },
    { from: '5', to: '1', type: 'loop', strength: 0.75 },
    { from: '5', to: '6', type: 'normal', strength: 0.7 },
    { from: '6', to: '3', type: 'loop', strength: 0.6 },
  ];
  
  const tensions: Tension[] = [
    {
      name: 'Independence vs Connection',
      strength: 0.85,
      description: 'Strong pull between self-reliance and need for others',
    },
    {
      name: 'Authenticity vs Protection',
      strength: 0.72,
      description: 'Wanting to be real while guarding vulnerability',
    },
    {
      name: 'Control vs Trust',
      strength: 0.68,
      description: 'Difficulty releasing control to build genuine trust',
    },
  ];
  
  useEffect(() => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    
    const ctx = canvas.getContext('2d');
    if (!ctx) return;
    
    const dpr = window.devicePixelRatio || 1;
    
    // Set canvas size - larger on mobile to allow scrolling
    const isMobile = window.innerWidth < 1024;
    const canvasWidth = isMobile ? 800 : canvas.offsetWidth;
    const canvasHeight = isMobile ? 800 : canvas.offsetHeight;
    
    canvas.width = canvasWidth * dpr;
    canvas.height = canvasHeight * dpr;
    ctx.scale(dpr, dpr);
    
    const width = canvasWidth;
    const height = canvasHeight;
    
    // Clear canvas
    ctx.clearRect(0, 0, width, height);
    
    // Draw edges
    edges.forEach((edge) => {
      const fromNode = nodes.find((n) => n.id === edge.from);
      const toNode = nodes.find((n) => n.id === edge.to);
      if (!fromNode || !toNode) return;
      
      ctx.save();
      
      // Edge styling based on type
      if (edge.type === 'contradiction') {
        ctx.strokeStyle = `rgba(203, 163, 93, ${edge.strength * 0.6})`;
        ctx.lineWidth = 2.5;
        ctx.setLineDash([]);
        
        // Draw dual-color braid effect
        const gradient = ctx.createLinearGradient(fromNode.x, fromNode.y, toNode.x, toNode.y);
        gradient.addColorStop(0, 'rgba(203, 163, 93, 0.6)');
        gradient.addColorStop(0.5, 'rgba(240, 100, 73, 0.6)');
        gradient.addColorStop(1, 'rgba(203, 163, 93, 0.6)');
        ctx.strokeStyle = gradient;
      } else if (edge.type === 'paradox') {
        const gradient = ctx.createLinearGradient(fromNode.x, fromNode.y, toNode.x, toNode.y);
        gradient.addColorStop(0, 'rgba(203, 163, 93, 0.5)');
        gradient.addColorStop(0.5, 'rgba(174, 85, 255, 0.5)');
        gradient.addColorStop(1, 'rgba(203, 163, 93, 0.5)');
        ctx.strokeStyle = gradient;
        ctx.lineWidth = 2;
        ctx.setLineDash([]);
      } else if (edge.type === 'loop') {
        ctx.strokeStyle = `rgba(245, 166, 35, ${edge.strength * 0.5})`;
        ctx.lineWidth = 3;
        ctx.setLineDash([]);
      } else {
        ctx.strokeStyle = `rgba(229, 229, 229, ${edge.strength * 0.3})`;
        ctx.lineWidth = 1.5;
        ctx.setLineDash([]);
      }
      
      ctx.beginPath();
      ctx.moveTo(fromNode.x, fromNode.y);
      ctx.lineTo(toNode.x, toNode.y);
      ctx.stroke();
      
      ctx.restore();
    });
    
    // Draw nodes
    nodes.forEach((node) => {
      const isHovered = hoveredNode?.id === node.id;
      const radius = isHovered ? 32 : 28;
      
      ctx.save();
      
      // Outer glow
      const glowGradient = ctx.createRadialGradient(node.x, node.y, radius * 0.5, node.x, node.y, radius * 1.8);
      glowGradient.addColorStop(0, `rgba(203, 163, 93, ${node.strength * 0.4})`);
      glowGradient.addColorStop(1, 'rgba(203, 163, 93, 0)');
      ctx.fillStyle = glowGradient;
      ctx.beginPath();
      ctx.arc(node.x, node.y, radius * 1.8, 0, Math.PI * 2);
      ctx.fill();
      
      // Node outer glass
      const outerGradient = ctx.createRadialGradient(node.x, node.y - radius * 0.3, 0, node.x, node.y, radius);
      outerGradient.addColorStop(0, 'rgba(24, 24, 32, 0.9)');
      outerGradient.addColorStop(1, 'rgba(11, 11, 13, 0.8)');
      ctx.fillStyle = outerGradient;
      ctx.beginPath();
      ctx.arc(node.x, node.y, radius, 0, Math.PI * 2);
      ctx.fill();
      
      // Inner gold core
      const coreRadius = radius * (0.3 + node.strength * 0.3);
      const coreGradient = ctx.createRadialGradient(node.x, node.y, 0, node.x, node.y, coreRadius);
      coreGradient.addColorStop(0, `rgba(203, 163, 93, ${node.strength})`);
      coreGradient.addColorStop(1, `rgba(156, 124, 60, ${node.strength * 0.6})`);
      ctx.fillStyle = coreGradient;
      ctx.beginPath();
      ctx.arc(node.x, node.y, coreRadius, 0, Math.PI * 2);
      ctx.fill();
      
      // Border
      ctx.strokeStyle = isHovered ? 'rgba(203, 163, 93, 0.8)' : 'rgba(203, 163, 93, 0.3)';
      ctx.lineWidth = isHovered ? 2 : 1;
      ctx.beginPath();
      ctx.arc(node.x, node.y, radius, 0, Math.PI * 2);
      ctx.stroke();
      
      ctx.restore();
    });
    
  }, [hoveredNode]);
  
  const handleCanvasMouseMove = (e: React.MouseEvent<HTMLCanvasElement>) => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    
    const rect = canvas.getBoundingClientRect();
    const x = e.clientX - rect.left;
    const y = e.clientY - rect.top;
    
    const hovered = nodes.find((node) => {
      const dx = node.x - x;
      const dy = node.y - y;
      return Math.sqrt(dx * dx + dy * dy) < 32;
    });
    
    setHoveredNode(hovered || null);
  };
  
  return (
    <div className="flex-1 h-screen overflow-hidden flex flex-col bg-black">
      {/* Header */}
      <motion.header
        className="border-b border-[#30303A]/20 px-4 lg:px-8 py-6 lg:py-6 mt-12 lg:mt-0"
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
      >
        <div className="flex flex-col lg:flex-row lg:items-start justify-between gap-4 lg:gap-0">
          <div>
            <h1 className="text-[#E5E5E5] mb-2 text-3xl lg:text-[3.75rem]">
              Identity Graph
            </h1>
            <p className="text-sm text-[#C4C4CF]/60">
              Your evolving network of beliefs, tensions, and contradictions
            </p>
          </div>
          
          <div className="flex gap-2">
            {(['graph', 'tensions', 'loops'] as const).map((view) => (
              <motion.button
                key={view}
                onClick={() => setSelectedView(view)}
                className={`
                  px-3 lg:px-4 py-1.5 lg:py-2 rounded-2xl text-xs lg:text-sm capitalize
                  border transition-all duration-300
                  ${
                    selectedView === view
                      ? 'border-[#CBA35D]/50 bg-[#CBA35D]/10 text-[#CBA35D]'
                      : 'border-[#30303A]/20 text-[#C4C4CF] hover:border-[#30303A]/40'
                  }
                `}
                whileHover={{ scale: 1.02 }}
                whileTap={{ scale: 0.98 }}
              >
                {view}
              </motion.button>
            ))}
          </div>
        </div>
      </motion.header>
      
      <div className="flex-1 flex flex-col lg:flex-row overflow-hidden">
        {/* Main Canvas - Scrollable on mobile */}
        <div className="flex-1 relative overflow-auto lg:overflow-hidden">
          <div className="lg:w-full lg:h-full">
            <canvas
              ref={canvasRef}
              onMouseMove={handleCanvasMouseMove}
              onMouseLeave={() => setHoveredNode(null)}
              className="lg:w-full lg:h-full cursor-pointer"
              style={{
                width: window.innerWidth < 1024 ? '800px' : '100%',
                height: window.innerWidth < 1024 ? '800px' : '100%',
              }}
            />
          </div>
          
          {/* Node hover tooltip */}
          <AnimatePresence>
            {hoveredNode && (
              <motion.div
                className="absolute pointer-events-none mirror-glass rounded-xl p-3 lg:p-4 border border-[#CBA35D]/30"
                style={{
                  left: hoveredNode.x + 40,
                  top: hoveredNode.y - 20,
                  boxShadow: '0 0 40px rgba(203, 163, 93, 0.45)',
                }}
                initial={{ opacity: 0, scale: 0.9 }}
                animate={{ opacity: 1, scale: 1 }}
                exit={{ opacity: 0, scale: 0.9 }}
              >
                <h4 className="text-xs lg:text-sm text-[#CBA35D] mb-1">{hoveredNode.label}</h4>
                <p className="text-[10px] lg:text-xs text-[#C4C4CF]/60 capitalize">{hoveredNode.type}</p>
                <div className="mt-2">
                  <div className="text-[10px] lg:text-xs text-[#C4C4CF]/40 mb-1">Strength</div>
                  <div className="h-1.5 w-20 lg:w-24 bg-[#0B0B0D] rounded-full overflow-hidden">
                    <div
                      className="h-full rounded-full"
                      style={{
                        background: 'linear-gradient(to right, #9C7C3C, #CBA35D)',
                        width: `${hoveredNode.strength * 100}%`
                      }}
                    />
                  </div>
                </div>
              </motion.div>
            )}
          </AnimatePresence>
        </div>
        
        {/* Right Panel - Tensions */}
        <motion.div
          className="w-full lg:w-96 border-t lg:border-t-0 lg:border-l border-[#30303A]/20 p-4 lg:p-6 overflow-y-auto"
          initial={{ x: 384 }}
          animate={{ x: 0 }}
          transition={{ duration: 0.6, ease: [0.23, 1, 0.32, 1] }}
        >
          <h3 className="text-xs lg:text-sm uppercase tracking-wider text-[#CBA35D]/70 mb-4 lg:mb-6">
            Active Tensions
          </h3>
          
          <div className="space-y-3 lg:space-y-4">
            {tensions.map((tension, i) => (
              <motion.div
                key={i}
                className="mirror-glass rounded-xl p-3 lg:p-4 border border-[#30303A]/30"
                initial={{ opacity: 0, y: 20 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: i * 0.1 }}
              >
                <div className="flex items-start justify-between mb-2 lg:mb-3">
                  <h4 className="text-xs lg:text-sm text-[#E5E5E5]">{tension.name}</h4>
                  <span className="text-xs text-[#CBA35D]">{Math.round(tension.strength * 100)}%</span>
                </div>
                
                <p className="text-[10px] lg:text-xs text-[#C4C4CF]/60 mb-2 lg:mb-3">{tension.description}</p>
                
                <div className="h-1.5 bg-[#0B0B0D] rounded-full overflow-hidden">
                  <motion.div
                    className="h-full rounded-full"
                    style={{
                      background: 'linear-gradient(to right, #3A8BFF, #CBA35D, #F06449)',
                    }}
                    initial={{ width: 0 }}
                    animate={{ width: `${tension.strength * 100}%` }}
                    transition={{ duration: 1, delay: 0.3 + i * 0.1 }}
                  />
                </div>
              </motion.div>
            ))}
          </div>
          
          <div className="mt-6 lg:mt-8 p-3 lg:p-4 rounded-xl border border-[#AE55FF]/20 bg-[#AE55FF]/5">
            <h4 className="text-[10px] lg:text-xs uppercase tracking-wider text-[#AE55FF] mb-2">
              Paradox Detection
            </h4>
            <p className="text-[10px] lg:text-xs text-[#C4C4CF]/60">
              2 active paradoxes detected in your identity network. These represent simultaneously held contradictory beliefs.
            </p>
          </div>
        </motion.div>
      </div>
    </div>
  );
}
