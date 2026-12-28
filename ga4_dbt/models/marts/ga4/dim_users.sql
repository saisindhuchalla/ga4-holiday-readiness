-- One row per user (user_pseudo_id) with lifetime totals inside the export window.
with sessions as (

    select * from {{ ref('int_ga4__sessions') }}

),

by_user as (

    select
        user_pseudo_id,
        min(session_date)                                                           as first_seen_date,
        max(session_date)                                                           as last_seen_date,
        count(*)                                                                    as sessions,
        sum(page_views)                                                             as page_views,
        sum(orders)                                                                 as orders,
        sum(revenue_usd)                                                            as lifetime_revenue_usd,
        array_agg(first_touch_channel order by session_start_ts limit 1)[offset(0)] as first_touch_channel,
        array_agg(device_category ignore nulls order by session_start_ts limit 1)[safe_offset(0)] as first_device_category,
        array_agg(country ignore nulls order by session_start_ts limit 1)[safe_offset(0)]         as first_country,
        min(if(has_order, session_date, null))                                      as first_order_date
    from sessions
    group by user_pseudo_id

)

select
    *,
    orders > 0                                          as is_purchaser,
    date_diff(first_order_date, first_seen_date, day)   as days_to_first_order
from by_user
