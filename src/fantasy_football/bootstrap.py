import logging
from fantasy_football.config import config
from log.logger import setup_logging


def initialize():
    """
    Initialize the application.
    """
    # Initialize logging
    setup_logging()

    # Load and validate configuration early
    try:
        return config
    except ValueError as e:
        logging.error(f"Failed to load configuration: {e}")
        raise
    finally:
        logging.info("Application initialized.")
