from dlt import pipeline
from dlt.destinations import filesystem
import dagster as dg
from dagster_gcp import BigQueryResource
import pandas as pd

from fantasy_football.defs.dlt.sources import (
    bootstrap_static_source,
    element_summary_source,
    fixtures_source
)
from fantasy_football.config import config


class DltConfig(dg.ConfigurableResource):
    teams_to_run: list[int]


@dg.multi_asset(
    specs=[
        dg.AssetSpec(
            "dlt_bootstrap_static_events",
            kinds={"dlt", "bigquery"},
        ),
        dg.AssetSpec(
            "dlt_bootstrap_static_teams",
            kinds={"dlt", "bigquery"},
        ),
        dg.AssetSpec(
            "dlt_bootstrap_static_element_types",
            kinds={"dlt", "bigquery"},
        ),
        dg.AssetSpec(
            "dlt_bootstrap_static_elements",
            kinds={"dlt", "bigquery"},
        ),
    ],
    group_name="ingestion"
)
def load_bootstrap_static(
        context: dg.AssetExecutionContext
    ):
    env_str = 'local' if config.local_env else 'remote'
    context.log.info("Running in {} environment"
                     .format(env_str))

    dlt_source=bootstrap_static_source()
    dlt_pipeline=pipeline(
        pipeline_name=f"bootstrap_static_{env_str}",
        dataset_name=config.dataset_id,
        destination="bigquery",
        staging=filesystem(
            bucket_url=f"gs://{config.bucket_name}"
        ),
        progress="log",
    )
    load_info = dlt_pipeline.run(dlt_source)
    context.log.debug(load_info)


@dg.asset(
    deps=["dlt_bootstrap_static_elements"],
    compute_kind="pandas",
    description="Maps players to their respective teams based on yesterday's fixtures.",
    group_name="ingestion"
)
def player_team_map(
        context: dg.AssetExecutionContext,
        bigquery: BigQueryResource,
        dlt_config: DltConfig
    ) -> dg.Output[pd.DataFrame]:
    """
    Maps players to their respective teams based on yesterday's fixtures.
    """
    team_ids = dlt_config.teams_to_run
    context.log.info(f"Fetching player-team mapping for teams: {team_ids}")
    with bigquery.get_client() as client:
        query = f"""
        SELECT id as element, team
        FROM {config.dataset_id}.elements
        WHERE team IN ({','.join(map(str, team_ids))})
        """
        player_team_df = client.query(query).to_dataframe()
        return dg.Output(value=player_team_df)


@dg.multi_asset(
    specs=[
        dg.AssetSpec(
            "dlt_element_summary_history",
            kinds={"dlt", "bigquery"},
            deps=["player_team_map"]
        )
    ],
    group_name="ingestion"
)
def element_summary_assets(
        context: dg.AssetExecutionContext,
        player_team_map: pd.DataFrame
    ):
    """
    Fetch element summary history for a specific team defined by a dagster partition
    key.
    """
    env_str = 'local' if config.local_env else 'remote'
    context.log.info("Running in {} environment"
                     .format(env_str))
    pipeline_name = f"element_summary_pipeline_{env_str}"

    player_ids = player_team_map['element'].to_list()
    context.log.debug(f"Fetching data for players: {player_ids}")

    dlt_pipeline=pipeline(
        pipeline_name=pipeline_name,
        dataset_name=config.dataset_id,
        destination="bigquery",
        progress="log",
    )

    dlt_source = element_summary_source(player_ids=player_ids)

    load_info = dlt_pipeline.run(
        dlt_source,
        write_disposition="merge"
    )

    context.log.debug(load_info)


@dg.multi_asset(
    specs=[
        dg.AssetSpec(
            "dlt_fixtures",
            kinds={"dlt", "bigquery"},
        )
    ],
    group_name="ingestion"
)
def load_fixtures(
        context: dg.AssetExecutionContext
    ):
    env_str = 'local' if config.local_env else 'remote'
    context.log.info("Running in {} environment"
                     .format(env_str))
    dlt_source=fixtures_source()
    dlt_pipeline=pipeline(
        pipeline_name=f"fixture_{env_str}",
        dataset_name=config.dataset_id,
        destination="bigquery",
        staging=filesystem(
            bucket_url=f"gs://{config.bucket_name}"
        ),
        progress="log",
    )
    load_info = dlt_pipeline.run(dlt_source)
    context.log.debug(load_info)
