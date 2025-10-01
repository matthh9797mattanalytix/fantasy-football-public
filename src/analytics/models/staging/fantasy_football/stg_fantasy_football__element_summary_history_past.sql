with source as (

    select *
    from
        {{ source('fantasy_football_history', 'element_summary_history_past') }}

),

renamed as (

    select

        {{ dbt_utils.generate_surrogate_key(
        [
            'element_code',
            'season_name'
        ]
        ) }} as id,
        {{ adapter.quote("element_code") }},
        {{ adapter.quote("season_name") }},
        cast(left(season_name, 4) as integer) as season_start_year,
        {{ adapter.quote("start_cost") }} / 10 as start_cost,
        {{ adapter.quote("end_cost") }} / 10 as end_cost,
        (end_cost - start_cost) / 10 as cost_change,
        {{ adapter.quote("starts") }},
        round(starts / 38, 2) as start_percentage,
        {{ adapter.quote("total_points") }},
        round(total_points / ((start_cost + end_cost) / 20), 2)
            as points_per_million,
        round(if(minutes = 0, 0, total_points / minutes), 2)
            as points_per_minute,
        {{ adapter.quote("goals_scored") }} as total_goals,
        round(if(goals_scored = 0, 0, minutes / goals_scored), 2)
            as minutes_per_goal,
        {{ adapter.quote("assists") }} as total_assists,
        round(if(assists = 0, 0, minutes / assists), 2) as minutes_per_assist,
        {{ adapter.quote("mng_underdog_draw") }},
        {{ adapter.quote("mng_underdog_win") }},
        {{ adapter.quote("mng_loss") }},
        {{ adapter.quote("mng_draw") }},
        {{ adapter.quote("mng_win") }},
        {{ adapter.quote("expected_goals_conceded") }},
        {{ adapter.quote("expected_goal_involvements") }},
        {{ adapter.quote("expected_assists") }},
        {{ adapter.quote("expected_goals") }},
        {{ adapter.quote("ict_index") }},
        {{ adapter.quote("mng_goals_scored") }},
        {{ adapter.quote("creativity") }},
        {{ adapter.quote("influence") }},
        {{ adapter.quote("bps") }},
        {{ adapter.quote("bonus") }},
        {{ adapter.quote("saves") }},
        {{ adapter.quote("yellow_cards") }},
        {{ adapter.quote("penalties_saved") }},
        {{ adapter.quote("mng_clean_sheets") }},
        {{ adapter.quote("own_goals") }},
        {{ adapter.quote("red_cards") }},
        {{ adapter.quote("goals_conceded") }},
        {{ adapter.quote("minutes") }},
        {{ adapter.quote("penalties_missed") }},
        {{ adapter.quote("clean_sheets") }},
        {{ adapter.quote("threat") }}

    from source

)

select * from renamed
