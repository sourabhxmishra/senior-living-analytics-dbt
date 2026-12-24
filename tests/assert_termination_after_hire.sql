-- Staff cannot be terminated before they are hired.
select *
from {{ ref('stg_staff') }}
where termination_date is not null
  and termination_date < hire_date
