-- p2_first_time_shoppers.sql
-- Problem: first-time shoppers give up before payment more often than returning ones. What should change for them?
-- Uses clean checkouts only: no automated-looking sessions, and days with complete orders (to 25 January).

-- name: P2a_gap_everywhere
-- question: Is the first-time gap the same on every device and in every main country?
with checkouts as (
    select f.*
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
)

select
    grouping_name,
    segment,
    countif(is_first_session)                                                                     as first_time_checkouts,
    round(100 * countif(is_first_session and reached_add_payment_info) / countif(is_first_session), 1)          as first_time_pct,
    round(100 * countif(not is_first_session and reached_add_payment_info) / countif(not is_first_session), 1)  as returning_pct
from (
    select 'All' as grouping_name, 'All shoppers' as segment, is_first_session, reached_add_payment_info from checkouts
    union all
    select 'Device', dv.device_category, c.is_first_session, c.reached_add_payment_info
    from checkouts as c join ga4_dataset.dim_device as dv on c.device_key = dv.device_key
    union all
    select 'Country', if(g.country in ('United States', 'India', 'Canada'), g.country, 'All other countries'),
           c.is_first_session, c.reached_add_payment_info
    from checkouts as c join ga4_dataset.dim_geo as g on c.geo_key = g.geo_key
)
group by grouping_name, segment
order by grouping_name, first_time_checkouts desc;

-- name: P2b_account_step
-- question: Does creating an account before checkout go with giving up?
with checkouts as (
    select f.*
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
),

checkout_start as (
    select session_key, min(event_ts) as checkout_ts
    from ga4_dataset.stg_ga4__events
    where event_name = 'begin_checkout'
    group by session_key
),

account as (
    -- which account pages were seen before checkout began
    select
        e.session_key,
        case
            when countif(e.page_location like '%/registersuccess%') > 0 then '3 Created an account'
            when countif(e.page_location like '%/signin%') > 0          then '2 Saw the sign-in page only'
            else                                                             '1 Neither'
        end as account_step
    from ga4_dataset.stg_ga4__events as e
    join checkout_start as s
        on e.session_key = s.session_key and e.event_ts <= s.checkout_ts
    where e.event_name = 'page_view'
    group by e.session_key
)

select
    if(c.is_first_session, 'First-time', 'Returning')                                             as shopper,
    coalesce(a.account_step, '1 Neither')                                                         as account_step,
    count(*)                                                                                      as checkouts,
    round(100 * count(*) / sum(count(*)) over (partition by c.is_first_session), 1)               as pct_of_shopper_type,
    round(100 * countif(c.reached_add_payment_info) / count(*), 1)                                as reach_payment_pct,
    round(100 * countif(c.has_purchase_event) / count(*), 1)                                      as purchase_pct
from checkouts as c
left join account as a
    on c.session_key = a.session_key
group by c.is_first_session, shopper, account_step
order by shopper, account_step;

-- name: P2c_how_much_does_it_explain
-- question: How much of the gap would remain if first-time shoppers created accounts only as often as returning ones?
with checkouts as (
    select f.*
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
),

checkout_start as (
    select session_key, min(event_ts) as checkout_ts
    from ga4_dataset.stg_ga4__events
    where event_name = 'begin_checkout'
    group by session_key
),

account as (
    -- which account pages were seen before checkout began
    select
        e.session_key,
        case
            when countif(e.page_location like '%/registersuccess%') > 0 then '3 Created an account'
            when countif(e.page_location like '%/signin%') > 0          then '2 Saw the sign-in page only'
            else                                                             '1 Neither'
        end as account_step
    from ga4_dataset.stg_ga4__events as e
    join checkout_start as s
        on e.session_key = s.session_key and e.event_ts <= s.checkout_ts
    where e.event_name = 'page_view'
    group by e.session_key
),

rates as (
    select
        coalesce(a.account_step, '1 Neither')                                                     as account_step,
        countif(c.is_first_session)                                                               as new_n,
        countif(not c.is_first_session)                                                           as ret_n,
        countif(c.is_first_session and c.reached_add_payment_info)                                as new_paid,
        countif(not c.is_first_session and c.reached_add_payment_info)                            as ret_paid
    from checkouts as c
    left join account as a
        on c.session_key = a.session_key
    group by account_step
),

