with source as (

    select * from {{ ref('base_fantasy_football__element_summary_history') }}

),

renamed as (

    select

        {{ dbt_utils.generate_surrogate_key(
        [
            'fixture',
            'element',
            'season_name',
        ]
        ) }} as id,
        {{ adapter.quote("season_name") }} as season,
        cast(left(season_name, 4) as integer) as season_start_year,
        {{ adapter.quote("fixture") }} as match_number,
        {{ adapter.quote("element") }},
        {{ adapter.quote("kickoff_time") }},
        {{ adapter.quote("transfers_in") }},
        {{ adapter.quote("transfers_out") }},
        {{ adapter.quote("selected") }},
        {{ adapter.quote("mng_underdog_draw") }},
        {{ adapter.quote("mng_underdog_win") }},
        {{ adapter.quote("mng_loss") }},
        {{ adapter.quote("mng_draw") }},
        {{ adapter.quote("mng_win") }},
        {{ adapter.quote("expected_assists") }},
        {{ adapter.quote("expected_goals") }},
        {{ adapter.quote("starts") }} > 0 as has_started,
        {{ adapter.quote("ict_index") }},
        {{ adapter.quote("threat") }},
        {{ adapter.quote("mng_goals_scored") }},
        {{ adapter.quote("creativity") }},
        {{ adapter.quote("bonus") }},
        round({{ adapter.quote("value") }} / 10, 1) as value_in_millions,
        {{ adapter.quote("saves") }},
        if(
            was_home,
            team_h_score,
            team_a_score
        ) as team_goals,
        if(
            not was_home,
            team_h_score,
            team_a_score
        ) as opponent_team_goals,
        {{ adapter.quote("was_home") }},
        {{ adapter.quote("yellow_cards") }},
        {{ adapter.quote("red_cards") }},
        case
            when red_cards > 0 then -3
            when yellow_cards > 0 then -1
            else 0
        end as disciplinary_points,
        {{ adapter.quote("goals_conceded") }},
        {{ adapter.quote("assists") }},
        {{ adapter.quote("influence") }},
        {{ adapter.quote("bps") }},
        {{ adapter.quote("modified") }},
        {{ adapter.quote("round") }},
        {{ adapter.quote("minutes") }},
        {{ adapter.quote("penalties_saved") }},
        {{ adapter.quote("expected_goal_involvements") }},
        {{ adapter.quote("mng_clean_sheets") }},
        {{ adapter.quote("own_goals") }},
        {{ adapter.quote("total_points") }} as points,
        {{ adapter.quote("opponent_team") }},
        {{ adapter.quote("goals_scored") }},
        {{ adapter.quote("transfers_balance") }},
        {{ adapter.quote("penalties_missed") }},
        {{ adapter.quote("clean_sheets") }},
        {{ adapter.quote("expected_goals_conceded") }},
        {{ adapter.quote("is_current_season") }},
        {{ dbt_utils.generate_surrogate_key(
          [
            'fixture',
            'season_name'
          ]
        ) }} as fixture_id

    from source

)

select * from renamed
