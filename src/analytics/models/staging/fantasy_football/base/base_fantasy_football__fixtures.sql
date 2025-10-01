{% set fixtures_fields = [
    'id',
    'team_h',
    'team_a',
    'team_h_score',
    'team_a_score',
    'pulse_id',
    'minutes',
    'provisional_start_time',
    'team_h_difficulty',
    'kickoff_time',
    'started',
    'code',
    'finished',
    'finished_provisional',
    'team_a_difficulty',
    'stats',
    'event'
] %}

with unioned as (

    select

        '{{ var("current_season") }}' as season_name,
        {% for field in fixtures_fields %}
        {{ field }},
        {% endfor %}
        true as is_current_season

    from {{ source('fantasy_football', 'fixtures') }}
    union all
    select

        season_name,
        {% for field in fixtures_fields %}
        {{ field }},
        {% endfor %}
        false as is_current_season

    from {{ source('fantasy_football_history', 'fixtures') }}

)

select *
from unioned
