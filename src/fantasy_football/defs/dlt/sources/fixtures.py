import logging
import requests
import dlt


@dlt.source(
    name="fixtures",
    max_table_nesting=0,
    schema_contract={
        "tables": "evolve",
        "columns": "evolve",
        "data_type": "evolve"
    }
)
def fixtures_source():

    @dlt.resource(
        primary_key=("id"),
        write_disposition="replace"
    )
    def fixtures():
        """
        (grain: 1 row per chip) all chips available in the current season
        """
        URL = "https://fantasy.premierleague.com/api/fixtures/"

        try:
            response = requests.get(URL)
            if response.status_code == 200:
                data = response.json()
            else:
                if response.status_code == 503:
                    logging.error("Service Unavailable (503) - "
                                  "The game may be updating.")
                response.raise_for_status()
        except requests.exceptions.RequestException as e:
            logging.error(f"An error occurred: {e}")
            raise
        yield from data

    return [fixtures]
