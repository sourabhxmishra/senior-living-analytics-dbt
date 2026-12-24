-- Daily date dimension covering the analysis window.
with spine as (
    select
        unnest(generate_series(
            cast('{{ var("analysis_start_date") }}' as date),
            cast('{{ var("analysis_end_date") }}' as date),
            interval 1 day
        ))::date as date_day
)

select
    date_day,
    cast(strftime(date_day, '%Y%m%d') as integer) as date_key,
    extract(year from date_day)::integer as year,
    extract(quarter from date_day)::integer as quarter,
    extract(month from date_day)::integer as month,
    strftime(date_day, '%B') as month_name,
    date_trunc('month', date_day)::date as month_start_date,
    extract(day from date_day)::integer as day_of_month,
    extract(dow from date_day)::integer as day_of_week,
    strftime(date_day, '%A') as day_name,
    extract(dow from date_day) in (0, 6) as is_weekend
from spine
