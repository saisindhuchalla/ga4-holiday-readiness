-- p1_checkout_loss.sql
-- Problem: the store cannot trust its own checkout numbers. How big is the real loss?
-- "Clean" means: no automated-looking sessions, and only days with complete orders (to 25 January).

-- name: P1a_funnel_raw_vs_clean
-- question: How many sessions reach each checkout step, before and after cleaning?
with s as (
    select f.*, not f.is_automated and d.has_complete_orders as is_clean
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
),

steps as (
    select 1 as step_no, 'Began checkout' as step, count(*) as raw_sessions, countif(is_clean) as clean_sessions from s
    union all
    select 2, 'Reached payment', countif(reached_add_payment_info), countif(is_clean and reached_add_payment_info) from s
    union all
    select 3, 'Placed a valid order', countif(has_order), countif(is_clean and has_order) from s
)

select
    step_no,
    step,
    raw_sessions,
    round(100 * raw_sessions / first_value(raw_sessions) over (order by step_no), 1)       as raw_pct_of_checkouts,
    clean_sessions,
    round(100 * clean_sessions / first_value(clean_sessions) over (order by step_no), 1)   as clean_pct_of_checkouts
from steps
order by step_no;

-- name: P1b_where_checkouts_end
-- question: What happened to every checkout session, and how much of the apparent loss is not real shoppers leaving?
select
    case
        when f.has_order                         then '1 Ordered'
        when f.is_automated                      then '2 Not real: looks automated'
        when f.has_purchase_event                then '3 Not lost: bought, but the order record is broken'
        when not d.has_complete_orders           then '4 Unknown: orders were not recorded properly (from 26 Jan)'
        when not f.reached_add_payment_info      then '5 Real loss: left before payment'
        else                                          '6 Real loss: reached payment, no purchase'
    end                                                                   as outcome,
    count(*)                                                              as sessions,
    round(100 * count(*) / sum(count(*)) over (), 1)                      as pct_of_checkouts
from ga4_dataset.fct_sessions as f
join ga4_dataset.dim_date as d
    on f.session_date = d.date_day
where f.reached_begin_checkout
group by outcome
order by outcome;

-- name: P1c_did_lost_shoppers_return
-- question: Of the shoppers really lost at each step, how many bought in a later visit?
with lost as (
    select
        f.user_pseudo_id,
        f.session_start_ts,
        if(f.reached_add_payment_info, 'Reached payment, no purchase', 'Left before payment') as lost_at
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and not f.is_automated
      and not f.has_purchase_event
      and d.has_complete_orders
),

purchases as (
    select user_pseudo_id, max(session_start_ts) as last_purchase_ts
    from ga4_dataset.fct_sessions
    where has_purchase_event
    group by user_pseudo_id
)

select
    l.lost_at,
    count(*)                                                              as lost_sessions,
    count(distinct l.user_pseudo_id)                                      as shoppers,
    countif(p.last_purchase_ts > l.session_start_ts)                      as sessions_followed_by_purchase,
    round(100 * countif(p.last_purchase_ts > l.session_start_ts) / count(*), 1)  as pct_recovered_later,
    countif(coalesce(p.last_purchase_ts <= l.session_start_ts, true))     as lost_for_good
from lost as l
left join purchases as p
    on l.user_pseudo_id = p.user_pseudo_id
group by l.lost_at
order by l.lost_at;

-- name: P1d_weekly_payment_rate
-- question: Did checkout really improve over the season, or did the automated sessions stop?
select
    date_trunc(session_date, week(monday))                                as week_start,
    count(*)                                                              as checkout_sessions,
    countif(is_automated)                                                 as automated_sessions,
    round(100 * countif(reached_add_payment_info) / count(*), 1)          as raw_reach_payment_pct,
    round(100 * countif(reached_add_payment_info and not is_automated)
              / nullif(countif(not is_automated), 0), 1)                  as clean_reach_payment_pct
from ga4_dataset.fct_sessions
where reached_begin_checkout
group by week_start
order by week_start;

-- name: P1e_would_alerts_have_caught_it
-- question: If three simple daily alerts had been running, when would each have fired?
with daily as (
    select
        event_date,
        countif(event_name = 'view_item')                                 as views,
        countif(event_name = 'add_to_cart')                               as carts,
        countif(event_name = 'purchase')                                  as purchases,
        countif(event_name = 'purchase'
                and (transaction_id is null or coalesce(purchase_revenue_usd, 0) = 0)) as broken_purchases
    from ga4_dataset.stg_ga4__events
    group by event_date
),

bots as (
    select session_date, countif(is_automated) as automated, count(*) as checkouts
    from ga4_dataset.fct_sessions
    where reached_begin_checkout
    group by session_date
),

alerts as (
    select event_date, 'Cart: fewer than 5 cart adds per 100 product views' as alert, carts < 0.05 * views as fired from daily
    union all
    select event_date, 'Orders: over 30% of purchases have no order ID or revenue', broken_purchases > 0.30 * purchases from daily
    union all
    select session_date, 'Traffic: over 10% of checkouts look automated', automated > 0.10 * checkouts from bots
)

select
    alert,
    countif(fired)                                                        as days_fired,
    min(if(fired, event_date, null))                                      as first_day,
    max(if(fired, event_date, null))                                      as last_day,
    string_agg(if(fired and event_date between '2020-12-16' and '2021-01-25', cast(event_date as string), null), ', ' order by event_date) as fired_in_quiet_period
from alerts
group by alert
order by alert;
