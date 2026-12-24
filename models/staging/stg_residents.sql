select
    resident_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    cast(birth_date as date) as birth_date,
    lower(trim(gender)) as gender,
    community_id,
    unit_id,
    lower(trim(care_level)) as care_level,
    cast(move_in_date as date) as move_in_date,
    cast(nullif(cast(move_out_date as varchar), '') as date) as move_out_date,
    nullif(trim(move_out_reason), '') as move_out_reason
from {{ ref('residents') }}
