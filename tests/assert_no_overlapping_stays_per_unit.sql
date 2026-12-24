-- Two residents must never occupy the same unit at the same time.
select
    a.unit_id,
    a.resident_id as resident_a,
    b.resident_id as resident_b
from {{ ref('stg_residents') }} as a
inner join {{ ref('stg_residents') }} as b
    on a.unit_id = b.unit_id
    and a.resident_id < b.resident_id
    and a.move_in_date < coalesce(b.move_out_date, date '9999-12-31')
    and b.move_in_date < coalesce(a.move_out_date, date '9999-12-31')
