-- p7_never_run_out.sql
-- Problem: a small group of products brings in most of the money. Which ones must never run out?
-- Leaves out bulk lines (20+ units), gift cards and days with incomplete orders. Peak: 23 November to 20 December.

-- name: P7a_how_concentrated
-- question: How many products bring in the first 50% and 80% of peak revenue?
with sales as (
    select
        p.item_name,
        p.department,
        i.order_date,
        i.quantity,
        i.item_revenue_in_usd                                             as revenue_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line
      and p.department not in ('Gift Cards', 'Other')
),

peak as (
    select
        item_name,
        any_value(department)                                             as department,
        sum(quantity)                                                     as units,
        sum(revenue_usd)                                                  as revenue_usd
    from sales
    where order_date between '2020-11-23' and '2020-12-20'
    group by item_name
),

ranked as (
    -- A: the products that bring the first 50% of peak revenue. B: up to 80%. C: the rest.
    select
        *,
        row_number() over (order by revenue_usd desc, item_name)          as revenue_rank,
        case
            when (sum(revenue_usd) over (order by revenue_usd desc, item_name) - revenue_usd) / sum(revenue_usd) over () < 0.5 then 'A'
            when (sum(revenue_usd) over (order by revenue_usd desc, item_name) - revenue_usd) / sum(revenue_usd) over () < 0.8 then 'B'
            else 'C'
        end                                                               as tier
    from peak
)

select
    tier,
    count(*)                                                              as products,
    round(100 * count(*) / sum(count(*)) over (), 1)                      as pct_of_products,
    round(sum(revenue_usd))                                               as peak_revenue_usd,
    round(100 * sum(revenue_usd) / sum(sum(revenue_usd)) over (), 1)      as pct_of_revenue,
    sum(units)                                                            as peak_units,
    round(sum(revenue_usd) / count(*))                                    as revenue_per_product_usd
from ranked
group by tier
order by tier;

-- name: P7b_could_it_be_known_in_advance
-- question: If the list had been chosen from November sales, how much peak revenue would it have covered?
with sales as (
    select
        p.item_name,
        p.department,
        i.order_date,
        i.quantity,
        i.item_revenue_in_usd                                             as revenue_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line
      and p.department not in ('Gift Cards', 'Other')
),

product as (
    select
        item_name,
        sum(if(order_date between '2020-11-02' and '2020-11-22', revenue_usd, 0))  as before_usd,
        sum(if(order_date between '2020-11-23' and '2020-12-20', revenue_usd, 0))  as peak_usd
    from sales
    group by item_name
),

ranks as (
    select
        *,
        row_number() over (order by before_usd desc, item_name)           as rank_before,
        row_number() over (order by peak_usd desc, item_name)             as rank_peak
    from product
)

select
    list_size,
    countif(rank_before <= list_size and rank_peak <= list_size)          as products_right,
    round(100 * countif(rank_before <= list_size and rank_peak <= list_size) / list_size)       as pct_right,
    round(100 * sum(if(rank_before <= list_size, peak_usd, 0)) / sum(peak_usd), 1)              as peak_revenue_covered_pct,
    round(100 * sum(if(rank_peak <= list_size, peak_usd, 0)) / sum(peak_usd), 1)                as best_possible_pct
from ranks
cross join unnest([20, 40, 60, 100]) as list_size
group by list_size
order by list_size;

-- name: P7c_did_the_top_products_run_out
-- question: How many of the most valuable products looked sold out during the peak?
-- Ranked by sales BEFORE the peak. Ranking by peak sales would hide the problem, because a product that
-- runs out earns less and drops down the list. 0.47 = usual units sold per cart add (see P6c).
with sales as (
    select
        p.item_name,
        p.department,
        i.order_date,
        i.quantity,
        i.item_revenue_in_usd                                             as revenue_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line
      and p.department not in ('Gift Cards', 'Other')
),

sold_out as (
    -- days inside the peak on which the product looked sold out
    select
        item_name,
        min(first_day)                                                    as first_sold_out_day,
        sum(date_diff(least(last_day_out, date '2020-12-20'), first_day, day) + 1)  as peak_days_out,
        sum(cart_adds_in_peak)                                            as cart_adds_while_out
    from ga4_dataset.fct_sold_out_periods
    where first_day <= '2020-12-20'
    group by item_name
),

before as (
    select
        item_name,
        sum(quantity) / 3                                                 as normal_week,
        sum(revenue_usd) / sum(quantity)                                  as avg_price,
        row_number() over (order by sum(revenue_usd) desc, item_name)     as rank_before
    from sales
    where order_date between '2020-11-02' and '2020-11-22'
    group by item_name
)

select
    case when b.rank_before <= 40 then '1 Top 40' when b.rank_before <= 100 then '2 Next 60' else '3 The rest' end as rank_before_peak,
    count(*)                                                              as products,
    countif(s.item_name is not null)                                      as looked_sold_out,
    round(100 * countif(s.item_name is not null) / count(*), 1)           as pct_sold_out,
    sum(s.peak_days_out)                                                  as total_peak_days_out,
    round(sum(s.cart_adds_while_out * 0.47 * b.avg_price))                as missed_revenue_upper_usd,
    string_agg(if(s.item_name is not null, s.item_name, null), '; ' order by b.rank_before limit 8)  as examples
from before as b
left join sold_out as s
    on b.item_name = s.item_name
