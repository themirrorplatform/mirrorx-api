from typing import List, Dict
import asyncio

try:
    from llama_cpp import Llama
except ImportError as e:
    raise RuntimeError(
        "llama-cpp-python is not installed. "
        "Install it locally with `pip install llama-cpp-python`."
    ) from e


class LocalLlamaWorker:
    """
    Local GGUF model using llama-cpp-python.

    This worker is meant for your local machine or a dedicated inference box,
    NOT the lightweight Cloud Run container.
    """

    def __init__(self, model_path: str, context_size: int = 4096):
        self.llm = Llama(
            model_path=model_path,
            n_ctx=context_size,
            n_threads=4,   # tweak based on your CPU
            n_gpu_layers=0 # CPU only; set >0 if you have GPU support
        )

    async def mirrorback(self, messages: List[Dict[str, str]]) -> str:
        """
        messages = [{"role": "system"/"user"/"assistant", "content": "..."}]
        We wrap the sync llama call in a thread so orchestrator stays async.
        """
        loop = asyncio.get_running_loop()
        return await loop.run_in_executor(None, self._call, messages)

    def _call(self, messages: List[Dict[str, str]]) -> str:
        # convert to llama.cpp chat format
        chat_messages = [
            {"role": m["role"], "content": m["content"]} for m in messages
        ]
        result = self.llm.create_chat_completion(
            messages=chat_messages,
            temperature=0.6,
        )
        return result["choices"][0]["message"]["content"].strip()
