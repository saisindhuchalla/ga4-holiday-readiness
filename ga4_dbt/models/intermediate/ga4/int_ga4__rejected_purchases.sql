-- Purchase events that cannot be treated as orders: no order ID anywhere, or no revenue.
-- Kept for traceability instead of being silently dropped.

select
    event_date,
    event_ts,
    user_pseudo_id,
    session_key,
    device_category,
    country,
    transaction_id is null                    as missing_order_id,
    coalesce(purchase_revenue_usd, 0) = 0     as missing_revenue
from {{ ref('stg_ga4__events') }}
where event_name = 'purchase'
  and (transaction_id is null or coalesce(purchase_revenue_usd, 0) = 0)
