-- One row per product per order. Items come from the same purchase event that the order
-- was kept from (matched on event timestamp), so duplicate purchase fires are not double counted.
select
    concat(o.order_key, '|', cast(i.item_position as string))    as order_item_key,
    o.order_key,
    o.event_date                                                 as order_date,
    o.user_pseudo_id,
    o.session_key,
    i.item_id,
    i.item_position,
    i.item_variant,
    i.size_type,
    i.quantity,
    i.quantity >= {{ var('bulk_line_min_units') }}                as is_bulk_line,
    i.price_in_usd,
    i.item_revenue_in_usd,
    i.coupon
from {{ ref('stg_ga4__items') }} as i
join {{ ref('int_ga4__orders') }} as o
    on  o.transaction_id = i.transaction_id
    and o.session_key    = concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))
    and o.order_ts       = i.event_ts
where i.event_name = 'purchase'
