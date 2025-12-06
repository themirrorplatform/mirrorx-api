"""
MirrorX GGUF Provider

Loads and serves GGUF quantized models (via llama-cpp-python).
Supports local GGUF models like Llama, Mistral, and future MirrorCore models.

Install: pip install llama-cpp-python
"""

import os
from typing import List, Dict, Optional
import logging

from .llm_base import LLMProvider

logger = logging.getLogger(__name__)


class GGUFProvider(LLMProvider):
    """
    GGUF model provider using llama-cpp-python.
    
    Loads quantized models (Q4, Q5, Q8) for local inference.
    Supports GPU acceleration via gpu_layers parameter.
    """

    def __init__(
        self,
        model_path: str,
        context_window: int = 4096,
        threads: int = 4,
        gpu_layers: int = 0,
        temperature: float = 0.7,
        top_p: float = 0.9,
        verbose: bool = False,
    ):
        """
        Initialize GGUF provider.

        Args:
            model_path: Path to .gguf model file
            context_window: Context window size (n_ctx)
            threads: Number of CPU threads
            gpu_layers: Number of layers to offload to GPU (-1 = all, 0 = CPU only)
            temperature: Default sampling temperature
            top_p: Default nucleus sampling parameter
            verbose: Enable verbose logging
        """
        try:
            from llama_cpp import Llama
        except ImportError:
            raise RuntimeError(
                "llama-cpp-python not installed. Install with: pip install llama-cpp-python"
            )

        self.model_path = model_path
        self.context_window = context_window
        self.threads = threads
        self.gpu_layers = gpu_layers
        self.temperature = temperature
        self.top_p = top_p
        self.verbose = verbose

        # Verify model file exists
        if not os.path.exists(model_path):
            raise FileNotFoundError(f"GGUF model not found: {model_path}")

        logger.info(f"Loading GGUF model: {model_path}")

        # Load model
        self.llm = Llama(
            model_path=model_path,
            n_ctx=context_window,
            n_threads=threads,
            n_gpu_layers=gpu_layers,
            logits_all=False,
            embedding=False,
            verbose=verbose,
        )

        logger.info(f"GGUF model loaded. Context: {context_window}, GPU layers: {gpu_layers}")

    async def chat(
        self,
        messages: List[Dict[str, str]],
        max_tokens: Optional[int] = None,
        temperature: Optional[float] = None,
        top_p: Optional[float] = None,
        timeout: Optional[int] = None,
    ) -> str:
        """
        Generate a chat completion using GGUF model.

        Args:
            messages: List of message dicts
            max_tokens: Max tokens to generate
            temperature: Sampling temperature
            top_p: Nucleus sampling
            timeout: Not used for local GGUF (synchronous)

        Returns:
            Assistant response text
        """
        t = temperature if temperature is not None else self.temperature
        p = top_p if top_p is not None else self.top_p
        max_tok = max_tokens or 512

        try:
            # llama-cpp-python recent versions support OpenAI-style chat completion
            response = self.llm.create_chat_completion(
                messages=messages,
                temperature=t,
                top_p=p,
                max_tokens=max_tok,
            )

            content = response["choices"][0]["message"]["content"]
            logger.debug(f"GGUF response ({len(content)} chars)")
            return content

        except Exception as e:
            logger.error(f"GGUF chat completion failed: {e}")
            raise RuntimeError(f"GGUF provider error: {e}")

    async def health_check(self) -> bool:
        """
        Check if model is loaded and ready.

        Returns:
            True if model is available
        """
        try:
            # Quick inference to verify model works
            response = self.llm.create_chat_completion(
                messages=[{"role": "user", "content": "Hi"}],
                max_tokens=10,
                temperature=0.0,
            )
            return "choices" in response and len(response["choices"]) > 0
        except Exception as e:
            logger.error(f"GGUF health check failed: {e}")
            return False

    def model_info(self) -> Dict[str, any]:
        """
        Return GGUF model metadata.

        Returns:
            Dict with model info
        """
        return {
            "provider": "gguf",
            "model_path": self.model_path,
            "context_window": self.context_window,
            "threads": self.threads,
            "gpu_layers": self.gpu_layers,
            "temperature": self.temperature,
            "top_p": self.top_p,
        }
