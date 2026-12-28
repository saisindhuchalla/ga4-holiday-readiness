-- p4_free_shipping.sql
-- Problem: free shipping could win orders but lose money. What threshold is safe?
-- Period: 24 November to 25 January, because lost baskets can only be valued from 24 November.
-- Bulk baskets and orders (20+ units of one product) are left out: a few huge ones would make free shipping
-- look far better than it is.
-- Assumptions (not in the data): 40% margin, $7 shipping per order, and customers pay for shipping today.

-- name: P4a_basket_estimate_check
-- question: Can the estimated basket value be trusted? Compare it with real revenue on completed orders.
with prices as (
    select item_name, approx_quantiles(price_in_usd, 2)[offset(1)] as median_price
    from ga4_dataset.stg_ga4__items
    where event_name = 'purchase' and price_in_usd > 0
    group by item_name
),

baskets as (
    -- products in the last checkout event of each session, valued at the median selling price
    select
        concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))    as session_key,
        sum(i.quantity * p.median_price)                                  as basket_value,
        countif(p.median_price is null or i.quantity is null)             as unpriced_lines,
        max(i.quantity)                                                   as largest_line
    from ga4_dataset.stg_ga4__items as i
    left join prices as p
        on i.item_name = p.item_name
    where i.event_name = 'begin_checkout'
    group by session_key, i.event_ts
    qualify row_number() over (partition by session_key order by i.event_ts desc) = 1
),

checkouts as (
    -- clean checkouts from 24 November to 25 January, when checkout events list their products
    select f.*, if(b.unpriced_lines = 0, b.basket_value, null) as basket_value, b.largest_line >= 20 as is_bulk
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    left join baskets as b
        on f.session_key = b.session_key
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
      and f.session_date >= '2020-11-24'
),

later as (
    select user_pseudo_id, max(session_start_ts) as last_purchase_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
    group by user_pseudo_id
),

lost as (
    -- no purchase in this visit or a later one: the orders free shipping could add
    select c.session_key, c.basket_value
    from checkouts as c
    left join later as l
        on c.user_pseudo_id = l.user_pseudo_id
    where not c.has_purchase_event
      and coalesce(l.last_purchase_ts <= c.session_start_ts, true)
      and not coalesce(c.is_bulk, false)
),

orders as (
    select o.order_key, o.revenue_usd
    from ga4_dataset.fct_orders as o
    where o.order_date between '2020-11-24' and '2021-01-25'
      and not o.has_bulk_line
)

select
    count(*)                                                              as orders_compared,
    round(approx_quantiles(c.basket_value, 2)[offset(1)], 2)              as median_estimate,
    round(approx_quantiles(c.revenue_usd, 2)[offset(1)], 2)               as median_actual,
    round(sum(c.basket_value) / sum(c.revenue_usd), 2)                    as total_estimate_vs_actual,
    round(corr(c.basket_value, c.revenue_usd), 2)                         as correlation
from checkouts as c
where c.orders = 1 and c.basket_value is not null and not c.is_bulk;

-- name: P4b_break_even
-- question: At each threshold, what share of the lost baskets that qualify must be won back to break even?
with prices as (
    select item_name, approx_quantiles(price_in_usd, 2)[offset(1)] as median_price
    from ga4_dataset.stg_ga4__items
    where event_name = 'purchase' and price_in_usd > 0
    group by item_name
),

baskets as (
    -- products in the last checkout event of each session, valued at the median selling price
    select
        concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))    as session_key,
        sum(i.quantity * p.median_price)                                  as basket_value,
        countif(p.median_price is null or i.quantity is null)             as unpriced_lines,
        max(i.quantity)                                                   as largest_line
    from ga4_dataset.stg_ga4__items as i
    left join prices as p
        on i.item_name = p.item_name
    where i.event_name = 'begin_checkout'
    group by session_key, i.event_ts
    qualify row_number() over (partition by session_key order by i.event_ts desc) = 1
),

