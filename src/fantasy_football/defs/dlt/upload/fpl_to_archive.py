import logging
from google.cloud import bigquery
from google.cloud.exceptions import NotFound, BadRequest

from fantasy_football.defs.dlt.fetch.bootstrap_static import BootstrapStaticFetcher
from fantasy_football.defs.dlt.upload.storage import upload_json_to_gcs
from fantasy_football.defs.dlt.upload.bigquery import assert_dataset_exists


# Constants
ETL_ARCHIVE_BUCKET = "etl-archive-2048"


def upload_bootstrap_static_to_archive(
        season:str
    ) -> None:
    """
    Uploads the bootstrap static data to the ETL archive bucket.

    Args:
        season (str): The season for which the bootstrap static data is being uploaded.
    Returns:
        None
    """
    bootstrap_static_fetcher = BootstrapStaticFetcher()
    data = bootstrap_static_fetcher.fetch()
    blob_name = f"fantasy_football/{season}/raw/bootstrap_static.json"
    logging.info(f"Uploading bootstrap static data to {ETL_ARCHIVE_BUCKET}/{blob_name}")
    upload_json_to_gcs(
        bucket_name=ETL_ARCHIVE_BUCKET,
        blob_name=blob_name,
        data=data
    )

def upload_fantasy_football_table_to_archive(
        table:str,
        season:str,
        project:str | None = None
    ) -> bool:
    """
    Uploads a specified table from the Fantasy Premier League dataset to the ETL archive
    bucket.
    Args:
        table (str): The name of the table to upload (e.g., 'teams').
        season (str): The season for which the data is being uploaded.
        project (str): The GCP project ID. If not provided, uses the default project
    Returns:
        None
    """
    client = bigquery.Client(
        project=project
    )
    dataset_id = "fantasy_premier_league"

    destination_uri = f"gs://{ETL_ARCHIVE_BUCKET}/fantasy_football/{season}/processed/{table}.json.gz"
    dataset_ref = bigquery.DatasetReference(client.project, dataset_id)
    table_ref = dataset_ref.table(table)

    job_config = bigquery.job.ExtractJobConfig()
    job_config.compression = bigquery.Compression.GZIP
    job_config.destination_format = bigquery.DestinationFormat.NEWLINE_DELIMITED_JSON

    logging.info(f"Source set to table: {table_ref}")
    logging.info(f"Destination set to gcs location: {destination_uri}")
    try:
        extract_job = client.extract_table(
            table_ref,
            destination_uri,
            # Location must match that of the source table.
            location="EU",
            job_config=job_config,
        )  # API request
        extract_job.result()  # Waits for job to complete.
        logging.info(
            "Exported {}:{}.{} to {}".format(
                client.project,
                dataset_id,
                table,
                destination_uri
            )
        )
        return True
    except NotFound as e:
        logging.error(f"Table {table_ref.table_id} does not exist in dataset "
                      f"{dataset_id}.")
        logging.error(e)
        return False
    except BadRequest as e:
        logging.error(f"Bad request while exporting table {table_ref.table_id}: {e}")
        return False


def upload_fantasy_football_dataset_to_archive(
        season:str,
        project:str | None = None
    ):
    """
    Uploads all tables from the Fantasy Premier League dataset to the ETL archive
    bucket.
    Args:
        season (str): The season for which the Fantasy Premier League data is being
        uploaded.
        project (str): The GCP project ID. If not provided, uses the default project
    Returns:
        None
    """
    client = bigquery.Client(
        project=project
    )
    dataset_id = "fantasy_premier_league"

    assert_dataset_exists(client, dataset_id)

    table_refs = client.list_tables(dataset_id)

    success_list = []
    fail_list = []
    for table in table_refs:
        if not table.table_id.startswith("_"):
            logging.info(
                f"Attempting to upload table '{table.table_id}' to the archive bucket."
            )
            is_success = upload_fantasy_football_table_to_archive(
                table=table.table_id,
                season=season
            )
            if is_success:
                success_list.append(table.table_id)
            else:
                fail_list.append(table.table_id)
        else:
            logging.info(f"Skipping metadata table '{table.table_id}'.")

    logging.info(
        f"Successfully uploaded {len(success_list)} tables: {success_list}"
    )
    if fail_list:
        logging.error(
            f"Failed to upload {len(fail_list)} tables: {fail_list}"
        )

    return success_list, fail_list


if __name__ == "__main__":
    import argparse
    from src.fantasy_football.bootstrap import initialize

    config = initialize()

    parser = argparse.ArgumentParser(
        description="Upload data to BigQuery table.")
    parser.add_argument(
        "--season",
        type=str,
        required=True,
        help="The season for which the data is being uploaded."
    )
    args = parser.parse_args()

    upload_bootstrap_static_to_archive(season=args.season)
    logging.info("Bootstrap static data upload completed.")

    success_list, fail_list = upload_fantasy_football_dataset_to_archive(
        season=args.season)
    logging.info("Fantasy Premier League dataset upload completed.")
