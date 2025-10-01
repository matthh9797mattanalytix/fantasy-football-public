{% set predictors = [
    'goals_scored',
    'assists',
    'expected_goals',
    'expected_assists',
    'bonus',
    'saves',
    'influence',
    'minutes',
    'clean_sheets',
    'disciplinary_points'
] %}

select

    *,
    -- @TODO this may move to team_peformance in the future
    dense_rank() over (
        partition by element, season
        order by fixture_id
    ) as team_fixture_number,
    sum(if(has_started, 1, 0)) over (
        partition by element
        order by fixture_id
        rows between 4 preceding and 1 preceding
    ) as starts_last_4,
    sum(if(has_started, 1, 0)) over (
        partition by element, season
        order by fixture_id
        rows between unbounded preceding and 1 preceding
    ) as starts_season,
    sum(if(has_started, 1, 0)) over (
        partition by element
        order by fixture_id
        rows between unbounded preceding and 1 preceding
    ) as starts_ever,

    {# predictors #}
    {%- for item in [4,6,8] %}
        round(avg(points) over (
            partition by element
            order by fixture_id
            rows between {{ item }} preceding and 1 preceding
        ), 2) as points_per_game_last_{{ item }},
    {% endfor -%}
    round(avg(points) over (
        partition by element, season
        order by fixture_id
        rows between unbounded preceding and 1 preceding
    ), 2) as points_per_game_season,

    {%- for item in predictors %}
        round(avg({{ item }}) over (
            partition by element, season
            order by fixture_id
            rows between unbounded preceding and 1 preceding
        ), 2) as avg_{{ item }}_season,
    {% endfor %}

    {# target variables #}
    {%- for item in [3,4,6,8] %}
        round(avg(points) over (
            partition by element
            order by fixture_id
            rows between current row and {{ item - 1 }} following
        ), 2) as points_per_game_next_{{ item }} {% if not loop.last %},
        {% endif %}
    {% endfor %}

from {{ ref('int_player_performance_enriched_with_player_summaries') }}
