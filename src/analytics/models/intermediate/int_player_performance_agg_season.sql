select

    season,
    element_code,
    player_name,
    player_position,
    min_by(team_name, kickoff_time) as team_start,
    max_by(team_name, kickoff_time) as team_end

from {{ ref('int_player_performance_enriched') }}
group by 1, 2, 3, 4
