-- dashboard_protect_list.sql
-- The 40 protected products (P7), with the Stage 4 plan for each. Used by the dashboard's stock page.

-- name: DASH_protect_list
-- question: What should the store buy of each protected product, and did it run out last time?
-- The plan matches notebooks/01_holiday_buy_forecast.ipynb: normal weekly units x a department multiple
-- worked out from the OTHER products in the department.
with p as (
    select
        p.item_name,
        any_value(p.department)                                           as department,
        sum(if(i.order_date between '2020-11-02' and '2020-11-22', i.quantity, 0)) / 3          as normal_week,
        sum(if(i.order_date between '2020-11-02' and '2020-11-22', i.item_revenue_in_usd, 0))   as before_usd,
        sum(if(i.order_date between '2020-11-23' and '2020-12-20', i.quantity, 0))              as peak_units,
        sum(if(i.order_date between '2020-11-23' and '2020-12-20', i.item_revenue_in_usd, 0))   as peak_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line and p.department not in ('Gift Cards', 'Other')
    group by p.item_name
),
planned as (
    select
        *,
        normal_week * (sum(peak_units) over (partition by department) - peak_units)
                    / (sum(normal_week) over (partition by department) - normal_week)            as plan_units,
        row_number() over (order by before_usd desc, item_name)                                  as rank_before_peak
    from p
),
sold_out as (
    select item_name, min(first_day) as first_day,
           sum(date_diff(least(last_day_out, date '2020-12-20'), first_day, day) + 1) as days_out
    from ga4_dataset.fct_sold_out_periods
    where first_day <= '2020-12-20'
    group by item_name
)
select
    a.rank_before_peak,
    a.item_name                                                           as product,
    a.department,
    round(a.normal_week, 1)                                               as normal_week_units,
    round(a.plan_units)                                                   as units_to_buy,
    a.peak_units                                                          as units_sold_in_peak,
    round(a.peak_usd)                                                     as peak_revenue_usd,
    if(s.item_name is null, 'No', 'Yes')                                  as looked_sold_out,
    coalesce(s.days_out, 0)                                               as peak_days_sold_out,
    s.first_day                                                           as sold_out_from
from planned as a
left join sold_out as s on a.item_name = s.item_name
where a.rank_before_peak <= 40
order by a.rank_before_peak;
