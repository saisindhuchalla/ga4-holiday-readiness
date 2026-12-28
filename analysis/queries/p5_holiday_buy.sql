-- p5_holiday_buy.sql
-- Problem: demand almost triples before the holidays. How early and how much should the store buy?
-- Leaves out bulk lines (20+ units), gift cards (no stock needed) and days with incomplete orders.
-- Normal weeks: 2 to 22 November. Peak weeks: 23 November to 20 December.

-- name: P5a_weekly_units_by_department
-- question: How do weekly units move through the season in each department?
select
    d.week_start_date,
    sum(i.quantity)                                                       as all_units,
    sum(if(p.department = 'Apparel', i.quantity, 0))                      as apparel,
    sum(if(p.department = 'Lifestyle', i.quantity, 0))                    as lifestyle,
    sum(if(p.department = 'Campus Collection', i.quantity, 0))            as campus_collection,
    sum(if(p.department = 'Stationery', i.quantity, 0))                   as stationery
from ga4_dataset.fct_order_items as i
join ga4_dataset.dim_products as p on i.item_id = p.item_id
join ga4_dataset.dim_date as d on i.order_date = d.date_day
where not i.is_bulk_line
  and p.department != 'Gift Cards'
  and d.has_complete_orders
  and d.date_day between '2020-11-02' and '2021-01-24'
group by d.week_start_date
order by d.week_start_date;

-- name: P5b_uplift_and_units_to_buy
-- question: How much more does each department sell in the four peak weeks than in a normal week?
with weekly as (
    select
        p.department,
        d.week_start_date,
        sum(i.quantity)                                                   as units,
        sum(i.item_revenue_in_usd)                                        as revenue_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    join ga4_dataset.dim_date as d on i.order_date = d.date_day
    where not i.is_bulk_line
      and p.department not in ('Gift Cards', 'Other')
      and d.date_day between '2020-11-02' and '2020-12-20'
    group by p.department, d.week_start_date
),

by_department as (
    select
        department,
        avg(if(week_start_date < '2020-11-23', units, null))              as normal_week,
        sum(if(week_start_date >= '2020-11-23', units, 0))                as peak_units,
        max(units)                                                        as busiest_week,
        array_agg(week_start_date order by units desc limit 1)[offset(0)] as busiest_week_start,
        sum(if(week_start_date >= '2020-11-23', revenue_usd, 0))          as peak_revenue_usd
    from weekly
    group by department
)

select
    department,
    round(normal_week)                                                    as normal_week_units,
    round(peak_units / 4)                                                 as average_peak_week_units,
    round(peak_units / 4 / normal_week, 1)                                as average_uplift,
    busiest_week_start,
    round(busiest_week / normal_week, 1)                                  as busiest_week_uplift,
    peak_units                                                            as units_sold_in_peak,
    round(peak_units / normal_week, 1)                                    as normal_weeks_of_stock_needed,
    round(peak_units - 4 * normal_week)                                   as extra_units_above_normal,
    round(peak_revenue_usd)                                               as peak_revenue_usd
from by_department
order by peak_revenue_usd desc;

-- name: P5c_when_does_it_start
-- question: On which date does demand first rise clearly above normal and stay there?
with daily as (
    select d.date_day, coalesce(sum(i.quantity), 0) as units
    from ga4_dataset.dim_date as d
    left join (
        select i.order_date, i.quantity
        from ga4_dataset.fct_order_items as i
        join ga4_dataset.dim_products as p on i.item_id = p.item_id
        where not i.is_bulk_line and p.department != 'Gift Cards'
    ) as i
        on i.order_date = d.date_day
    where d.date_day between '2020-11-02' and '2020-12-31'
    group by d.date_day
),

rolling as (
    select
        date_day,
        sum(units) over (order by date_day rows between 6 preceding and current row)   as last_7_days,
        (select sum(units) / 3 from daily where date_day <= '2020-11-22')              as normal_week
    from daily
)

select
    date_day                                                              as week_ending,
    last_7_days,
    round(last_7_days / normal_week, 2)                                   as times_normal
from rolling
where date_day in ('2020-11-15', '2020-11-20', '2020-11-22', '2020-11-24', '2020-11-26', '2020-11-29',
                   '2020-12-06', '2020-12-13', '2020-12-17', '2020-12-20', '2020-12-23', '2020-12-27')
order by date_day;

-- name: P5d_does_the_baseline_matter
-- question: Does the uplift change much if a different "normal" period is used?
with weekly as (
    select p.department, d.week_start_date, sum(i.quantity) as units
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    join ga4_dataset.dim_date as d on i.order_date = d.date_day
    where not i.is_bulk_line
      and p.department not in ('Gift Cards', 'Other')
      and d.date_day between '2020-11-02' and '2020-12-20'
    group by p.department, d.week_start_date
)

select
    department,
    round(avg(if(week_start_date >= '2020-11-23', units, null)) / avg(if(week_start_date = '2020-11-02', units, null)), 1) as vs_week_of_2_nov,
    round(avg(if(week_start_date >= '2020-11-23', units, null)) / avg(if(week_start_date < '2020-11-23', units, null)), 1) as vs_three_week_average,
    round(avg(if(week_start_date >= '2020-11-23', units, null)) / avg(if(week_start_date = '2020-11-16', units, null)), 1) as vs_week_of_16_nov
from weekly
group by department
order by department;

-- name: P5e_buying_calendar
-- question: How many units should arrive for each peak week, and when must they be ordered (4 weeks ahead)?
select
    p.department,
    d.week_start_date                                                     as needed_for_week_of,
    date_sub(d.week_start_date, interval 28 day)                          as order_by,
    sum(i.quantity)                                                       as units_sold
from ga4_dataset.fct_order_items as i
join ga4_dataset.dim_products as p on i.item_id = p.item_id
join ga4_dataset.dim_date as d on i.order_date = d.date_day
where not i.is_bulk_line
  and p.department not in ('Gift Cards', 'Other')
  and d.date_day between '2020-11-23' and '2020-12-20'
group by p.department, d.week_start_date
order by p.department, d.week_start_date;
