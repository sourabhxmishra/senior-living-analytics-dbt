-- One row per community per day: occupied units vs capacity.
-- A unit counts as occupied on day D when move_in_date <= D < move_out_date
-- (the move-out day itself is vacant), or the resident has not moved out.
with occupancy as (
    select
        d.date_day,
        c.community_id,
        c.community_name,
        c.total_units as capacity_units,
        count(s.resident_id) as occupied_units
    from {{ ref('dim_date') }} as d
    cross join {{ ref('dim_community') }} as c
    left join {{ ref('int_resident_stays') }} as s
        on s.community_id = c.community_id
        and s.move_in_date <= d.date_day
        and (s.move_out_date is null or s.move_out_date > d.date_day)
    group by all
)

select
    date_day,
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    community_id,
    community_name,
    capacity_units,
    occupied_units,
    capacity_units - occupied_units as vacant_units,
    round(100.0 * occupied_units / nullif(capacity_units, 0), 2) as occupancy_pct
from occupancy
