with source as (

    select * from {{ ref('base_fantasy_football__fixtures') }}

),

renamed as (

    select

        {{ dbt_utils.generate_surrogate_key(
          [
            'id',
            'season_name'
          ]
        ) }} as id,
        {{ adapter.quote("id") }} as match_number,
        {{ adapter.quote("season_name") }} as season,
        cast(left(season_name, 4) as integer) as season_start_year,
        {{ adapter.quote("team_h") }},
        {{ adapter.quote("team_a") }},
        {{ adapter.quote("team_h_score") }},
        {{ adapter.quote("team_a_score") }},
        case
            when team_h_score > team_a_score then 3
            when team_h_score = team_a_score then 1
            when team_h_score < team_a_score then 0
        end as team_h_points,
        case
            when team_a_score > team_h_score then 3
            when team_a_score = team_h_score then 1
            when team_a_score < team_h_score then 0
        end as team_a_points,
        {{ adapter.quote("pulse_id") }},
        {{ adapter.quote("minutes") }},
        {{ adapter.quote("provisional_start_time") }},
        {{ adapter.quote("team_h_difficulty") }},
        {{ adapter.quote("kickoff_time") }},
        extract(year from kickoff_time) as kickoff_year,
        extract(month from kickoff_time) as kickoff_month,
        extract(day from kickoff_time) as kickoff_day,
        {{ adapter.quote("started") }},
        {{ adapter.quote("code") }},
        {{ adapter.quote("finished") }},
        {{ adapter.quote("finished_provisional") }},
        {{ adapter.quote("team_a_difficulty") }},
        {{ adapter.quote("stats") }},
        cast({{ adapter.quote("event") }} as integer) as event,
        {{ adapter.quote("is_current_season") }}

    from source

),

enhanced as (

    select

        *,
        case
            when event <= 4 then "1. Opening Weeks"
            when event <= 10 then "2. Early Season"
            when event <= 16 then "3. Pre-Christmas"
            when event <= 20 then "4. Christmas Period"
            when event <= 24 then "5. January Transfer Window"
            when event <= 30 then "6. Post Window"
            else "7. Run In"
        end as season_phase

    from renamed

)

select * from enhanced
