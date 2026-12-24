-- One row per community with unit capacity by care level.
select
    c.community_id,
    c.community_name,
    c.city,
    c.state,
    c.opened_date,
    count(u.unit_id) as total_units,
    count(u.unit_id) filter (where u.care_level = 'independent_living') as independent_living_units,
    count(u.unit_id) filter (where u.care_level = 'assisted_living') as assisted_living_units,
    count(u.unit_id) filter (where u.care_level = 'memory_care') as memory_care_units,
    round(avg(u.monthly_rate_usd), 2) as avg_monthly_rate_usd
from {{ ref('stg_communities') }} as c
left join {{ ref('stg_units') }} as u
    on c.community_id = u.community_id
group by all
