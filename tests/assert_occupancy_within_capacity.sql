-- Occupied units can never exceed capacity, and occupancy % stays in [0, 100].
select *
from {{ ref('fct_occupancy_daily') }}
where occupied_units > capacity_units
   or occupied_units < 0
   or occupancy_pct < 0
   or occupancy_pct > 100
