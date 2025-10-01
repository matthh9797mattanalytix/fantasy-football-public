## Local Development

If running dbt from the top-level directory, set the `DBT_PROJECT_DIR` environment variable to the `dbt` directory:

```cmd
export DBT_PROJECT_DIR="analytics"
```

or power shell:

```powershell
$env:DBT_PROJECT_DIR="analytics"
```

Add this to your dbt profiles:

```
fantasy_football:
  outputs:
    sdx:
      dataset: dbt_username
      job_execution_timeout_seconds: 300
      job_retries: 1
      location: EU
      method: oauth
      priority: interactive
      project: football-analytics-dev-001
      threads: 4
      type: bigquery
  target: sdx
```

Then run dbt commands as usual, e.g.:

```cmd
dbt debug
```

## Setting up your dbt profile

To set up your dbt profile, create a `profiles.yml` file in the `~/.dbt/` directory. The content of the file should look like this:

```yaml
fantasy_football:
  outputs:
    sdx:
      dataset: {{ NAME OF DEV DATASET }}. # e.g. dbt_mhenderson - this should have been created beforehand
      job_execution_timeout_seconds: 300
      job_retries: 1
      location: EU
      method: oauth
      priority: interactive
      project: football-analytics-dev-001
      threads: 4
      type: bigquery
  target: sdx
```
