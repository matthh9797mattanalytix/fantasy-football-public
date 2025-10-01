{% docs __overview__ %}

#### Welcome! 

Welcome to the Fantasy Premier League DBT Docs! This project is designed to create robust data models for analyzing Fantasy Premier League (FPL) data. The models are built using dbt (data build tool), which allows for modular SQL development, testing, and documentation.

#### Key Contacts

- Matthew Henderson ([matthewh@mattanalytix.com](mailto:matthewh@mattanalytix.com))

#### Project Structure

The project is organized using a medallion architecture, which includes the following layers:

- **Bronze Layer (sources)**: Raw data ingestion from sources (i.e. FPL API). These models are created in dbt using just yaml configuration which defines where the data is located in BigQuery.
- **Silver Layer (staging)**: Cleaned raw data read for transformation. These models stage the raw data and can be made available to analysts to allow them to suggest ideas for transformations.
- **Gold Layer (marts)**: Aggregated and enriched data, ready for analysis and reporting, including player performance metrics and team rankings.

{% enddocs %}