group by rank_before_peak
order by rank_before_peak;

-- name: P7d_the_protect_list
-- question: Which products are on the list, how much did they sell, and did they run out?
with sales as (
    select
        p.item_name,
        p.department,
        i.order_date,
        i.quantity,
        i.item_revenue_in_usd                                             as revenue_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line
      and p.department not in ('Gift Cards', 'Other')
),

peak as (
    select
        item_name,
        any_value(department)                                             as department,
        sum(quantity)                                                     as units,
        sum(revenue_usd)                                                  as revenue_usd
    from sales
    where order_date between '2020-11-23' and '2020-12-20'
    group by item_name
),

ranked as (
    -- A: the products that bring the first 50% of peak revenue. B: up to 80%. C: the rest.
    select
        *,
        row_number() over (order by revenue_usd desc, item_name)          as revenue_rank,
        case
            when (sum(revenue_usd) over (order by revenue_usd desc, item_name) - revenue_usd) / sum(revenue_usd) over () < 0.5 then 'A'
            when (sum(revenue_usd) over (order by revenue_usd desc, item_name) - revenue_usd) / sum(revenue_usd) over () < 0.8 then 'B'
            else 'C'
        end                                                               as tier
    from peak
),

sold_out as (
    -- days inside the peak on which the product looked sold out
    select
        item_name,
        min(first_day)                                                    as first_sold_out_day,
        sum(date_diff(least(last_day_out, date '2020-12-20'), first_day, day) + 1)  as peak_days_out,
        sum(cart_adds_in_peak)                                            as cart_adds_while_out
    from ga4_dataset.fct_sold_out_periods
    where first_day <= '2020-12-20'
    group by item_name
),

before as (
    select item_name, sum(quantity) / 3 as normal_week, sum(revenue_usd) as before_usd
    from sales
    where order_date between '2020-11-02' and '2020-11-22'
    group by item_name
),

before_ranked as (
    select *, row_number() over (order by before_usd desc, item_name) as rank_before
    from before
),

weekly as (
    select item_name, max(units) as busiest_week
    from (
        select item_name, date_trunc(order_date, week(monday)) as week_start, sum(quantity) as units
        from sales
        where order_date between '2020-11-23' and '2020-12-20'
        group by item_name, week_start
    )
    group by item_name
)

select
    r.revenue_rank,
    r.item_name,
    r.department,
    round(r.revenue_usd)                                                  as peak_revenue_usd,
    r.units                                                               as peak_units,
    round(coalesce(b.normal_week, 0), 1)                                  as normal_week_units,
    w.busiest_week                                                        as busiest_week_units,
    b.rank_before                                                         as revenue_rank_before_peak,
    s.first_sold_out_day,
    s.peak_days_out
from ranked as r
left join before_ranked as b on r.item_name = b.item_name
left join weekly as w on r.item_name = w.item_name
left join sold_out as s on r.item_name = s.item_name
where r.tier = 'A'
order by r.revenue_rank;

-- name: P7e_how_uneven_are_sales
-- question: How much do weekly sales swing for one product, compared with a whole tier?
with sales as (
    select
        p.item_name,
        p.department,
        i.order_date,
        i.quantity,
        i.item_revenue_in_usd                                             as revenue_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line
      and p.department not in ('Gift Cards', 'Other')
),

peak as (
    select
        item_name,
        any_value(department)                                             as department,
        sum(quantity)                                                     as units,
        sum(revenue_usd)                                                  as revenue_usd
    from sales
    where order_date between '2020-11-23' and '2020-12-20'
    group by item_name
),

ranked as (
    -- A: the products that bring the first 50% of peak revenue. B: up to 80%. C: the rest.
    select
        *,
        row_number() over (order by revenue_usd desc, item_name)          as revenue_rank,
        case
            when (sum(revenue_usd) over (order by revenue_usd desc, item_name) - revenue_usd) / sum(revenue_usd) over () < 0.5 then 'A'
            when (sum(revenue_usd) over (order by revenue_usd desc, item_name) - revenue_usd) / sum(revenue_usd) over () < 0.8 then 'B'
            else 'C'
        end                                                               as tier
    from peak
),

weekly as (
    select r.tier, r.item_name, w as week_start, coalesce(sum(s.quantity), 0) as units
    from ranked as r
    cross join unnest(generate_date_array('2020-11-23', '2020-12-14', interval 7 day)) as w
    left join sales as s
        on r.item_name = s.item_name and date_trunc(s.order_date, week(monday)) = w
    group by r.tier, r.item_name, w
),

per_product as (
    select tier, item_name, max(units) / avg(units) as busiest_vs_average
    from weekly
    group by tier, item_name
),

per_tier as (
    select tier, max(units) / avg(units) as busiest_vs_average
    from (select tier, week_start, sum(units) as units from weekly group by tier, week_start)
    group by tier
)

select
    p.tier,
    round(approx_quantiles(p.busiest_vs_average, 100)[offset(50)], 2)     as typical_product_busiest_vs_average,
    round(approx_quantiles(p.busiest_vs_average, 100)[offset(80)], 2)     as product_at_80th_percentile,
    round(any_value(t.busiest_vs_average), 2)                             as whole_tier_busiest_vs_average
from per_product as p
join per_tier as t
    on p.tier = t.tier
group by p.tier
order by p.tier;
