#!/bin/bash
# MirrorX Local Models - Quick Start Script
# Run this to get local models working in 5 minutes

set -e

echo "=========================================="
echo "MirrorX Local Models - Quick Start"
echo "=========================================="
echo ""

# Step 1: Install dependencies
echo "1. Installing dependencies..."
pip install -q llama-cpp-python pyyaml 2>/dev/null || pip install llama-cpp-python pyyaml
echo "   ✓ Dependencies installed"
echo ""

# Step 2: Create directories
echo "2. Creating directories..."
mkdir -p ./models/mirrorx
mkdir -p ./config
echo "   ✓ Directories created"
echo ""

# Step 3: Check if config exists
echo "3. Checking configuration..."
if [ ! -f "./config/local_models.yaml" ]; then
    echo "   ⚠ config/local_models.yaml not found"
    echo "   → Edit config/local_models.yaml to configure providers"
else
    echo "   ✓ config/local_models.yaml found"
fi
echo ""

# Step 4: Test local router
echo "4. Testing local router..."
python3 << 'EOF'
import asyncio
import sys

try:
    from local.config import get_router, check_provider_health
    
    async def test():
        try:
            print("   Testing router initialization...", end=" ")
            router = get_router()
            print("✓")
            
            print("   Checking provider health...", end=" ")
            health = await check_provider_health()
            
            available = [p for p, h in health.items() if h]
            unavailable = [p for p, h in health.items() if not h]
            
            if available:
                print(f"✓ ({', '.join(available)} available)")
            else:
                print("⚠ (none available yet)")
            
            if unavailable:
                print(f"   Unavailable: {', '.join(unavailable)}")
                
        except Exception as e:
            print(f"✗ Error: {e}")
            sys.exit(1)
    
    asyncio.run(test())
    
except ImportError as e:
    print(f"✗ Import error: {e}")
    print("   Make sure you're in the mirrorx-api directory")
    sys.exit(1)
EOF
echo ""

# Step 5: Setup guide
echo "5. Next steps:"
echo ""
echo "   Option A: Use GGUF Models (Fastest)"
echo "   ───────────────────────────────────"
echo "   1. Download a GGUF model:"
echo "      cd ./models/mirrorx"
echo "      wget https://huggingface.co/.../model.gguf"
echo "      cd ../.."
echo ""
echo "   2. Update config/local_models.yaml:"
echo "      providers:"
echo "        gguf:"
echo "          model_path: './models/mirrorx/model.gguf'"
echo ""
echo "   3. Test:"
echo "      python -m local.examples"
echo ""
echo ""
echo "   Option B: Use Ollama (Easiest)"
echo "   ────────────────────────────"
echo "   1. Install from: https://ollama.ai"
echo ""
echo "   2. Pull a model:"
echo "      ollama pull llama3:8b"
echo ""
echo "   3. Start service:"
echo "      ollama serve"
echo ""
echo "   4. Update config/local_models.yaml:"
echo "      providers:"
echo "        ollama:"
echo "          model: 'llama3:8b'"
echo ""
echo "   5. Test (in another terminal):"
echo "      python -m local.examples"
echo ""
echo ""
echo "   Option C: Hybrid (Best)"
echo "   ──────────────────────"
echo "   1. Set up both GGUF and Ollama"
echo ""
echo "   2. Update config to use both:"
echo "      default_provider: 'gguf'"
echo "      modes:"
echo "        semantic_analysis: 'gguf'  # Fast"
echo "        logic_map: 'ollama'        # Capable"
echo "        mirrorback_voice: 'cloud'  # Best quality"
echo ""
echo "   3. Test:"
echo "      python -m local.examples"
echo ""

echo "=========================================="
echo "Quick Start Complete!"
echo "=========================================="
echo ""
echo "For detailed setup, see:"
echo "  - local/README.md"
echo "  - LOCAL_MODELS_GUIDE.md"
echo "  - local/INTEGRATION.md"
echo ""
