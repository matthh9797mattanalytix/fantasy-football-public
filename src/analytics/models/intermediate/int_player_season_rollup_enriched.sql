select

    element_summary_history_past.id,
    element_summary_history_past.element_code,
    element_summary_history_past.season_name,
    player_season_stat.player_name as player_name_in_season,
    element_summary_history_past.start_cost,
    element_summary_history_past.end_cost,
    element_summary_history_past.cost_change,
    element_summary_history_past.start_percentage,
    element_summary_history_past.total_points,
    element_summary_history_past.points_per_million,
    element_summary_history_past.points_per_minute,
    element_summary_history_past.total_goals,
    element_summary_history_past.minutes_per_goal,
    element_summary_history_past.total_assists,
    element_summary_history_past.minutes_per_assist,
    element_summary_history_past.creativity,
    element_summary_history_past.influence,
    element_summary_history_past.bps,
    element_summary_history_past.bonus,
    element_summary_history_past.saves,
    element_summary_history_past.yellow_cards,
    element_summary_history_past.penalties_saved,
    element_summary_history_past.own_goals,
    element_summary_history_past.red_cards,
    element_summary_history_past.goals_conceded,
    element_summary_history_past.minutes,
    element_summary_history_past.penalties_missed,
    element_summary_history_past.clean_sheets,
    element_summary_history_past.threat,
    coalesce(player_season_stat.player_position, 'Insufficient Data')
        as player_position,
    coalesce(player_season_stat.team_start, 'Insufficient Data') as team_start,
    coalesce(player_season_stat.team_end, 'Insufficient Data') as team_end

from
    {{ ref('stg_fantasy_football__element_summary_history_past') }}
        as element_summary_history_past
{# left join {{ ref('dim_players') }} as player
    on element_summary_history_past.element_code = player.element_code
    and element_summary_history_past.season_name = player.season #}
left join
    {{ ref('int_player_performance_agg_season') }} as player_season_stat
    on
        element_summary_history_past.element_code
        = player_season_stat.element_code
        and element_summary_history_past.season_name
        = player_season_stat.season
