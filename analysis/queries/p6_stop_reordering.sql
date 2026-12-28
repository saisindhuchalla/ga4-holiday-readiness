-- p6_stop_reordering.sql
-- Problem: demand collapses after the peak. When should the store stop reordering, and what should it clear early?
-- Leaves out bulk lines (20+ units), gift cards and days with incomplete orders. Lead time: 4 weeks (assumption).

-- name: P6a_the_drop_by_day
-- question: On which day does demand fall away?
select
    i.order_date,
    format_date('%A', i.order_date)                                       as weekday,
    sum(i.quantity)                                                       as units,
    sum(if(p.department = 'Apparel', i.quantity, 0))                      as apparel,
    sum(if(p.department = 'Lifestyle', i.quantity, 0))                    as lifestyle,
    sum(if(p.department = 'Campus Collection', i.quantity, 0))            as campus_collection,
    sum(if(p.department = 'Stationery', i.quantity, 0))                   as stationery
from ga4_dataset.fct_order_items as i
join ga4_dataset.dim_products as p on i.item_id = p.item_id
where not i.is_bulk_line
  and p.department != 'Gift Cards'
  and i.order_date between '2020-12-14' and '2020-12-27'
group by i.order_date
order by i.order_date;

-- name: P6b_last_useful_order_date
-- question: If an order takes 4 weeks to arrive, how much of the peak is left when it gets here?
with sales as (
    select i.order_date, i.quantity
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line and p.department != 'Gift Cards'
)

select
    order_placed,
    date_add(order_placed, interval 28 day)                               as stock_arrives,
    if(order_placed < '2020-11-09', null, round((select sum(quantity) from sales where order_date between date_sub(order_placed, interval 7 day) and date_sub(order_placed, interval 1 day))
          / (select sum(quantity) / 3 from sales where order_date between '2020-11-02' and '2020-11-22'), 2)) as last_week_vs_normal_when_ordering,
    coalesce((select sum(quantity) from sales where order_date between date_add(order_placed, interval 28 day) and '2020-12-20'), 0) as peak_units_still_to_sell,
    round(100 * coalesce((select sum(quantity) from sales where order_date between date_add(order_placed, interval 28 day) and '2020-12-20'), 0)
              / (select sum(quantity) from sales where order_date between '2020-11-23' and '2020-12-20'), 1)            as pct_of_peak_left
from unnest(generate_date_array('2020-10-26', '2020-11-30', interval 7 day)) as order_placed
order by order_placed;

-- name: P6c_looks_sold_out
-- question: Which products look sold out, and how many sales might that have cost?
-- Upper estimate: cart adds while sold out x the store's usual units sold per cart add. It is an upper
-- figure because some shoppers bought something else instead.
with usual as (
    -- the store's normal rate, on days when the product did not look sold out
    select
        sum(if(i.event_name = 'purchase' and i.quantity < 20, i.quantity, 0))
            / countif(i.event_name = 'add_to_cart' and i.is_cart_item)     as units_per_cart_add
    from ga4_dataset.stg_ga4__items as i
    join ga4_dataset.dim_date as d
        on i.event_date = d.date_day
    left join ga4_dataset.fct_sold_out_periods as s
        on i.item_name = s.item_name and i.event_date between s.first_day and s.last_day_out
    where d.has_reliable_cart_data and d.has_complete_orders
      and s.item_name is null
),

prices as (
    select item_name, sum(item_revenue_in_usd) / sum(quantity)            as avg_price
    from ga4_dataset.stg_ga4__items
    where event_name = 'purchase' and quantity > 0
    group by item_name
)

