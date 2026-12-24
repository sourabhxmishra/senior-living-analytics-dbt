select
    staff_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    community_id,
    lower(trim(role)) as role,
    lower(trim(employment_type)) as employment_type,
    cast(hire_date as date) as hire_date,
    cast(nullif(cast(termination_date as varchar), '') as date) as termination_date,
    cast(hourly_rate_usd as decimal(10, 2)) as hourly_rate_usd
from {{ ref('staff') }}
