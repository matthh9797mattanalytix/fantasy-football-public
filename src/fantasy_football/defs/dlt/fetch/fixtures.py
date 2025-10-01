import logging
import requests


class FixturesFetcher:
    """
    Fetches data from the Fantasy Premier League fixtures endpoint.

    Attributes:
        URL (str): The API endpoint URL for fixtures data
    """

    URL = "https://fantasy.premierleague.com/api/fixtures/"

    def __init__(self) -> None:
        """
        Initialize the FixturesFetcher.
        """
        pass

    def fetch(self):
        """
        Fetches the fixtures data from the API.

        Returns:
            Dict[str, Any]: The JSON response data from the API

        Raises:
            requests.exceptions.RequestException: If there's an error making
            the request
        """
        try:
            response = requests.get(self.URL)
            if response.status_code == 200:
                return response.json()
            else:
                if response.status_code == 503:
                    logging.error("Service Unavailable (503) - "
                                  "The game may be updating.")
                response.raise_for_status()
        except requests.exceptions.RequestException as e:
            logging.error(f"An error occurred: {e}")
            raise
