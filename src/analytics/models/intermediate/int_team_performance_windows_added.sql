select

    *,
    dense_rank() over (
        partition by team, season
        order by kickoff_time
    ) as fixture_number,
    {# opponent attacking strength windows #}
    {%- for item in [4,8] %}
        round(avg(opponent_strength_attack_api) over (
            partition by team, season
            order by kickoff_time
            rows between {{ item }} preceding and 1 preceding
        ), 2) as opponent_strength_attack_api_last_{{ item }},
    {% endfor -%}
    {%- for item in [4,8] %}
        round(avg(opponent_strength_attack_api) over (
            partition by team, season
            order by kickoff_time
            rows between current row and {{ item - 1 }} following
        ), 2) as opponent_strength_attack_api_next_{{ item }},
    {% endfor -%}
    round(avg(opponent_strength_attack_api) over (
        partition by team, season
        order by kickoff_time
        rows between unbounded preceding and 1 preceding
    ), 2) as opponent_strength_attack_api_season,
    {# opponent defensive strength windows #}
    {%- for item in [4,8] %}
        round(avg(opponent_strength_defence_api) over (
            partition by team, season
            order by kickoff_time
            rows between {{ item }} preceding and 1 preceding
        ), 2) as opponent_strength_defence_api_last_{{ item }},
    {% endfor -%}
    {%- for item in [4,8] %}
        round(avg(opponent_strength_defence_api) over (
            partition by team, season
            order by kickoff_time
            rows between current row and {{ item - 1 }} following
        ), 2) as opponent_strength_defence_api_next_{{ item }},
    {% endfor -%}
    round(avg(opponent_strength_defence_api) over (
        partition by team, season
        order by kickoff_time
        rows between unbounded preceding and 1 preceding
    ), 2) as opponent_strength_defence_api_season,

    round(avg(goals) over (
        partition by team, season
        order by kickoff_time
        rows between unbounded preceding and 1 preceding
    ), 2) as goals_per_game_season,

    round(avg(opponent_goals) over (
        partition by team, season
        order by kickoff_time
        rows between unbounded preceding and 1 preceding
    ), 2) as opponent_goals_per_game_season,

    sum(team_points) over (
        partition by team, season
        order by kickoff_time
        rows between unbounded preceding and 1 preceding
    ) as points_season

from {{ ref('int_fixtures_pivoted_long') }}
