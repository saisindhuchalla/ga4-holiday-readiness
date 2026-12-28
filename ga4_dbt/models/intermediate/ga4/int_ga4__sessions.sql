-- One row per session (session_key = user_pseudo_id + ga_session_id).
-- Carries funnel-step flags, first-touch and session-level attribution, and order totals.

with events as (

    select * from {{ ref('stg_ga4__events') }}

),

session_events as (

    select
        session_key,
        any_value(user_pseudo_id)                                       as user_pseudo_id,
        any_value(ga_session_id)                                        as ga_session_id,
        max(ga_session_number)                                          as ga_session_number,
        min(event_date)                                                 as session_date,
        min(event_ts)                                                   as session_start_ts,
        max(event_ts)                                                   as session_end_ts,
        count(*)                                                        as event_count,
        countif(event_name = 'page_view')                               as page_views,
        sum(coalesce(engagement_time_msec, 0))                          as engagement_time_msec,
        max(coalesce(session_engaged, 0)) = 1                           as is_engaged_session,

        -- first non-null value in the session, by event time
        array_agg(device_category ignore nulls order by event_ts limit 1)[safe_offset(0)]   as device_category,
        array_agg(operating_system ignore nulls order by event_ts limit 1)[safe_offset(0)]  as operating_system,
        array_agg(browser ignore nulls order by event_ts limit 1)[safe_offset(0)]           as browser,
        array_agg(country ignore nulls order by event_ts limit 1)[safe_offset(0)]           as country,
        array_agg(region ignore nulls order by event_ts limit 1)[safe_offset(0)]            as region,
        array_agg(city ignore nulls order by event_ts limit 1)[safe_offset(0)]              as city,
        array_agg(ft_source ignore nulls order by event_ts limit 1)[safe_offset(0)]         as first_touch_source,
        array_agg(ft_medium ignore nulls order by event_ts limit 1)[safe_offset(0)]         as first_touch_medium,
        array_agg(ft_campaign ignore nulls order by event_ts limit 1)[safe_offset(0)]       as first_touch_campaign,
        array_agg(evt_source ignore nulls order by event_ts limit 1)[safe_offset(0)]        as session_source,
        array_agg(evt_medium ignore nulls order by event_ts limit 1)[safe_offset(0)]        as session_medium,
        array_agg(evt_campaign ignore nulls order by event_ts limit 1)[safe_offset(0)]      as session_campaign,
        array_agg(if(event_name = 'page_view', page_location, null) ignore nulls
                  order by event_ts limit 1)[safe_offset(0)]                                as landing_page,

        -- funnel step flags
        logical_or(event_name = 'view_item')                            as reached_view_item,
        logical_or(event_name = 'add_to_cart')                          as reached_add_to_cart,
        logical_or(event_name = 'begin_checkout')                       as reached_begin_checkout,
        logical_or(event_name = 'add_shipping_info')                    as reached_add_shipping_info,
        logical_or(event_name = 'add_payment_info')                     as reached_add_payment_info,
        logical_or(event_name = 'purchase')                             as has_purchase_event,
        logical_or(event_name = 'view_search_results')                  as used_site_search

    from events
    group by session_key

),

session_orders as (

    select
        session_key,
        count(*)            as orders,
        sum(revenue_usd)    as revenue_usd
    from {{ ref('int_ga4__orders') }}
    group by session_key

),

joined as (

    select
        s.*,
        timestamp_diff(s.session_end_ts, s.session_start_ts, second)    as session_duration_sec,
        s.ga_session_number = 1                                         as is_first_session,
        (s.session_source is null and s.session_medium is null)         as has_no_session_params,
        coalesce(o.orders, 0)                                           as orders,
        coalesce(o.revenue_usd, 0)                                      as revenue_usd,
        coalesce(o.orders, 0) > 0                                       as has_order,
        p.is_automated
    from session_events as s
    left join session_orders as o
        on s.session_key = o.session_key
    left join {{ ref('int_ga4__session_paths') }} as p
        on s.session_key = p.session_key

),

channels as (

    select
        j.*,
        {{ ga4_channel_group('j.first_touch_source', 'j.first_touch_medium') }}  as first_touch_channel,
        {{ ga4_channel_group('j.session_source', 'j.session_medium') }}          as channel_from_params
    from joined as j

)

-- Session channel rules (diagnosed in Stage 2C):
--   1. the session carries source / medium params          -> classify them
--   2. no params, and it is the user's first session        -> use first-touch (same by definition)
--   3. no params, returning user (99.8% also have no referrer) -> Direct, as GA4 does
select
    * except (channel_from_params),
    case
        when not has_no_session_params then channel_from_params
        when is_first_session          then first_touch_channel
        else 'Direct'
    end                                                             as session_channel,
    case
        when not has_no_session_params then 'session_params'
        when is_first_session          then 'first_touch_fallback'
        else 'inferred_direct'
    end                                                             as session_channel_method
from channels
