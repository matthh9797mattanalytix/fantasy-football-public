{{
  config(
    cluster_by=["id"]
    )
}}

select

    fixture.id,
    fixture.season,
    fixture.match_number,
    event.name as event,
    fixture.kickoff_time,
    fixture.season_phase,
    team_h.name as team_h_name,
    team_a.name as team_a_name,
    fixture.team_h_score,
    fixture.team_a_score,
    fixture.team_h_points,
    fixture.team_a_points,
    fixture.team_h_difficulty,
    fixture.team_a_difficulty,
    team_h.strength_defence_home as team_h_strength_defence_home_api,
    team_h.strength_defence_away as team_h_strength_defence_away_api,
    team_h.strength_attack_home as team_h_strength_attack_home_api,
    team_h.strength_attack_away as team_h_strength_attack_away_api,
    team_a.strength_defence_home as team_a_strength_defence_home_api,
    team_a.strength_defence_away as team_a_strength_defence_away_api,
    team_a.strength_attack_home as team_a_strength_attack_home_api,
    team_a.strength_attack_away as team_a_strength_attack_away_api,
    fixture.event as event_id

from {{ ref('stg_fantasy_football__fixtures') }} as fixture
left join {{ ref('stg_fantasy_football__teams') }} as team_h
    on
        fixture.team_h = team_h.team_id
        and fixture.season = team_h.season
left join {{ ref('stg_fantasy_football__teams') }} as team_a
    on
        fixture.team_a = team_a.team_id
        and fixture.season = team_a.season
left join {{ ref('stg_fantasy_football__events') }} as event
    on
        fixture.event = event.event_id
        and fixture.season = event.season
