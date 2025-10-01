with current_data as (
    select
        '{{ var("current_season") }}' as season_name,
        cast(_dlt_id as string) as _dlt_id,
        cast(transfers_in as integer) as transfers_in,
        cast(selected as integer) as selected,
        null as mng_underdog_draw,
        null as mng_underdog_win,
        null as mng_loss,
        null as mng_draw,
        null as mng_win,
        cast(expected_assists as float64) as expected_assists,
        cast(expected_goals as float64) as expected_goals,
        cast(starts as integer) as starts,
        cast(ict_index as float64) as ict_index,
        cast(threat as float64) as threat,
        null as mng_goals_scored,
        cast(creativity as float64) as creativity,
        cast(bonus as integer) as bonus,
        cast(transfers_out as integer) as transfers_out,
        cast(value as integer) as value,
        cast(saves as integer) as saves,
        cast(team_h_score as integer) as team_h_score,
        cast(element as integer) as element,
        cast(yellow_cards as integer) as yellow_cards,
        cast(goals_conceded as integer) as goals_conceded,
        cast(red_cards as integer) as red_cards,
        cast(assists as integer) as assists,
        cast(influence as float64) as influence,
        cast(bps as integer) as bps,
        cast(was_home as boolean) as was_home,
        cast(modified as boolean) as modified,
        cast(round as integer) as round,
        cast(minutes as integer) as minutes,
        cast(penalties_saved as integer) as penalties_saved,
        cast(expected_goal_involvements as float64) as expected_goal_involvements,
        cast(team_a_score as integer) as team_a_score,
        null as mng_clean_sheets,
        cast(own_goals as integer) as own_goals,
        cast(total_points as integer) as total_points,
        cast(_dlt_load_id as float64) as _dlt_load_id,
        cast(opponent_team as integer) as opponent_team,
        cast(goals_scored as integer) as goals_scored,
        cast(kickoff_time as timestamp) as kickoff_time,
        cast(transfers_balance as integer) as transfers_balance,
        cast(penalties_missed as integer) as penalties_missed,
        cast(clean_sheets as integer) as clean_sheets,
        cast(expected_goals_conceded as float64) as expected_goals_conceded,
        cast(fixture as integer) as fixture,
        true as is_current_season
    from {{ source('fantasy_football', 'element_summary_history') }}
),

historical_data as (
    select
        cast(season_name as string) as season_name,
        cast(_dlt_id as string) as _dlt_id,
        cast(transfers_in as integer) as transfers_in,
        cast(selected as integer) as selected,
        cast(mng_underdog_draw as integer) as mng_underdog_draw,
        cast(mng_underdog_win as integer) as mng_underdog_win,
        cast(mng_loss as integer) as mng_loss,
        cast(mng_draw as integer) as mng_draw,
        cast(mng_win as integer) as mng_win,
        cast(expected_assists as float64) as expected_assists,
        cast(expected_goals as float64) as expected_goals,
        cast(starts as integer) as starts,
        cast(ict_index as float64) as ict_index,
        cast(threat as float64) as threat,
        cast(mng_goals_scored as integer) as mng_goals_scored,
        cast(creativity as float64) as creativity,
        cast(bonus as integer) as bonus,
        cast(transfers_out as integer) as transfers_out,
        cast(value as integer) as value,
        cast(saves as integer) as saves,
        cast(team_h_score as integer) as team_h_score,
        cast(element as integer) as element,
        cast(yellow_cards as integer) as yellow_cards,
        cast(goals_conceded as integer) as goals_conceded,
        cast(red_cards as integer) as red_cards,
        cast(assists as integer) as assists,
        cast(influence as float64) as influence,
        cast(bps as integer) as bps,
        cast(was_home as boolean) as was_home,
        cast(modified as boolean) as modified,
        cast(round as integer) as round,
        cast(minutes as integer) as minutes,
        cast(penalties_saved as integer) as penalties_saved,
        cast(expected_goal_involvements as float64) as expected_goal_involvements,
        cast(team_a_score as integer) as team_a_score,
        cast(mng_clean_sheets as integer) as mng_clean_sheets,
        cast(own_goals as integer) as own_goals,
        cast(total_points as integer) as total_points,
        cast(_dlt_load_id as float64) as _dlt_load_id,
        cast(opponent_team as integer) as opponent_team,
        cast(goals_scored as integer) as goals_scored,
        cast(kickoff_time as timestamp) as kickoff_time,
        cast(transfers_balance as integer) as transfers_balance,
        cast(penalties_missed as integer) as penalties_missed,
        cast(clean_sheets as integer) as clean_sheets,
        cast(expected_goals_conceded as float64) as expected_goals_conceded,
        cast(fixture as integer) as fixture,
        false as is_current_season
    from {{ source('fantasy_football_history', 'element_summary_history') }}
),

unioned as (
    select * from current_data
    union all
    select * from historical_data
)

select *
from unioned
where
    1 = 1
    {% if target.name == 'sdx' -%}
        and
        element in ({{ var('dev_element_ids') | join(', ') }})
    {%- endif %}