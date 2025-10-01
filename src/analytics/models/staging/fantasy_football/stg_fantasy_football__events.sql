with source as (

    select * from {{ ref('base_fantasy_football__events') }}

),

renamed as (

    select

        {{ dbt_utils.generate_surrogate_key(
          [
            'id',
            'season_name'
          ]
        ) }} as id,
        cast({{ adapter.quote("id") }} as integer) as event_id,
        {{ adapter.quote("season_name") }} as season,
        cast(left(season_name, 4) as integer) as season_start_year,
        {{ adapter.quote("most_captained") }},
        {{ adapter.quote("transfers_made") }},
        {{ adapter.quote("top_element_info") }},
        {{ adapter.quote("can_manage") }},
        {{ adapter.quote("overrides") }},
        {{ adapter.quote("h2h_ko_matches_created") }},
        {{ adapter.quote("cup_leagues_created") }},
        {{ adapter.quote("chip_plays") }},
        {{ adapter.quote("is_next") }},
        {{ adapter.quote("deadline_time_game_offset") }},
        {{ adapter.quote("deadline_time") }},
        {{ adapter.quote("most_transferred_in") }},
        {{ adapter.quote("highest_score") }},
        {{ adapter.quote("finished") }},
        {{ adapter.quote("released") }},
        {{ adapter.quote("can_enter") }},
        {{ adapter.quote("average_entry_score") }},
        {{ adapter.quote("highest_scoring_entry") }},
        {{ adapter.quote("deadline_time_epoch") }},
        {{ adapter.quote("top_element") }},
        {{ adapter.quote("is_previous") }},
        {{ adapter.quote("is_current") }},
        {{ adapter.quote("ranked_count") }},
        {{ adapter.quote("data_checked") }},
        {{ adapter.quote("most_selected") }},
        {{ adapter.quote("name") }},
        {{ adapter.quote("is_current_season") }}

    from source

)

select * from renamed
