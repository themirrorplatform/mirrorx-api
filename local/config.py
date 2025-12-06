"""
MirrorX Local Models Configuration Loader

Loads local_models.yaml configuration and instantiates the LocalModelRouter.
"""

import os
import logging
from typing import Optional, Dict, Any

logger = logging.getLogger(__name__)


def load_config(config_path: Optional[str] = None) -> Dict[str, Any]:
    """
    Load local models configuration from YAML file.

    Args:
        config_path: Path to local_models.yaml. If None, searches in:
                    1. MIRRORX_LOCAL_CONFIG env var
                    2. ./config/local_models.yaml (from current dir)
                    3. ./config/local_models.yaml (from project root)

    Returns:
        Configuration dict

    Raises:
        FileNotFoundError: If config file not found
        ImportError: If pyyaml not installed
    """
    try:
        import yaml
    except ImportError:
        raise ImportError("pyyaml not installed. Install with: pip install pyyaml")

    # Determine config path
    if config_path is None:
        # Try env var
        config_path = os.getenv("MIRRORX_LOCAL_CONFIG")

        # Try relative paths
        if not config_path or not os.path.exists(config_path):
            candidates = [
                "./config/local_models.yaml",
                "config/local_models.yaml",
                "../config/local_models.yaml",
            ]
            for candidate in candidates:
                if os.path.exists(candidate):
                    config_path = candidate
                    break

    if not config_path or not os.path.exists(config_path):
        raise FileNotFoundError(
            f"local_models.yaml not found. Set MIRRORX_LOCAL_CONFIG env var or place file at config/local_models.yaml"
        )

    logger.info(f"Loading local models config from: {config_path}")

    with open(config_path, "r") as f:
        config = yaml.safe_load(f)

    if not config:
        raise ValueError("Configuration file is empty")

    logger.info(f"Config loaded. Default provider: {config.get('default_provider', 'cloud')}")
    return config


def create_router(config_path: Optional[str] = None):
    """
    Load config and create a MirrorxLocalRouter instance.

    Args:
        config_path: Path to local_models.yaml (optional)

    Returns:
        MirrorxLocalRouter instance

    Raises:
        FileNotFoundError: If config not found
        ImportError: If required dependencies not installed
    """
    from .router import MirrorxLocalRouter

    config = load_config(config_path)
    router = MirrorxLocalRouter(config)

    # Log initialized providers
    info = router.model_info()
    logger.info(f"Initialized {len(info)} providers: {list(info.keys())}")

    return router


# Singleton router instance (lazy-loaded)
_router_instance: Optional[Any] = None


def get_router(config_path: Optional[str] = None):
    """
    Get or create the singleton MirrorxLocalRouter instance.

    Args:
        config_path: Path to local_models.yaml (only used on first call)

    Returns:
        MirrorxLocalRouter instance
    """
    global _router_instance

    if _router_instance is None:
        _router_instance = create_router(config_path)

    return _router_instance


async def check_provider_health(config_path: Optional[str] = None) -> Dict[str, bool]:
    """
    Check health of all configured providers.

    Args:
        config_path: Path to local_models.yaml (optional)

    Returns:
        Dict with provider -> health status
    """
    router = get_router(config_path)
    return await router.health_check()


def get_provider_stats(config_path: Optional[str] = None) -> Dict[str, Any]:
    """
    Get usage statistics for all providers.

    Args:
        config_path: Path to local_models.yaml (optional)

    Returns:
        Dict with provider stats (call counts, error counts)
    """
    router = get_router(config_path)
    return router.get_stats()
