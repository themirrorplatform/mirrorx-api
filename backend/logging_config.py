"""
Structured logging configuration.

Outputs to stdout suitable for Cloud Run's log capture.
Cloud Run automatically aggregates all stdout/stderr into Cloud Logging.
"""

import logging
import sys


def setup_logging() -> None:
    """
    Configure basic stdout logging for the application.
    
    Cloud Run captures stdout/stderr and indexes them into Cloud Logging,
    so we don't need any external handlers or third-party integrations.
    """
    root = logging.getLogger()
    if root.handlers:
        # Already configured
        return

    handler = logging.StreamHandler(sys.stdout)
    formatter = logging.Formatter(
        "%(asctime)s %(levelname)s %(name)s %(message)s"
    )
    handler.setFormatter(formatter)

    root.setLevel(logging.INFO)
    root.addHandler(handler)

    # Silence overly noisy loggers
    logging.getLogger("uvicorn.access").setLevel(logging.INFO)
