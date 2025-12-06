"""
Configuration module for MirrorX backend.

Settings are loaded from environment variables via Pydantic, with defaults.
"""

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings."""

    # Environment
    env: str = "local"
    port: int = 8000

    # CORS / frontend
    frontend_origin: str | None = None

    # API keys
    openai_api_key: str | None = None

    # Which provider should be default: "openai" or "local_llama"
    default_provider: str = "openai"

    # Local llama model path (for your machine / special environment)
    local_llama_model_path: str | None = None

    # Rate limit / caching defaults
    default_rate_limit_per_minute: int = 60
    cache_ttl_seconds: int = 300

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")


settings = Settings()
