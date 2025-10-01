import dlt
from fantasy_football.defs.dlt.fetch.bootstrap_static import fetch_bootstrap_static
from fantasy_football.defs.dlt.sources.transformations.data_cleaning import (
    clean_empty_arrays
)

@dlt.source(
    name="bootstrap_static",
    max_table_nesting=0,
    schema_contract={
        "tables": "evolve",
        "columns": "evolve",
        "data_type": "evolve"
    }
)
def bootstrap_static_source(force_refresh: bool = False):
    """An source for pulling data from the bootstrap static fantasy football endpoint"""

    @dlt.resource(
        selected=False
    )
    def chips():
        """
        (grain: 1 row per chip) all chips available in the current season
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["chips"]

    @dlt.resource(
        primary_key="id",
        write_disposition="replace"
        # columns=Events. # schema must be complete
    )
    def events():
        """
        (grain: 1 row per event) all events in the current season
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["events"]

    @dlt.resource(
        selected=False
    )
    def game_settings():
        """
        (grain: 1 row per game setting) all game settings in the current season
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["game_settings"]

    @dlt.resource(
        selected=False
    )
    def game_config():
        """
        (grain: 1 row per game config) all game configs in the current season
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["game_configs"]

    @dlt.resource(
        selected=False
    )
    def phases():
        """
        (grain: 1 row per month + overall, current season only) start, stop and
        highest score events
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["phases"]

    @dlt.resource(
        primary_key="id",
        write_disposition="replace"
        # columns=Teams
    )
    def teams():
        """
        (grain: 1 row per team, current season only) basic information of
        current Premier League clubs.
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["teams"]

    @dlt.resource(
        selected=False
    )
    def total_players():
        """
        (grain: 1 row, current season only) total FPL players
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["total_players"]

    @dlt.resource(
        selected=False
    )
    def element_stats():
        """
        (grain: 1 row per player, current season only) player stats for the
        current season, including points, status, value, match stats
        (goals, assists, etc.), ICT index, etc.
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["element_stats"]

    @dlt.resource(
        primary_key="id",
        write_disposition="replace"
        # columns=ElementTypes
    )
    def element_types():
        """
        (grain: 1 row per player type, current season only) player types
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["element_types"]

    @dlt.resource(
        primary_key="id",
        write_disposition="replace"
        # columns=Elements
    )
    def elements():
        """
        (grain: 1 row per player, current season only) current information of
        all Premier League players including points, status, value, match stats
        (goals, assists, etc.),
        ICT index, etc
        """
        data = fetch_bootstrap_static(force_refresh)
        yield from data["elements"]

    events.add_map(clean_empty_arrays)

    return [chips, events, game_settings, game_config, phases, teams,
            total_players, elements, element_types, element_stats]
