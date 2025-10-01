with source as (

    select * from {{ ref('base_fantasy_football__teams') }}

),

renamed as (

    select

        {{ dbt_utils.generate_surrogate_key(
          [
            'id',
            'season_name'
          ]
        ) }} as id,
        {{ adapter.quote("id") }} as team_id,
        {{ adapter.quote("season_name") }} as season,
        cast(left(season_name, 4) as integer) as season_start_year,
        {{ adapter.quote("strength_defence_home") }},
        {{ adapter.quote("strength_defence_away") }},
        {{ adapter.quote("strength_attack_away") }},
        {{ adapter.quote("strength_attack_home") }},
        {{ adapter.quote("win") }},
        {{ adapter.quote("strength") }},
        {{ adapter.quote("short_name") }},
        {{ adapter.quote("points") }},
        {{ adapter.quote("strength_overall_away") }},
        {{ adapter.quote("played") }},
        {{ adapter.quote("loss") }},
        {{ adapter.quote("strength_overall_home") }},
        {{ adapter.quote("code") }},
        {{ adapter.quote("unavailable") }},
        {{ adapter.quote("position") }},
        {{ adapter.quote("draw") }},
        {{ adapter.quote("pulse_id") }},
        {{ adapter.quote("name") }},
        {{ adapter.quote("is_current_season") }},
        {{ adapter.quote("updated_at") }}

    from source

)

select * from renamed
