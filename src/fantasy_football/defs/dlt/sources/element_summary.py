import dlt
from dlt.destinations.adapters import bigquery_adapter

from typing import List, Dict, Any, Iterator
from fantasy_football.defs.dlt.fetch.element_summary import ElementSummaryFetcher
from fantasy_football.defs.dlt.process.bootstrap_static import get_player_team_map


@dlt.source(
    name="element_summary"
)
def element_summary_source(player_ids: List[int]):
    """
    A dlt source that fetches player element summary data from the Fantasy
    Premier League API.
    Uses the existing ElementSummaryFetcher to get the data and splits it into
    three resources.

    Args:
        player_ids (List[int]): List of player IDs to fetch data for

    Returns:
        A dlt source containing three resources: fixtures, history, and
        history_past
    """

    # Use the existing fetcher to get all data
    fetcher = ElementSummaryFetcher(player_ids=player_ids)
    raw_data = fetcher.run()

    element_to_team_map = get_player_team_map()

    @dlt.resource(
        name="element_summary_fixtures",
        primary_key=("element", "event"),
        write_disposition="merge",
        max_table_nesting=0,
        selected=False
    )
    def fixtures(raw_data: Dict[str, List[Any]]) -> Iterator[Dict[str, Any]]:
        """Resource that yields fixture data for each player."""
        yield from raw_data.get("fixtures", [])


    @dlt.resource(
        name="element_summary_history_raw",
        primary_key=("element", "fixture"),
        write_disposition="merge",
        max_table_nesting=0,
        schema_contract={
            "tables": "evolve",
            "columns": "evolve",
            "data_type": "evolve"
        }
    )
    def history(raw_data: Dict[str, List[Any]]) -> Iterator[Dict[str, Any]]:
        """Resource that yields history data for each player."""
        yield from raw_data.get("history", [])


    @dlt.transformer(
        name="element_summary_history",
        data_from=history
    )
    def history_with_team_id(record: dict) -> dict:
        record["team_id"] = element_to_team_map.get(record["element"])
        return record


    # @dlt.resource(
    #     name="element_summary_history_past",
    #     primary_key=("element_code", "season_name"),
    #     write_disposition="merge",
    #     max_table_nesting=0,
    #     selected=False
    # )
    # def history_past(raw_data: Dict[str, List[Any]]) -> Iterator[Dict[str, Any]]:
    #     """Resource that yields past history data for each player."""
    #     yield from raw_data.get("history_past", [])

    # Split the data into three separate resources
    return (
        fixtures(raw_data),
        bigquery_adapter(
            history(raw_data) | history_with_team_id,
            table_description='History data for each player',
            partition="team_id",
            cluster=['element', 'fixture'],
        )
        # history(raw_data),
        # history_past(raw_data)
    )