checkouts as (
    -- clean checkouts from 24 November to 25 January, when checkout events list their products
    select f.*, if(b.unpriced_lines = 0, b.basket_value, null) as basket_value, b.largest_line >= 20 as is_bulk
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    left join baskets as b
        on f.session_key = b.session_key
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
      and f.session_date >= '2020-11-24'
),

later as (
    select user_pseudo_id, max(session_start_ts) as last_purchase_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
    group by user_pseudo_id
),

lost as (
    -- no purchase in this visit or a later one: the orders free shipping could add
    select c.session_key, c.basket_value
    from checkouts as c
    left join later as l
        on c.user_pseudo_id = l.user_pseudo_id
    where not c.has_purchase_event
      and coalesce(l.last_purchase_ts <= c.session_start_ts, true)
      and not coalesce(c.is_bulk, false)
),

orders as (
    select o.order_key, o.revenue_usd
    from ga4_dataset.fct_orders as o
    where o.order_date between '2020-11-24' and '2021-01-25'
      and not o.has_bulk_line
),

thresholds as (select threshold from unnest([0, 25, 50, 75, 100, 150]) as threshold),

cost as (
    select t.threshold, countif(o.revenue_usd >= t.threshold) as orders_already_qualifying, count(*) as all_orders
    from thresholds as t cross join orders as o
    group by t.threshold
),

pool as (
    select
        t.threshold,
        -- scale up for lost sessions whose basket could not be valued
        countif(l.basket_value >= t.threshold) * count(*) / countif(l.basket_value is not null)  as lost_qualifying,
        avg(if(l.basket_value >= t.threshold, l.basket_value, null))      as avg_basket
    from thresholds as t cross join lost as l
    group by t.threshold
)

select
    c.threshold                                                           as threshold_usd,
    c.orders_already_qualifying,
    round(100 * c.orders_already_qualifying / c.all_orders, 1)            as pct_of_orders,
    c.orders_already_qualifying * 7                                       as cost_on_existing_orders_usd,
    round(p.lost_qualifying)                                              as lost_baskets_that_qualify,
    round(p.avg_basket, 2)                                                as avg_lost_basket_usd,
    round(0.40 * p.avg_basket - 7, 2)                                     as profit_per_order_won_usd,
    round(c.orders_already_qualifying * 7 / (0.40 * p.avg_basket - 7))    as orders_needed,
    round(100 * c.orders_already_qualifying * 7 / (0.40 * p.avg_basket - 7) / p.lost_qualifying, 1) as win_back_needed_pct
from cost as c
join pool as p
    on c.threshold = p.threshold
order by c.threshold;

-- name: P4c_result_at_5_10_15_pct
-- question: What would the store gain or lose if 5%, 10% or 15% of qualifying lost baskets were won back?
with prices as (
    select item_name, approx_quantiles(price_in_usd, 2)[offset(1)] as median_price
    from ga4_dataset.stg_ga4__items
    where event_name = 'purchase' and price_in_usd > 0
    group by item_name
),

baskets as (
    -- products in the last checkout event of each session, valued at the median selling price
    select
        concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))    as session_key,
        sum(i.quantity * p.median_price)                                  as basket_value,
        countif(p.median_price is null or i.quantity is null)             as unpriced_lines,
        max(i.quantity)                                                   as largest_line
    from ga4_dataset.stg_ga4__items as i
    left join prices as p
        on i.item_name = p.item_name
    where i.event_name = 'begin_checkout'
    group by session_key, i.event_ts
    qualify row_number() over (partition by session_key order by i.event_ts desc) = 1
),

checkouts as (
    -- clean checkouts from 24 November to 25 January, when checkout events list their products
    select f.*, if(b.unpriced_lines = 0, b.basket_value, null) as basket_value, b.largest_line >= 20 as is_bulk
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    left join baskets as b
        on f.session_key = b.session_key
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
      and f.session_date >= '2020-11-24'
),

later as (
    select user_pseudo_id, max(session_start_ts) as last_purchase_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
    group by user_pseudo_id
),

