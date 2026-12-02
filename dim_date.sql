with spine as (
    select
        dateadd(
            day,
            row_number() over (order by seq4()) - 1,
            to_date('{{ var("date_spine_start") }}')
        ) as date_day
    from table(generator(rowcount => 1000))
)

select
    date_day,
    year(date_day)                    as year,
    quarter(date_day)                 as quarter,
    month(date_day)                   as month,
    monthname(date_day)               as month_name,
    date_trunc('month', date_day)     as month_start,
    dayofweekiso(date_day)            as day_of_week,
    dayname(date_day)                 as day_name,
    dayofweekiso(date_day) in (6, 7)  as is_weekend
from spine
where date_day <= to_date('{{ var("date_spine_end") }}')
