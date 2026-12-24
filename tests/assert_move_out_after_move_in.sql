-- A resident cannot move out on or before their move-in date.
select *
from {{ ref('stg_residents') }}
where move_out_date is not null
  and move_out_date <= move_in_date
