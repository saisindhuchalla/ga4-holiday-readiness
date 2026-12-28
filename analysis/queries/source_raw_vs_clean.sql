-- source_raw_vs_clean.sql
-- The main question from P1 to P7, answered twice: once on Google's raw public dataset with no cleaning,
-- and once on the clean dbt tables. Same definitions and dates, so any gap comes from the cleaning.
-- Both cover every shopper in the dataset. The clean tables are not a sample of the raw data.

-- name: SRC1_totals
-- question: Do the clean tables hold the same data as the raw dataset?
with raw_events as (
    select
        event_name,
        user_pseudo_id,
        concat(user_pseudo_id, '-', cast((select value.int_value from unnest(event_params) where key = 'ga_session_id') as string)) as session_key,
        ecommerce.purchase_revenue_in_usd as revenue
    from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
),
r as (
    select count(*) as events, count(distinct user_pseudo_id) as users, count(distinct session_key) as sessions,
           countif(event_name = 'purchase') as orders, sum(if(event_name = 'purchase', revenue, 0)) as revenue
    from raw_events
)
select 1 as n, 'Events' as total, r.events as raw_dataset, (select count(*) from ga4_dataset.stg_ga4__events) as clean_tables from r
union all select 2, 'Users', r.users, (select count(distinct user_pseudo_id) from ga4_dataset.fct_sessions) from r
union all select 3, 'Sessions', r.sessions, (select count(*) from ga4_dataset.fct_sessions) from r
union all select 4, 'Orders (raw: purchase events)', r.orders, (select count(*) from ga4_dataset.fct_orders) from r
union all select 5, 'Revenue, USD', round(r.revenue), (select round(sum(revenue_usd)) from ga4_dataset.fct_orders) from r
order by n;

-- name: SRC2_checkout_answers
-- question: Do the checkout answers (P1 to P3) change on raw data?
with raw_events as (
    select
        event_name,
        event_timestamp as ts,
        concat(user_pseudo_id, '-', cast((select value.int_value from unnest(event_params) where key = 'ga_session_id') as string)) as session_key,
        (select value.int_value from unnest(event_params) where key = 'ga_session_number') as session_number,
        (select value.string_value from unnest(event_params) where key = 'page_location') as page
    from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
),
raw_sessions as (
    select
        session_key,
        max(session_number) = 1                                           as first_time,
        logical_or(event_name = 'add_payment_info')                       as paid,
        logical_or(event_name = 'purchase')                               as bought,
        min(if(event_name = 'begin_checkout', ts, null))                  as checkout_ts,
        min(if(event_name = 'page_view' and page like '%/registersuccess%', ts, null)) as created_ts,
        min(if(event_name = 'page_view' and page like '%/signin%', ts, null))          as sign_in_ts
    from raw_events
    group by session_key
    having checkout_ts is not null
),
clean_pages as (
    select
        session_key,
        min(if(event_name = 'begin_checkout', event_ts, null))            as checkout_ts,
        min(if(event_name = 'page_view' and page_location like '%/registersuccess%', event_ts, null)) as created_ts,
        min(if(event_name = 'page_view' and page_location like '%/signin%', event_ts, null))          as sign_in_ts
    from ga4_dataset.stg_ga4__events
    group by session_key
),
both_sets as (
    select 'raw' as src, first_time, paid, bought,
           coalesce(created_ts <= checkout_ts, false) as created, coalesce(sign_in_ts <= checkout_ts, false) as signed
    from raw_sessions
    union all
    select 'clean', f.is_first_session, f.reached_add_payment_info, f.has_purchase_event,
           coalesce(p.created_ts <= p.checkout_ts, false), coalesce(p.sign_in_ts <= p.checkout_ts, false)
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d on f.session_date = d.date_day
    join clean_pages as p on f.session_key = p.session_key
    where f.reached_begin_checkout and not f.is_automated and d.has_complete_orders
),
answers as (
    select src, [
        struct(1 as n, 'P1 Checkouts that reach payment, %' as answer, round(100 * countif(paid) / count(*), 1) as v),
        (2, 'P1 Checkouts lost before payment', countif(not paid and not bought)),
        (3, 'P2 First-time shoppers reaching payment, %', round(100 * countif(first_time and paid) / countif(first_time), 1)),
        (4, 'P2 Returning shoppers reaching payment, %', round(100 * countif(not first_time and paid) / countif(not first_time), 1)),
        (5, 'P2 First-time, sign-in page only, reaching payment, %', round(100 * countif(first_time and signed and not created and paid) / countif(first_time and signed and not created), 1)),
        (6, 'P2 First-time, created an account, reaching payment, %', round(100 * countif(first_time and created and paid) / countif(first_time and created), 1)),
        (7, 'P3 Payment sessions with no purchase, %', round(100 * countif(paid and not bought) / countif(paid), 1))
    ] as items
    from both_sets
    group by src
)
select i.n, i.answer, max(if(src = 'raw', i.v, null)) as raw_dataset, max(if(src = 'clean', i.v, null)) as clean_tables
from answers, unnest(items) as i
group by i.n, i.answer
order by i.n;

