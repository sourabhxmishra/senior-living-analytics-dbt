-- One row per resident stay, enriched with unit attributes and length of stay.
select
    r.resident_id,
    r.community_id,
    r.unit_id,
    u.unit_type,
    r.care_level,
    r.gender,
    r.birth_date,
    date_diff('year', r.birth_date, r.move_in_date) as age_at_move_in,
    r.move_in_date,
    r.move_out_date,
    r.move_out_reason,
    r.move_out_date is null as is_current_resident,
    date_diff(
        'day', r.move_in_date,
        coalesce(r.move_out_date, cast('{{ var("analysis_end_date") }}' as date))
    ) as length_of_stay_days,
    u.monthly_rate_usd
from {{ ref('stg_residents') }} as r
inner join {{ ref('stg_units') }} as u
    on r.unit_id = u.unit_id
