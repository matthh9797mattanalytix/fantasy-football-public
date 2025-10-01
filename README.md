# Fantasy Football Connector

The fantasy football connector is an ETL application for ingesting data into GCP from the fantasy.premierleague api. 

## Local Development

Create your local development environment. Check the [uv docs](https://docs.astral.sh/uv/getting-started/features/) for more information.

```cmd
uv sync
```

Before running functions make sure you are logged in and setup to GCP.

```cmd
gcloud auth application-default login
gcloud config set project YOUR_PROJECT
```

Add variables to a file named `.env`

```.env
LOCAL_ENV=true
PROJECT_ID=YOUR_PROJECT
DATASET_ID=YOUR_DATASET
BUCKET_NAME=YOUR_BUCKET
SLACK_ERRORS_CHANNEL=""
SLACK_NOTIFICATIONS_CHANNEL=""
```

## Running dlt

To run the dlt docs server run the following command:

```cmd
dlt pipeline fantasy_football show
```

## Running Dagster Pipeline Locally

To run the Dagster orchestration pipeline locally:

```cmd
# First, ensure dbt manifest is up to date
export DBT_PROJECT_DIR="analytics"
uv run dbt parse

# Start the Dagster development server
uv run dagster dev -m orchestration.definitions
```

This will start the Dagster web UI at `http://localhost:3000` where you can:
- View the asset lineage and dependencies
- Trigger individual assets or full pipeline runs
- Monitor job execution and logs
- Browse asset metadata and data quality metrics

The pipeline includes raw data ingestion (dlt), transformation (dbt), and custom assets for data processing.

## Running DLT Locally

dlt can have some strange behaviour when running locally as the packages can get stuck in a queue, this means even if you change your code you can get stuck in a single error forever. If this happens drop the pending packages using the following command:

```cmd
dlt pipeline element_summary_pipeline drop-pending-packages
```

## Productionise Dagster

Add the secrets as env vars for google application credentials you must base 64 encode them using:

```cmd
cat {{ YOUR KEY }}.json | base64
```