result as (
    select
        100 * sum(new_paid) / sum(new_n)                                                          as first_time_pct,
        100 * sum(ret_paid) / sum(ret_n)                                                          as returning_pct,
        100 * sum(safe_divide(new_paid, new_n) * ret_n) / sum(ret_n)                              as first_time_pct_if_same_mix
    from rates
)

select
    round(first_time_pct, 1)                                                                      as first_time_pct,
    round(returning_pct, 1)                                                                       as returning_pct,
    round(first_time_pct_if_same_mix, 1)                                                          as first_time_pct_if_same_mix,
    round(100 * (first_time_pct_if_same_mix - first_time_pct) / (returning_pct - first_time_pct), 0) as pct_of_gap_explained
from result;

-- name: P2d_what_lost_first_timers_do_next
-- question: What is the first page a lost first-time shopper opens after the information page?
with checkouts as (
    select f.*
    from ga4_dataset.fct_sessions as f
    join ga4_dataset.dim_date as d
        on f.session_date = d.date_day
    where f.reached_begin_checkout
      and not f.is_automated
      and d.has_complete_orders
),

checkout_start as (
    select session_key, min(event_ts) as checkout_ts
    from ga4_dataset.stg_ga4__events
    where event_name = 'begin_checkout'
    group by session_key
),

next_page as (
    select
        e.session_key,
        array_agg(regexp_extract(e.page_location, r'https?://[^/]+(/[^?#]*)') ignore nulls order by e.event_ts limit 1)[safe_offset(0)] as page
    from ga4_dataset.stg_ga4__events as e
    join checkout_start as s
        on e.session_key = s.session_key and e.event_ts > s.checkout_ts
    where e.event_name = 'page_view'
      and e.page_location not like '%yourinfo%'
    group by e.session_key
)

select
    case
        when n.page is null                                              then 'Nothing: the visit ends'
        when n.page like '%basket%'                                      then 'Back to the basket'
        when n.page like '%signin%' or n.page like '%register%'          then 'Sign-in or account page'
        when regexp_contains(n.page, 'polic|frequently|help|shipping')   then 'Help or policy page'
        else                                                                  'Home, products or other'
    end                                                                                           as next_step,
    count(*)                                                                                      as lost_sessions,
    round(100 * count(*) / sum(count(*)) over (), 1)                                              as pct
from checkouts as c
left join next_page as n
    on c.session_key = n.session_key
where c.is_first_session
  and not c.reached_add_payment_info
group by next_step
order by lost_sessions desc;

-- name: P2e_lost_at_sign_in
-- question: How many shoppers go from the basket to the sign-in page and never reach checkout?
with pages as (
    select
        session_key,
        min(if(page_location like '%/basket%', event_ts, null))                                   as basket_ts,
        max(if(page_location like '%/signin%', event_ts, null))                                   as last_sign_in_ts
    from ga4_dataset.stg_ga4__events
    where event_name = 'page_view'
    group by session_key
),

cap as (
    -- the product used by the automated sessions, to check they are not driving this result
    select distinct concat(user_pseudo_id, '-', cast(ga_session_id as string)) as session_key
    from ga4_dataset.stg_ga4__items
    where is_cart_item and item_name = 'YouTube Twill Sandwich Cap Black'
)

select
    if(f.is_first_session, 'First-time', 'Returning')                                             as shopper,
    count(*)                                                                                      as basket_then_sign_in,
    countif(not f.reached_begin_checkout)                                                         as never_reached_checkout,
    round(100 * countif(not f.reached_begin_checkout) / count(*), 1)                              as pct_lost,
    countif(not f.reached_begin_checkout and cap.session_key is not null)                         as lost_with_suspect_cap,
    round(100 * countif(not f.reached_begin_checkout and cap.session_key is null)
              / countif(cap.session_key is null), 1)                                              as pct_lost_without_cap
from pages as p
join ga4_dataset.fct_sessions as f
    on p.session_key = f.session_key
join ga4_dataset.dim_date as d
    on f.session_date = d.date_day
left join cap
    on p.session_key = cap.session_key
where p.last_sign_in_ts > p.basket_ts
  and not f.is_automated
  and d.has_complete_orders
group by shopper
order by shopper;