lost as (
    -- no purchase in this visit or a later one: the orders free shipping could add
    select c.session_key, c.basket_value
    from checkouts as c
    left join later as l
        on c.user_pseudo_id = l.user_pseudo_id
    where not c.has_purchase_event
      and coalesce(l.last_purchase_ts <= c.session_start_ts, true)
      and not coalesce(c.is_bulk, false)
),

orders as (
    select o.order_key, o.revenue_usd
    from ga4_dataset.fct_orders as o
    where o.order_date between '2020-11-24' and '2021-01-25'
      and not o.has_bulk_line
),

thresholds as (select threshold from unnest([0, 25, 50, 75, 100, 150]) as threshold),

cost as (
    select t.threshold, 7 * countif(o.revenue_usd >= t.threshold) as cost_usd
    from thresholds as t cross join orders as o
    group by t.threshold
),

pool as (
    select
        t.threshold,
        countif(l.basket_value >= t.threshold) * count(*) / countif(l.basket_value is not null)  as lost_qualifying,
        avg(if(l.basket_value >= t.threshold, l.basket_value, null))      as avg_basket
    from thresholds as t cross join lost as l
    group by t.threshold
)

select
    c.threshold                                                           as threshold_usd,
    round(0.05 * p.lost_qualifying * (0.40 * p.avg_basket - 7) - c.cost_usd)  as profit_at_5_pct,
    round(0.10 * p.lost_qualifying * (0.40 * p.avg_basket - 7) - c.cost_usd)  as profit_at_10_pct,
    round(0.15 * p.lost_qualifying * (0.40 * p.avg_basket - 7) - c.cost_usd)  as profit_at_15_pct
from cost as c
join pool as p
    on c.threshold = p.threshold
order by c.threshold;

-- name: P4d_topping_up
-- question: If shoppers just below a threshold add items to reach it, does that pay for their free shipping?
with prices as (
    select item_name, approx_quantiles(price_in_usd, 2)[offset(1)] as median_price
    from ga4_dataset.stg_ga4__items
    where event_name = 'purchase' and price_in_usd > 0
    group by item_name
),

baskets as (
    -- products in the last checkout event of each session, valued at the median selling price
    select
        concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))    as session_key,
        sum(i.quantity * p.median_price)                                  as basket_value,
        countif(p.median_price is null or i.quantity is null)             as unpriced_lines,
        max(i.quantity)                                                   as largest_line
    from ga4_dataset.stg_ga4__items as i
    left join prices as p
        on i.item_name = p.item_name
    where i.event_name = 'begin_checkout'
    group by session_key, i.event_ts
    qualify row_number() over (partition by session_key order by i.event_ts desc) = 1
),

checkouts as (
    -- clean checkouts from 24 November to 25 January, when checkout events list their products
    select f.*, if(b.unpriced_lines = 0, b.basket_value, null) as basket_value, b.largest_line >= 20 as is_bulk
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    left join baskets as b
        on f.session_key = b.session_key
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
      and f.session_date >= '2020-11-24'
),

later as (
    select user_pseudo_id, max(session_start_ts) as last_purchase_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
    group by user_pseudo_id
),

lost as (
    -- no purchase in this visit or a later one: the orders free shipping could add
    select c.session_key, c.basket_value
    from checkouts as c
    left join later as l
        on c.user_pseudo_id = l.user_pseudo_id
    where not c.has_purchase_event
      and coalesce(l.last_purchase_ts <= c.session_start_ts, true)
      and not coalesce(c.is_bulk, false)
),

orders as (
    select o.order_key, o.revenue_usd
    from ga4_dataset.fct_orders as o
    where o.order_date between '2020-11-24' and '2021-01-25'
      and not o.has_bulk_line
)

select
    threshold                                                             as threshold_usd,
    countif(o.revenue_usd between threshold - 25 and threshold - 0.01)    as orders_within_25_below,
    round(avg(if(o.revenue_usd between threshold - 25 and threshold - 0.01, threshold - o.revenue_usd, null)), 2) as avg_extra_spend_to_reach,
    round(avg(if(o.revenue_usd between threshold - 25 and threshold - 0.01, 0.40 * (threshold - o.revenue_usd) - 7, null)), 2) as profit_per_top_up_usd
