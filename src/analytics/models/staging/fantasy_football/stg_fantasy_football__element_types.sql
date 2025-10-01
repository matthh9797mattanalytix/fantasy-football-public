with source as (

    select * from {{ ref('base_fantasy_football__element_types') }}

),

renamed as (

    select

        {{ dbt_utils.generate_surrogate_key(
          [
            'id',
            'season_name'
          ]
        ) }} as id,
        {{ adapter.quote("id") }} as element_type_id,
        {{ adapter.quote("season_name") }} as season,
        cast(left(season_name, 4) as integer) as season_start_year,
        {{ adapter.quote("singular_name") }},
        {{ adapter.quote("plural_name") }},
        {{ adapter.quote("singular_name_short") }},
        {{ adapter.quote("plural_name_short") }},
        {{ adapter.quote("element_count") }},
        {# {{ adapter.quote("sub_positions_locked") }}, #}
        {{ adapter.quote("squad_select") }},
        {{ adapter.quote("ui_shirt_specific") }},
        {{ adapter.quote("squad_max_play") }},
        {{ adapter.quote("squad_min_play") }},
        {{ adapter.quote("is_current_season") }}

    from source

)

select * from renamed
