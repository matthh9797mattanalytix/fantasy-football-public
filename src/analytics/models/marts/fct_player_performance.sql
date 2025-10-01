{{
    config(
        partition_by={
            "field": "season_year_start_date",
            "data_type": "date",
            "granularity": "year"
        },
        cluster_by=["season_year_start_date", "element", "team_fixture_number"]
) }}
select

    * except (season_start_year),
    cast(concat(left(season, 4), '-01-01') as date) as season_year_start_date,
    case
        when starts_season / team_fixture_number > 0.9 then 'Stick-On'
        when starts_season / team_fixture_number > 0.7 then 'Core XI'
        when starts_last_4 = 4 then 'Breakthrough'
        when
            starts_season / team_fixture_number between 0.2 and 0.6
            then 'Rotator'
        when avg_minutes_season > 5 then 'Benchwarmer'
        else 'Reserve'
    end as squad_role

from {{ ref('int_player_performance_windows_added') }}
