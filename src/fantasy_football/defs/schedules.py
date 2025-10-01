import requests
from typing import Union
from datetime import timedelta
import dagster as dg
import polars as pl

from fantasy_football.defs.dlt.assets import DltConfig


@dg.schedule(
    cron_schedule="0 2 * 8-12,1-5 *",
    execution_timezone="Europe/London",
    target="*",
    description="Daily full run job of the end-end pipeline. Runs at 2am every day from"
                " August to Map"
)
def fantasy_football_daily_schedule(
        context: dg.ScheduleEvaluationContext
        ) -> Union[dg.RunRequest, dg.SkipReason]:
    yesterday = context.scheduled_execution_time - timedelta(days=1)
    try:
        response = requests.get(
            "https://fantasy.premierleague.com/api/fixtures/"
        )
        response.raise_for_status()
        fixtures = response.json()
        yesterday_df = (
            pl.DataFrame(fixtures)
            .filter(
                pl.col("kickoff_time")
                .str.to_date("%Y-%m-%dT%H:%M:%SZ")
                == yesterday
            )
            .select(
                pl.col("kickoff_time"),
                pl.col("team_h").cast(pl.Int32),
                pl.col("team_a").cast(pl.Int32),
            )
        )
        if yesterday_df.shape[0] == 0:
            return dg.SkipReason("No fixtures found for yesterday.")
        teams_that_played_yesterday = yesterday_df['team_h'].to_list() \
            + yesterday_df['team_a'].to_list()
        context.log.info(f'Found {len(teams_that_played_yesterday)} teams that played',
                         ' yesterday')
        context.log.info("Running pipeline ...")
        context.log.debug(f"Teams that played yesterday: {teams_that_played_yesterday}")
        return dg.RunRequest(
                run_config=dg.RunConfig({
                    "fantasy_football_assets": DltConfig(
                        teams_to_run=teams_that_played_yesterday
                    )
                })
            )
    except requests.RequestException as e:
        context.log.error(f"Error fetching fixtures: {e}")
        return dg.SkipReason("Error fetching fixtures. Try again later.")



@dg.schedule(
    cron_schedule="0 3 1 9-12,1-5 *",
    execution_timezone="Europe/London",
    target=dg.AssetSelection.groups("ingestion"),
    description="Full refresh job for all data ingest jobs"
)
def fantasy_football_full_refresh(
        context: dg.ScheduleEvaluationContext
        ) -> Union[dg.RunRequest, dg.SkipReason]:
    all_teams = range(1,21)
    context.log.info("Running full refresh pipeline ...")
    context.log.debug(f"Teams that played yesterday: {all_teams}")
    return dg.RunRequest(
            run_config=dg.RunConfig({
                "fantasy_football_assets": DltConfig(
                    teams_to_run=all_teams
                )
            })
        )

