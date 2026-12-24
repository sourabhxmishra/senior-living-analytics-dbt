-- One row per community per month: hires, terminations, headcount, turnover.
-- turnover_rate_pct = terminations in month / average headcount
-- (mean of headcount at month start and month end) * 100.
with months as (
    select distinct month_start_date
    from {{ ref('dim_date') }}
),

monthly as (
    select
        m.month_start_date,
        c.community_id,
        c.community_name,
        count(s.staff_id) filter (
            where s.hire_date >= m.month_start_date
              and s.hire_date < m.month_start_date + interval 1 month
        ) as hires,
        count(s.staff_id) filter (
            where s.termination_date >= m.month_start_date
              and s.termination_date < m.month_start_date + interval 1 month
        ) as terminations,
        count(s.staff_id) filter (
            where s.hire_date < m.month_start_date
              and (s.termination_date is null or s.termination_date >= m.month_start_date)
        ) as headcount_start,
        count(s.staff_id) filter (
            where s.hire_date < m.month_start_date + interval 1 month
              and (s.termination_date is null
                   or s.termination_date >= m.month_start_date + interval 1 month)
        ) as headcount_end
    from months as m
    cross join {{ ref('dim_community') }} as c
    left join {{ ref('int_staff_tenure') }} as s
        on s.community_id = c.community_id
    group by all
)

select
    month_start_date,
    community_id,
    community_name,
    hires,
    terminations,
    headcount_start,
    headcount_end,
    round(
        100.0 * terminations
        / nullif((headcount_start + headcount_end) / 2.0, 0),
        2
    ) as turnover_rate_pct
from monthly
