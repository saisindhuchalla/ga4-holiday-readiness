-- p3_payment_step.sql
-- Problem: shoppers reach the payment step and still do not buy. Is it worth fixing first?
-- Clean sessions only: no automated-looking sessions, and days with complete orders (to 25 January).
-- "No purchase" means no purchase event at all, so broken order records are not counted as lost.

-- name: P3a_where_they_stop
-- question: How far did payment-step shoppers without a purchase get?
with payment as (
    -- clean sessions that began checkout and reached payment
    select f.*
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and f.reached_add_payment_info
      and not f.is_automated
      and d.has_complete_orders
),

pages as (
    select
        session_key,
        logical_or(page_location like '%/ordercompleted%')      as saw_confirmation,
        logical_or(page_location like '%/revieworder%')         as saw_review
    from ga4_dataset.stg_ga4__events
    where event_name = 'page_view'
    group by session_key
),

first_payment as (
    select session_key, min(event_ts) as payment_ts
    from ga4_dataset.stg_ga4__events
    where event_name = 'add_payment_info'
    group by session_key
),

went_back as (
    select distinct e.session_key
    from ga4_dataset.stg_ga4__events as e
    join first_payment as p
        on e.session_key = p.session_key and e.event_ts > p.payment_ts
    where e.event_name = 'page_view' and e.page_location like '%/basket%'
)

select
    case
        when g.saw_confirmation            then '1 Saw the order confirmation: probably bought, purchase not recorded'
        when g.saw_review                  then '2 Reached the review page, then stopped'
        when w.session_key is not null     then '3 Went back from payment to the basket'
        else                                    '4 Stopped at the payment page'
    end                                                                   as furthest_point,
    count(*)                                                              as sessions,
    round(100 * count(*) / sum(count(*)) over (), 1)                      as pct
from payment as p
left join pages as g on p.session_key = g.session_key
left join went_back as w on p.session_key = w.session_key
where not p.has_purchase_event
group by furthest_point
order by furthest_point;

-- name: P3b_is_it_a_technical_fault
-- question: Is the loss concentrated in one browser or country, as a technical fault would be?
with payment as (
    -- clean sessions that began checkout and reached payment
    select f.*
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and f.reached_add_payment_info
      and not f.is_automated
      and d.has_complete_orders
)

select
    grouping_name,
    segment,
    count(*)                                                              as payment_sessions,
    round(100 * countif(not has_purchase_event) / count(*), 1)            as no_purchase_pct
from (
    select 'All' as grouping_name, 'All' as segment, has_purchase_event from payment
    union all
    select 'Browser', concat(dv.browser, ' on ', dv.device_category), p.has_purchase_event
    from payment as p join ga4_dataset.dim_device as dv on p.device_key = dv.device_key
    union all
    select 'Country', g.country, p.has_purchase_event
    from payment as p join ga4_dataset.dim_geo as g on p.geo_key = g.geo_key
)
group by grouping_name, segment
having count(*) >= 100
order by grouping_name, payment_sessions desc;

-- name: P3c_loss_by_basket_value
-- question: Do smaller baskets give up more, and does that happen before payment or at payment?
-- Prices exist only on purchases, so basket value is ESTIMATED: units in the last checkout event x the
-- product's median selling price. Only from 24 November, when checkout events list their products.
with prices as (
    select item_name, approx_quantiles(price_in_usd, 2)[offset(1)] as median_price
    from ga4_dataset.stg_ga4__items
    where event_name = 'purchase' and price_in_usd > 0
    group by item_name
),

baskets as (
    select
        concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))    as session_key,
        i.event_ts,
        sum(i.quantity * p.median_price)                                  as basket_value,
        countif(p.median_price is null or i.quantity is null)             as unpriced_lines
    from ga4_dataset.stg_ga4__items as i
    left join prices as p
        on i.item_name = p.item_name
    where i.event_name = 'begin_checkout'
    group by session_key, i.event_ts
    qualify row_number() over (partition by session_key order by i.event_ts desc) = 1
)

