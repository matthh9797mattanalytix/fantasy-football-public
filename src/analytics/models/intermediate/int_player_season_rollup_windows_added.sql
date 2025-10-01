select

    * except (player_name_in_season),
    last_value(player_name_in_season) over (
        partition by element_code
        order by cast(left(season_name, 4) as integer)
        rows between unbounded preceding and unbounded following
    ) as player_name,
    sum(total_points) over (
        partition by element_code
        rows between unbounded preceding and current row
    ) as total_points_ever,
    round(avg(total_points) over (
        partition by element_code
        rows between unbounded preceding and current row
    ), 2) as total_points_avg,
    sum(total_goals) over (
        partition by element_code
        rows between unbounded preceding and current row
    ) as goals_scored_ever,
    round(avg(total_goals) over (
        partition by element_code
        rows between unbounded preceding and current row
    ), 2) as goals_scored_avg,
    sum(total_assists) over (
        partition by element_code
        rows between unbounded preceding and current row
    ) as assists_ever,
    count(*) over (
        partition by element_code
        rows between unbounded preceding and current row
    ) as total_seasons

from {{ ref('int_player_season_rollup_enriched') }}
