{% set events_fields = [
    'id',
    'most_captained',
    'transfers_made',
    'top_element_info',
    'can_manage',
    'overrides',
    'h2h_ko_matches_created',
    'cup_leagues_created',
    'chip_plays',
    'is_next',
    'deadline_time_game_offset',
    'deadline_time',
    'most_transferred_in',
    'highest_score',
    'finished',
    'released',
    'can_enter',
    'average_entry_score',
    'highest_scoring_entry',
    'deadline_time_epoch',
    'top_element',
    'is_previous',
    'is_current',
    'ranked_count',
    'data_checked',
    'most_selected',
    'name'
] %}

with unioned as (

    select

        '{{ var("current_season") }}' as season_name,
        {% for field in events_fields %}
        {{ field }},
        {% endfor %}
        true as is_current_season

    from {{ source('fantasy_football', 'events') }}
    union all
    select

        season_name,
        {% for field in events_fields %}
        {{ field }},
        {% endfor %}
        false as is_current_season

    from {{ source('fantasy_football_history', 'events') }}

)

select *
from unioned
