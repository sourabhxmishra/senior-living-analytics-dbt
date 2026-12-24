select
    community_id,
    trim(community_name) as community_name,
    trim(city) as city,
    upper(trim(state)) as state,
    cast(opened_date as date) as opened_date
from {{ ref('communities') }}