select
    case
        when b.basket_value < 25  then '1 under $25'
        when b.basket_value < 50  then '2 $25-49'
        when b.basket_value < 75  then '3 $50-74'
        when b.basket_value < 100 then '4 $75-99'
        else                           '5 $100 and over'
    end                                                                   as estimated_basket,
    count(*)                                                              as checkouts,
    round(100 * countif(not f.reached_add_payment_info) / count(*), 1)    as lost_before_payment_pct,
    countif(f.reached_add_payment_info)                                   as payment_sessions,
    round(100 * countif(f.reached_add_payment_info and not f.has_purchase_event)
              / countif(f.reached_add_payment_info), 1)                   as lost_at_payment_pct
from ga4_dataset.fct_sessions as f
join ga4_dataset.dim_date as d
    on f.session_date = d.date_day
join baskets as b
    on f.session_key = b.session_key
where f.reached_begin_checkout
  and not f.is_automated
  and d.has_complete_orders
  and f.session_date >= '2020-11-24'
  and b.unpriced_lines = 0
group by estimated_basket
order by estimated_basket;

-- name: P3d_how_soon_do_they_return
-- question: Of the shoppers lost at payment, how many buy later, and how soon?
with payment as (
    -- clean sessions that began checkout and reached payment
    select f.*
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and f.reached_add_payment_info
      and not f.is_automated
      and d.has_complete_orders
),

purchases as (
    select user_pseudo_id, session_start_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
),

next_purchase as (
    select
        p.session_key,
        min(timestamp_diff(b.session_start_ts, p.session_start_ts, hour)) as hours_later
    from payment as p
    left join purchases as b
        on p.user_pseudo_id = b.user_pseudo_id and b.session_start_ts > p.session_start_ts
    where not p.has_purchase_event
    group by p.session_key
)

select
    count(*)                                                              as lost_sessions,
    countif(hours_later < 24)                                             as bought_within_a_day,
    countif(hours_later < 168)                                            as bought_within_a_week,
    countif(hours_later is not null)                                      as bought_later,
    round(100 * countif(hours_later is not null) / count(*), 1)           as bought_later_pct
from next_purchase;

-- name: P3e_which_leak_first
-- question: Which leak is worth more, if the same share of lost sessions were won back at each?
-- Orders gained per session won back = chance of then completing the purchase x share who would not have
-- come back and bought anyway. The 5% to 15% win-back range is an assumption.
with s as (
    select f.*, c.session_key is not null as saw_confirmation
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    left join (
        select distinct session_key from ga4_dataset.stg_ga4__events
        where event_name = 'page_view' and page_location like '%/ordercompleted%'
    ) as c
        on f.session_key = c.session_key
    where f.reached_begin_checkout and not f.is_automated and d.has_complete_orders
),

later as (
    select user_pseudo_id, max(session_start_ts) as last_purchase_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
    group by user_pseudo_id
),

leaks as (
    select
        if(s.reached_add_payment_info, 'At payment', 'Before payment')    as leak,
        count(*)                                                          as lost_sessions,
        countif(l.last_purchase_ts > s.session_start_ts) / count(*)       as buys_later_anyway
    from s
    left join later as l
        on s.user_pseudo_id = l.user_pseudo_id
    where not s.has_purchase_event and not s.saw_confirmation
    group by leak
),

rates as (
    select
        countif(reached_add_payment_info and has_purchase_event) / countif(reached_add_payment_info) as payment_to_purchase,
        (select sum(revenue_usd) / count(*) from ga4_dataset.fct_orders)  as avg_order_value
    from s
)

select
    leak,
    lost_sessions,
    round(100 * buys_later_anyway, 1)                                     as buys_later_anyway_pct,
    round(lost_sessions * 0.05 * (1 - buys_later_anyway) * if(leak = 'At payment', 1, payment_to_purchase))  as extra_orders_low,
    round(lost_sessions * 0.15 * (1 - buys_later_anyway) * if(leak = 'At payment', 1, payment_to_purchase))  as extra_orders_high,
    round(lost_sessions * 0.05 * (1 - buys_later_anyway) * if(leak = 'At payment', 1, payment_to_purchase) * avg_order_value)  as revenue_low_usd,
    round(lost_sessions * 0.15 * (1 - buys_later_anyway) * if(leak = 'At payment', 1, payment_to_purchase) * avg_order_value)  as revenue_high_usd
from leaks
cross join rates
order by leak desc;
