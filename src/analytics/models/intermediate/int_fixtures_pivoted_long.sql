with home as (

    select

        season,
        event,
        kickoff_time,
        team_h_name as team,
        team_a_name as opponent,
        true as was_home,
        team_h_score as goals,
        team_a_score as opponent_goals,
        team_h_points as team_points,
        team_h_strength_defence_home_api as strength_defence_api,
        team_h_strength_attack_home_api as strength_attack_api,
        team_a_strength_defence_away_api as opponent_strength_defence_api,
        team_a_strength_attack_away_api as opponent_strength_attack_api,
        id as fixture_id,
        event_id

    from {{ ref('dim_fixtures') }}

),

away as (

    select

        season,
        event,
        kickoff_time,
        team_a_name as team,
        team_h_name as opponent,
        false as was_home,
        team_a_score as goals,
        team_h_score as opponent_goals,
        team_a_points as team_points,
        team_a_strength_defence_away_api as strength_defence_api,
        team_a_strength_attack_away_api as strength_attack_api,
        team_h_strength_defence_home_api as opponent_strength_defence_api,
        team_h_strength_attack_home_api as opponent_strength_attack_api,
        id as fixture_id,
        event_id

    from {{ ref('dim_fixtures') }}
),

unioned as (

    select *
    from home
    union all
    select *
    from away

)

select

    {{ dbt_utils.generate_surrogate_key(['fixture_id', 'was_home']) }}
        as id,
    *

from unioned
