-- One row per calendar day in the export window. Dates are in the GA4 property time zone,
-- the same as event_date, so they join cleanly to the facts.
-- The two has_* flags mark days when tracking can be trusted. Filter on them before using
-- cart metrics (has_reliable_cart_data) or orders and demand (has_complete_orders).
with dates as (

    select date_day
    from unnest(generate_date_array(
        parse_date('%Y%m%d', '{{ var("ga4_start_date") }}'),
        parse_date('%Y%m%d', '{{ var("ga4_end_date") }}')
    )) as date_day

)

select
    date_day,
    extract(year from date_day)                         as year,
    extract(month from date_day)                        as month_number,
    format_date('%B', date_day)                         as month_name,
    format_date('%Y-%m', date_day)                      as year_month,
    date_trunc(date_day, week(monday))                  as week_start_date,
    extract(isoweek from date_day)                      as iso_week,
    extract(dayofweek from date_day)                    as day_of_week_number,  -- 1 = Sunday
    format_date('%A', date_day)                         as day_name,
    extract(dayofweek from date_day) in (1, 7)          as is_weekend,
    case date_day
        when date '2020-11-26' then 'Thanksgiving'
        when date '2020-11-27' then 'Black Friday'
        when date '2020-11-30' then 'Cyber Monday'
        when date '2020-12-24' then 'Christmas Eve'
        when date '2020-12-25' then 'Christmas Day'
        when date '2020-12-31' then 'New Years Eve'
        when date '2021-01-01' then 'New Years Day'
    end                                                 as retail_event,
    date_day between date '2020-11-20' and date '2020-12-31'  as is_holiday_season,
    date_day >= date '{{ var("cart_reliable_from") }}'        as has_reliable_cart_data,
    date_day < date '{{ var("orders_incomplete_from") }}'     as has_complete_orders
from dates
