

with unioned as (

    select
        '{{ var("current_season") }}' as season_name,
        cast(id as integer) as id,
        cast(plural_name as string) as plural_name,
        cast(plural_name_short as string) as plural_name_short,
        cast(singular_name as string) as singular_name,
        cast(singular_name_short as string) as singular_name_short,
        cast(squad_select as integer) as squad_select,
        cast(squad_min_play as integer) as squad_min_play,
        cast(squad_max_play as integer) as squad_max_play,
        cast(ui_shirt_specific as boolean) as ui_shirt_specific,
        {# cast(sub_positions_locked as string) as sub_positions_locked, #}
        cast(element_count as integer) as element_count,
        cast(_dlt_load_id as string) as _dlt_load_id,
        cast(_dlt_id as string) as _dlt_id,
        true as is_current_season
    from {{ source('fantasy_football', 'element_types') }}
    union all
    select
        cast(season_name as string) as season_name,
        cast(id as integer) as id,
        cast(plural_name as string) as plural_name,
        cast(plural_name_short as string) as plural_name_short,
        cast(singular_name as string) as singular_name,
        cast(singular_name_short as string) as singular_name_short,
        cast(squad_select as integer) as squad_select,
        cast(squad_min_play as integer) as squad_min_play,
        cast(squad_max_play as integer) as squad_max_play,
        cast(ui_shirt_specific as boolean) as ui_shirt_specific,
        {# cast(sub_positions_locked as string) as sub_positions_locked, #}
        cast(element_count as integer) as element_count,
        cast(_dlt_load_id as string) as _dlt_load_id,
        cast(_dlt_id as string) as _dlt_id,
        false as is_current_season
    from {{ source('fantasy_football_history', 'element_types') }}

)

select *
from unioned
