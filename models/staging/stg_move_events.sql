select
    event_id,
    resident_id,
    community_id,
    unit_id,
    lower(trim(event_type)) as event_type,
    cast(event_date as date) as event_date,
    lower(trim(event_reason)) as event_reason
from {{ ref('move_events') }}
