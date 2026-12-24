select
    unit_id,
    community_id,
    cast(unit_number as varchar) as unit_number,
    lower(trim(unit_type)) as unit_type,
    lower(trim(care_level)) as care_level,
    cast(monthly_rate_usd as decimal(10, 2)) as monthly_rate_usd
from {{ ref('units') }}
