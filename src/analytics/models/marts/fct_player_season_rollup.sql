{{
    config(
        cluster_by=["element_code", "season_year_start_date"]
) }}
select

    *,
    cast(concat(left(season_name, 4), '-01-01') as date)
        as season_year_start_date,
    case
        when start_percentage > 0.9 then 'Stick-On'
        when start_percentage > 0.7 then 'Core XI'
        when start_percentage between 0.2 and 0.6 then 'Rotator'
        when (minutes / 38) > 5 then 'Benchwarmer'
        else 'Reserve'
    end as squad_role

from {{ ref('int_player_season_rollup_windows_added') }}