from orders as o
cross join unnest([50, 75, 100, 150]) as threshold
group by threshold
order by threshold;

-- name: P4e_sensitivity
-- question: Do other margins or shipping costs change the answer? (win-back needed, in percent)
with prices as (
    select item_name, approx_quantiles(price_in_usd, 2)[offset(1)] as median_price
    from ga4_dataset.stg_ga4__items
    where event_name = 'purchase' and price_in_usd > 0
    group by item_name
),

baskets as (
    -- products in the last checkout event of each session, valued at the median selling price
    select
        concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))    as session_key,
        sum(i.quantity * p.median_price)                                  as basket_value,
        countif(p.median_price is null or i.quantity is null)             as unpriced_lines,
        max(i.quantity)                                                   as largest_line
    from ga4_dataset.stg_ga4__items as i
    left join prices as p
        on i.item_name = p.item_name
    where i.event_name = 'begin_checkout'
    group by session_key, i.event_ts
    qualify row_number() over (partition by session_key order by i.event_ts desc) = 1
),

checkouts as (
    -- clean checkouts from 24 November to 25 January, when checkout events list their products
    select f.*, if(b.unpriced_lines = 0, b.basket_value, null) as basket_value, b.largest_line >= 20 as is_bulk
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    left join baskets as b
        on f.session_key = b.session_key
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
      and f.session_date >= '2020-11-24'
),

later as (
    select user_pseudo_id, max(session_start_ts) as last_purchase_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
    group by user_pseudo_id
),

lost as (
    -- no purchase in this visit or a later one: the orders free shipping could add
    select c.session_key, c.basket_value
    from checkouts as c
    left join later as l
        on c.user_pseudo_id = l.user_pseudo_id
    where not c.has_purchase_event
      and coalesce(l.last_purchase_ts <= c.session_start_ts, true)
      and not coalesce(c.is_bulk, false)
),

orders as (
    select o.order_key, o.revenue_usd
    from ga4_dataset.fct_orders as o
    where o.order_date between '2020-11-24' and '2021-01-25'
      and not o.has_bulk_line
),

grid as (
    select threshold, margin, shipping
    from unnest([50, 75, 100, 150]) as threshold
    cross join unnest([0.30, 0.40, 0.50, 0.60]) as margin
    cross join unnest([5, 7, 10]) as shipping
),

cost as (
    select threshold, countif(o.revenue_usd >= threshold) as qualifying
    from unnest([50, 75, 100, 150]) as threshold cross join orders as o
    group by threshold
),

pool as (
    select
        threshold,
        countif(l.basket_value >= threshold) * count(*) / countif(l.basket_value is not null)  as lost_qualifying,
        avg(if(l.basket_value >= threshold, l.basket_value, null))        as avg_basket
    from unnest([50, 75, 100, 150]) as threshold cross join lost as l
    group by threshold
)

select
    concat(cast(round(100 * g.margin) as string), '% margin, $', cast(g.shipping as string), ' shipping')  as assumption,
    round(100 * max(if(g.threshold = 50,  c.qualifying * g.shipping / (g.margin * p.avg_basket - g.shipping) / p.lost_qualifying, null)))  as need_at_50,
    round(100 * max(if(g.threshold = 75,  c.qualifying * g.shipping / (g.margin * p.avg_basket - g.shipping) / p.lost_qualifying, null)))  as need_at_75,
    round(100 * max(if(g.threshold = 100, c.qualifying * g.shipping / (g.margin * p.avg_basket - g.shipping) / p.lost_qualifying, null)))  as need_at_100,
    round(100 * max(if(g.threshold = 150, c.qualifying * g.shipping / (g.margin * p.avg_basket - g.shipping) / p.lost_qualifying, null)))  as need_at_150
from grid as g
join cost as c on g.threshold = c.threshold
join pool as p on g.threshold = p.threshold
group by g.margin, g.shipping, assumption
order by g.margin, g.shipping;
