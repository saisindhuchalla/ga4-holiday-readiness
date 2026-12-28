-- One row per valid order.
-- Order key = transaction_id + session_key:
--   * repeats inside one session are the same order fired twice, so they collapse to the first event
--   * an order ID reused in a different session is a different order and is kept
-- Rejected purchases (no order ID or no revenue) are in int_ga4__rejected_purchases.

with purchases as (

    select * from {{ ref('stg_ga4__events') }}
    where event_name = 'purchase'
      and transaction_id is not null
      and purchase_revenue_usd > 0

),

ranked as (

    select
        concat(transaction_id, '|', session_key)                      as order_key,
        transaction_id,
        user_pseudo_id,
        session_key,
        ga_session_number,
        event_date,
        event_ts                                                      as order_ts,
        purchase_revenue_usd                                          as revenue_usd,
        tax_usd,
        shipping_usd,
        refund_usd,
        total_item_quantity,
        unique_items,
        payment_type,
        shipping_tier,
        coupon,
        device_category,
        country,
        count(*) over (partition by transaction_id, session_key)      as n_events_collapsed,
        row_number() over (partition by transaction_id, session_key
                           order by event_ts)                         as rn
    from purchases

)

select * except (rn)
from ranked
where rn = 1
