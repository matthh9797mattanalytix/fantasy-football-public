import logging
from typing import List, Optional, Dict, Any
from tenacity import (
    Retrying,
    retry_if_exception,
    stop_after_attempt,
    wait_exponential,
)
import dlt
from dlt.destinations import filesystem
from dlt.pipeline.helpers import retry_load
from dlt.common.runtime.slack import send_slack_message

from fantasy_football.defs.dlt.fetch.bootstrap_static import fetch_bootstrap_static
from fantasy_football.defs.dlt.sources import (
    fixtures_source,
    bootstrap_static_source,
    element_summary_source
)
from fantasy_football.config import config


def load_data_with_retry(
        pipeline: Any,
        data: Any,
        retries:int=3,
        refresh:str | None="drop_sources",
        write_disposition:str ="replace",
        loader_file_format:str="jsonl"
        ):
    try:
        for attempt in Retrying(
            stop=stop_after_attempt(retries),
            wait=wait_exponential(multiplier=1.5, min=4, max=10),
            retry=retry_if_exception(retry_load(())),
            reraise=True
        ):
            with attempt:
                logging.info(f"Running the pipeline, "
                             f"attempt={attempt.retry_state.attempt_number}")
                load_info = pipeline.run(data,
                                         refresh=refresh,
                                         write_disposition=write_disposition,
                                         loader_file_format=loader_file_format)
                logging.info(str(load_info))

                # send notification
                send_slack_message(
                    config.slack_notifications_channel.get_secret_value(),
                    "Data was successfully loaded!"
                )

    except Exception as e:
        logging.error(f"Pipeline failed after {retries} retries: {e}")
        send_slack_message(
            config.slack_errors_channel.get_secret_value(),
            f"Pipeline failed after {retries} retries: {e}"
        )
        raise e

    # we get here after a successful attempt
    # see when load was started
    logging.info(f"Pipeline was started: {load_info.started_at}")
    # print the information on the first load package and all jobs inside
    logging.info(f"First load package info: {load_info.load_packages[0]}")
    # print the information on the first completed job in first load package
    logging.info(f"First completed job info: "
                 f"{load_info.load_packages[0].jobs['completed_jobs'][0]}")

    # check for schema updates:
    schema_updates = [p.schema_update for p in load_info.load_packages]
    # send notifications if there are schema updates
    if schema_updates:
        # send notification
        send_slack_message(
            config.slack_notifications_channel.get_secret_value(),
            "Schema was updated!"
        )


def load_bootstrap_data():
    """
    Load bootstrap data into the pipeline.
    """
    gcs_filesystem = filesystem(
        bucket_url=f"gs://{config.bucket_name}"
    )

    pipeline = dlt.pipeline(
        pipeline_name="bootstrap_static_to_bigquery",
        destination='bigquery',
        dataset_name=config.dataset_id,
        staging=gcs_filesystem,
        progress="log"
    )

    data = bootstrap_static_source()

    load_data_with_retry(pipeline, data, retries=1)


def load_fixture_data():
    """
    Load fixture data into the pipeline.
    """
    gcs_filesystem = filesystem(
        bucket_url=f"gs://{config.bucket_name}"
    )

    pipeline = dlt.pipeline(
        pipeline_name="fixtures_to_bigquery",
        destination='bigquery',
        dataset_name=config.dataset_id,
        staging=gcs_filesystem,
        progress="log"
    )

    data = fixtures_source()

    load_data_with_retry(pipeline, data, retries=1)


def load_element_summary_data(
        team_ids: Optional[List[int]] = None,
        element_ids: Optional[List[int]] = None
        ) -> None:
    """
    Load element summary data into the pipeline.
    """
    if element_ids:
        assert team_ids is not None, (
            "If element_ids are provided, team_ids must also be specified."
        )

    gcs_filesystem = filesystem(
        bucket_url=f"gs://{config.bucket_name}"
    )

    from datetime import datetime
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    pipeline = dlt.pipeline(
        pipeline_name=f"element_summary_to_bigquery_{timestamp}",
        destination='bigquery',
        dataset_name=config.dataset_id,
        staging=gcs_filesystem,
        progress="log"
    )

    # Step 1: Fetch the latest bootstrap-static data
    bootstrap_static_data: Dict[str, Any] = fetch_bootstrap_static()

    # Step 2: Extract elements data
    elements: List[Dict[str, Any]] = bootstrap_static_data.get("elements", [])

    # Step 3: Create a mapping of player IDs to their team IDs
    player_team_map = {element["id"]: element["team"] for element in elements}

    refresh = None
    write_disposition = "merge"
    if element_ids:
        # This functionally is generally for local development and testing.
        # In production, we would not filter by element_ids.
        logging.info(
            f"Filtering players by element_ids: {element_ids}"
        )
        filtered_player_ids = [
            player_id for player_id in element_ids
            if player_id in player_team_map
            and player_team_map[player_id] in team_ids
        ]

        invalid_element_ids = [
            player_id for player_id in element_ids
            if player_id not in player_team_map
            or player_team_map[player_id] not in team_ids
        ]

        if invalid_element_ids:
            logging.warning(
                "The following provided elements are not in the specified"
                " teams: %s",
                invalid_element_ids
            )

    elif team_ids is None:
        refresh = "drop_sources"
        write_disposition = "replace"
        logging.info(
            "No team_ids or element_ids provided. "
            "Fetching summaries for all players "
            "and dropping existing sources."
        )
        filtered_player_ids = list(player_team_map.keys())

    else:
        logging.info(
            f"Filtering players by team_ids: {team_ids}"
        )
        filtered_player_ids = [
            player_id for player_id, team_id in player_team_map.items()
            if team_id in team_ids
        ]

    # Step 4: Fetch element summaries for the selected player IDs
    logging.info(
        f"Fetching element summaries for {len(filtered_player_ids)}"
        " players...")
    data = element_summary_source(
        player_ids=filtered_player_ids
    )

    load_data_with_retry(
        pipeline,
        data,
        refresh=refresh,
        write_disposition=write_disposition,
        retries=1
    )


if __name__ == "__main__":
    from src.fantasy_football.bootstrap import initialize

    _ = initialize()

    gcs_filesystem = fs = filesystem(
        bucket_url=f"gs://{config.bucket_name}"
    )

    pipeline = dlt.pipeline(
        pipeline_name="bootstrap_static_to_bigquery",
        destination='bigquery',
        dataset_name=config.dataset_id,
        staging=gcs_filesystem,
        progress="log"
        # dev_mode=True
    )

    data = bootstrap_static_source()

    load_data_with_retry(pipeline, data)
