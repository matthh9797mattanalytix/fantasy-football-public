import dagster as dg
from dagster_gcp import BigQueryResource

from fantasy_football.defs.dlt.assets import DltConfig
from fantasy_football.config import config


bigquery_resource = BigQueryResource(
    project=config.project_id,
    location="EU",
    gcp_credentials=dg.EnvVar("ETL_GCP_CREDENTIALS") if not config.local_env else None
)


@dg.definitions
def resources() -> dg.Definitions:
    return dg.Definitions(resources={
        "bigquery": bigquery_resource,
        "dlt_config": DltConfig.configure_at_launch()
    })
