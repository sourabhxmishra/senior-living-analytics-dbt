-- One row per move-in / move-out event, enriched for BI filtering.
select
    e.event_id,
    e.event_date,
    cast(strftime(e.event_date, '%Y%m%d') as integer) as date_key,
    e.event_type,
    e.event_type = 'move_in' as is_move_in,
    e.event_type = 'move_out' as is_move_out,
    e.event_reason,
    e.resident_id,
    e.community_id,
    c.community_name,
    e.unit_id,
    s.care_level,
    s.unit_type,
    s.age_at_move_in,
    s.length_of_stay_days,
    s.monthly_rate_usd
from {{ ref('stg_move_events') }} as e
inner join {{ ref('int_resident_stays') }} as s
    on e.resident_id = s.resident_id
inner join {{ ref('dim_community') }} as c
    on e.community_id = c.community_id