select
    coalesce(s.item_name, 'ALL PRODUCTS')                                 as product,
    count(distinct s.item_name)                                           as products,
    countif(s.first_day <= '2020-12-20')                                  as periods_starting_in_peak,
    min(s.first_day)                                                      as first_day,
    max(s.last_day_out)                                                   as last_day_out,
    sum(s.days_out)                                                       as days_out,
    sum(s.cart_adds)                                                      as cart_adds,
    sum(s.checkouts)                                                      as checkouts,
    round(sum(s.cart_adds_in_peak * u.units_per_cart_add))                as units_missed_in_peak_upper,
    round(sum(s.cart_adds_in_peak * u.units_per_cart_add * p.avg_price))  as revenue_missed_in_peak_upper_usd,
    round(sum(s.cart_adds * u.units_per_cart_add * p.avg_price))          as revenue_missed_total_upper_usd,
    round(any_value(u.units_per_cart_add), 2)                             as units_per_cart_add_used
from ga4_dataset.fct_sold_out_periods as s
cross join usual as u
left join prices as p
    on s.item_name = p.item_name
group by rollup(s.item_name)
order by cart_adds desc;

-- name: P6d_after_the_peak_by_product
-- question: Which popular products kept selling in January, and which slowed while still in stock?
-- Popular: 60 or more units in the four peak weeks. January: 28 December to 24 January.
with sales as (
    select
        p.item_name,
        any_value(p.department)                                           as department,
        sum(if(i.order_date between '2020-11-23' and '2020-12-20', i.quantity, 0)) / 4  as peak_week,
        sum(if(i.order_date between '2020-12-28' and '2021-01-24', i.quantity, 0)) / 4  as january_week
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line and p.department not in ('Gift Cards', 'Other')
    group by p.item_name
    having peak_week >= 15
),

out_in_january as (
    select distinct item_name
    from ga4_dataset.fct_sold_out_periods
    where last_day_out >= '2020-12-28'
),

browsed_in_january as (
    select item_name, countif(event_name = 'add_to_cart' and is_cart_item) as cart_adds
    from ga4_dataset.stg_ga4__items
    where event_name in ('view_item', 'select_item', 'add_to_cart')
      and event_date between '2020-12-28' and '2021-01-24'
    group by item_name
)

select
    case
        when o.item_name is not null               then '1 Looked sold out for part of January'
        when b.item_name is null                   then '4 Cannot tell: not seen while browsing'
        when s.january_week >= s.peak_week / 3     then '2 Kept selling'
        else                                            '3 Slowed while still for sale'
    end                                                                   as status,
    s.item_name,
    s.department,
    round(s.peak_week, 1)                                                 as peak_week_units,
    round(s.january_week, 1)                                              as january_week_units,
    round(100 * s.january_week / s.peak_week)                             as january_pct_of_peak,
    b.cart_adds                                                           as january_cart_adds
from sales as s
left join out_in_january as o on s.item_name = o.item_name
left join browsed_in_january as b on s.item_name = b.item_name
order by status, january_pct_of_peak desc;

-- name: P6e_how_fast_do_leftovers_clear
-- question: After the peak, how many weeks would it take to sell stock left over from the holiday buy?
select
    p.department,
    sum(if(i.order_date between '2020-11-23' and '2020-12-20', i.quantity, 0))                  as peak_units,
    round(sum(if(i.order_date between '2020-12-21' and '2021-01-24', i.quantity, 0)) / 5)       as units_per_week_after_peak,
    round(0.10 * sum(if(i.order_date between '2020-11-23' and '2020-12-20', i.quantity, 0))
          / (sum(if(i.order_date between '2020-12-21' and '2021-01-24', i.quantity, 0)) / 5), 1) as weeks_to_clear_10_pct_extra,
    round(0.25 * sum(if(i.order_date between '2020-11-23' and '2020-12-20', i.quantity, 0))
          / (sum(if(i.order_date between '2020-12-21' and '2021-01-24', i.quantity, 0)) / 5), 1) as weeks_to_clear_25_pct_extra
from ga4_dataset.fct_order_items as i
join ga4_dataset.dim_products as p on i.item_id = p.item_id
where not i.is_bulk_line and p.department not in ('Gift Cards', 'Other')
group by p.department
order by peak_units desc;
