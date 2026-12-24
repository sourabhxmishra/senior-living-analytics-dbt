-- One row per staff member with tenure as of the analysis end date.
select
    staff_id,
    community_id,
    role,
    employment_type,
    hire_date,
    termination_date,
    termination_date is null as is_active,
    date_diff(
        'day', hire_date,
        coalesce(termination_date, cast('{{ var("analysis_end_date") }}' as date))
    ) as tenure_days,
    round(
        date_diff(
            'day', hire_date,
            coalesce(termination_date, cast('{{ var("analysis_end_date") }}' as date))
        ) / 365.25,
        2
    ) as tenure_years,
    case
        when date_diff('day', hire_date, coalesce(termination_date, cast('{{ var("analysis_end_date") }}' as date))) < 365
            then 'under_1_year'
        when date_diff('day', hire_date, coalesce(termination_date, cast('{{ var("analysis_end_date") }}' as date))) < 1095
            then '1_to_3_years'
        else 'over_3_years'
    end as tenure_band,
    hourly_rate_usd
from {{ ref('stg_staff') }}