-- name: SRC3_order_and_stock_answers
-- question: Do the order and stock answers (P4 to P7) change on raw data?
with raw_orders as (
    select parse_date('%Y%m%d', event_date) as d, coalesce(ecommerce.purchase_revenue_in_usd, 0) as revenue
    from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
    where event_name = 'purchase'
),
raw_items as (
    select parse_date('%Y%m%d', e.event_date) as d, e.event_name, i.item_name, i.quantity, i.item_revenue_in_usd as revenue
    from `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*` as e, unnest(e.items) as i
    where e.event_name in ('purchase', 'add_to_cart')
),
lines as (
    select 'raw' as src, d, item_name, quantity, revenue from raw_items where event_name = 'purchase'
    union all
    select 'clean', i.order_date, p.item_name, i.quantity, i.item_revenue_in_usd
    from ga4_dataset.fct_order_items as i
    join ga4_dataset.dim_products as p on i.item_id = p.item_id
    where not i.is_bulk_line and p.department != 'Gift Cards'
),
orders as (
    select 'raw' as src, d, revenue from raw_orders
    union all
    select 'clean', order_date, revenue_usd from ga4_dataset.fct_orders where not has_bulk_line
),
ranked as (
    select src, sum(revenue) over (partition by src order by revenue desc, item_name) - revenue as before_this,
           sum(revenue) over (partition by src) as total
    from (select src, item_name, sum(revenue) as revenue from lines
          where d between '2020-11-23' and '2020-12-20' group by src, item_name)
),
answers as (
    select 1 as n, 'P4 Orders of $100 or more, %' as answer, src, round(100 * countif(revenue >= 100) / count(*), 1) as v
    from orders where d between '2020-11-24' and '2021-01-25' group by src
    union all
    select 2, 'P5 Average peak week against a normal week, times', src,
           round((sum(if(d between '2020-11-23' and '2020-12-20', quantity, 0)) / 4) / (sum(if(d between '2020-11-02' and '2020-11-22', quantity, 0)) / 3), 2)
    from lines group by src
    union all
    select 3, 'P5 Units sold in the four peak weeks', src, sum(if(d between '2020-11-23' and '2020-12-20', quantity, 0)) from lines group by src
    union all
    select 4, 'P6 Units in the week after the peak (21 December)', src, sum(if(d between '2020-12-21' and '2020-12-27', quantity, 0)) from lines group by src
    union all
    select 5, 'P7 Products bringing 80% of peak revenue', src, countif(before_this < 0.8 * total) from ranked group by src
    union all
    select 6, 'P6 Cart adds counted', 'raw', count(*) from raw_items where event_name = 'add_to_cart'
    union all
    select 6, 'P6 Cart adds counted', 'clean', countif(is_cart_item) from ga4_dataset.stg_ga4__items
)
select n, answer, max(if(src = 'raw', v, null)) as raw_dataset, max(if(src = 'clean', v, null)) as clean_tables
from answers
group by n, answer
order by n;

-- name: SRC4_does_p2_depend_on_our_rule
-- question: Does the account finding (P2) survive a removal rule that ignores whether anyone paid?
-- Almost all flagged sessions viewed one product, the YouTube Twill Sandwich Cap. The third rule drops EVERY
-- session that viewed it, including those that paid, so it cannot favor either answer.
with first_checkout as (
    select session_key, min(event_ts) as checkout_ts
    from ga4_dataset.stg_ga4__events
    where event_name = 'begin_checkout'
    group by session_key
),
pages as (
    select
        e.session_key,
        countif(e.page_location like '%/registersuccess%' and e.event_ts <= c.checkout_ts and e.event_name = 'page_view') > 0 as created,
        countif(e.page_location like '%/signin%' and e.event_ts <= c.checkout_ts and e.event_name = 'page_view') > 0           as signed,
        countif(regexp_contains(lower(e.page_location), 'youtube.{1,3}twill.{1,3}(sandwich.{1,3})?cap')) > 0                  as saw_cap
    from ga4_dataset.stg_ga4__events as e
    join first_checkout as c on e.session_key = c.session_key
    group by e.session_key
),
s as (
    select p.*, f.is_automated, f.reached_add_payment_info as paid
    from pages as p
    join ga4_dataset.fct_sessions as f on p.session_key = f.session_key
    join ga4_dataset.dim_date as d on f.session_date = d.date_day
    where f.is_first_session and d.has_complete_orders
),
rules as (
    select '1 Remove nothing' as rule, * from s
    union all select '2 Our rule: repeated page routes', * from s where not is_automated
    union all select '3 Remove every session that saw the cap, paid or not', * from s where not saw_cap
)
select
    rule,
    countif(signed and not created)                                       as sign_in_only,
    round(100 * countif(signed and not created and paid) / countif(signed and not created), 1) as sign_in_only_reach_payment_pct,
    countif(created)                                                      as created_account,
    round(100 * countif(created and paid) / countif(created), 1)          as created_account_reach_payment_pct
from rules
group by rule
order by rule;
