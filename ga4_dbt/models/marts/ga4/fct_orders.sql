-- One row per valid order. user_order_number counts a user's orders in time order
-- (1 = first order seen), which supports repeat-purchase analysis.
select
    o.order_key,
    o.transaction_id,
    o.session_key,
    o.user_pseudo_id,
    o.event_date                                                                 as order_date,
    o.order_ts,
    s.session_channel                                                            as channel,
    {{ ga4_key(['s.device_category', 's.operating_system', 's.browser']) }}      as device_key,
    {{ ga4_key(['s.country', 's.region', 's.city']) }}                           as geo_key,
    row_number() over (partition by o.user_pseudo_id order by o.order_ts)        as user_order_number,
    o.ga_session_number,
    o.revenue_usd,
    o.tax_usd,
    o.shipping_usd,
    o.refund_usd,
    o.total_item_quantity,
    o.unique_items,
    coalesce(b.has_bulk_line, false)                                             as has_bulk_line,
    o.payment_type,
    o.shipping_tier,
    o.coupon,
    o.n_events_collapsed
from {{ ref('int_ga4__orders') }} as o
join {{ ref('int_ga4__sessions') }} as s
    on o.session_key = s.session_key
left join (
    select order_key, logical_or(is_bulk_line) as has_bulk_line
    from {{ ref('fct_order_items') }}
    group by order_key
) as b
    on o.order_key = b.order_key
