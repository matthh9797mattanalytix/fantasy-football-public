{{
  config(
    cluster_by=["id"]
    )
}}

select

    element.id,
    element.season,
    element.season_start_year,
    element.element_id,
    element.element_name,
    element.element_code,
    element_type.singular_name as position

from {{ ref('stg_fantasy_football__elements') }} as element
left join {{ ref('stg_fantasy_football__element_types') }} as element_type
    on
        element.element_type = element_type.element_type_id
        and element.season = element_type.season
