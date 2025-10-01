{% set teams_fields = [
    'id',
    'strength_defence_home',
    'strength_defence_away',
    'strength_attack_away',
    'strength_attack_home',
    'win',
    'strength',
    'short_name',
    'points',
    'strength_overall_away',
    'played',
    'loss',
    'strength_overall_home',
    'code',
    'unavailable',
    'position',
    'draw',
    'pulse_id',
    'name',
    '_dlt_load_id'
] %}

with current_data as (

    select
        '{{ var("current_season") }}' as season_name,
        {% for field in teams_fields -%}
        {{ adapter.quote(field) }},
        {% endfor -%}
        true as is_current_season

    from {{ source('fantasy_football', 'teams') }}

),

historical_data as (

    select
        {% for field in teams_fields -%}
        {{ adapter.quote(field) }},
        {% endfor -%}
        false as is_current_season

    from {{ source('fantasy_football_history', 'teams') }}

),

unioned as (

    select * from current_data
    union all
    select * from historical_data

)

select

    unioned.*,
    {# join the inserted at timestamp for the row for snapshotting #}
    dlt_load.inserted_at as updated_at

from unioned
left join {{ source('fantasy_football', '_dlt_loads') }} as dlt_load
    on cast(unioned._dlt_load_id as string) = cast(dlt_load.load_id as string)
