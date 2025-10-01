select

    player_performance.*,
    current_season_player_summary.id as current_player_season_rollup_id,
    previous_season_player_summary.id as previous_player_season_rollup_id

from
    {{ ref('int_player_performance_enriched') }}
        as player_performance

left join
    {{ ref('stg_fantasy_football__element_summary_history_past') }}
        as current_season_player_summary
    on
        player_performance.element_code
        = current_season_player_summary.element_code
        and player_performance.season_start_year
        = current_season_player_summary.season_start_year
left join
    {{ ref('stg_fantasy_football__element_summary_history_past') }}
        as previous_season_player_summary
    on
        player_performance.element_code
        = previous_season_player_summary.element_code
        and player_performance.season_start_year
        = previous_season_player_summary.season_start_year
