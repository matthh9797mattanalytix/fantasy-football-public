{{
    config(
        partition_by={
            "field": "season_year_start_date",
            "data_type": "date",
            "granularity": "year"
        },
        cluster_by=["season_year_start_date", "team", "fixture_number"]
) }}
select

    *,
    cast(concat(left(season, 4), '-01-01') as date) as season_year_start_date

from {{ ref('int_team_performance_windows_added') }}
