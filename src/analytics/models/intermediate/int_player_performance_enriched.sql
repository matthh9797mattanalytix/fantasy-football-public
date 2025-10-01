{# this is a core intermediate model and therefore it is
materialized for performance #}
{{
  config(
    materialized = 'table',
    )
}}

select

    element_summary_history.id,
    element_summary_history.season,
    player.season_start_year,
    team_performance.event_id as event,
    element_summary_history.element,
    {# context #}
    element_summary_history.kickoff_time,
    player.element_name as player_name,
    player.position as player_position,
    player.element_code,
    {# target #}
    element_summary_history.team_goals,
    element_summary_history.opponent_team_goals,
    element_summary_history.was_home,
    element_summary_history.points,
    element_summary_history.value_in_millions,
    {# target #}
    element_summary_history.goals_scored,
    {# predictors #}
    element_summary_history.assists,
    element_summary_history.expected_goals,
    element_summary_history.expected_assists,
    element_summary_history.bonus,
    element_summary_history.has_started,
    element_summary_history.saves,
    element_summary_history.influence,
    element_summary_history.minutes,
    element_summary_history.clean_sheets,
    element_summary_history.disciplinary_points,
    team_performance.team as team_name,
    team_performance.opponent as opponent_team_name,
    {# context #}
    element_summary_history.fixture_id,
    team_performance.id as team_performance_id

from
    {{ ref('stg_fantasy_football__element_summary_history') }}
        as element_summary_history

left join {{ ref('dim_players') }} as player
    on
        element_summary_history.element = player.element_id
        and element_summary_history.season = player.season

left join {{ ref('int_fixtures_pivoted_long') }} as team_performance
    on
        element_summary_history.fixture_id = team_performance.fixture_id
        and element_summary_history.was_home = team_performance.was_home
