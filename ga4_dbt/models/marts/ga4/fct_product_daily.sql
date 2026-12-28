-- One row per product per day: browsing counts from item events, sales from fct_order_items.
-- Browsing counts leave out automated-looking sessions, because this table has no session to filter on.
--   add_to_carts : only the product actually added. Events that mark no product are not counted, and that
--                  share grows from mid-December, so compare products with each other, not weeks.
--   item_views   : times the product was LISTED in a view event (usually 12 per event), not true views.
with item_events as (

    select
        i.item_id,
        i.event_date,
        countif(i.event_name = 'view_item')       as item_views,
        countif(i.event_name = 'select_item')     as item_selects,
        countif(i.is_cart_item)                   as add_to_carts,
        countif(i.event_name = 'begin_checkout')  as checkout_starts
    from {{ ref('stg_ga4__items') }} as i
    left join {{ ref('int_ga4__session_paths') }} as p
        on p.session_key = concat(i.user_pseudo_id, '-', cast(i.ga_session_id as string))
    where i.item_id is not null
      and not coalesce(p.is_automated, false)
      and i.event_name in ('view_item', 'select_item', 'add_to_cart', 'begin_checkout')
    group by i.item_id, i.event_date

),

sales as (

    select
        item_id,
        order_date                              as event_date,
        count(distinct order_key)               as orders,
        sum(quantity)                           as units_sold,
        sum(item_revenue_in_usd)                as item_revenue_usd
    from {{ ref('fct_order_items') }}
    where item_id is not null
    group by item_id, order_date

)

select
    coalesce(e.item_id, s.item_id)              as item_id,
    coalesce(e.event_date, s.event_date)        as event_date,
    coalesce(e.item_views, 0)                   as item_views,
    coalesce(e.item_selects, 0)                 as item_selects,
    coalesce(e.add_to_carts, 0)                 as add_to_carts,
    coalesce(e.checkout_starts, 0)              as checkout_starts,
    coalesce(s.orders, 0)                       as orders,
    coalesce(s.units_sold, 0)                   as units_sold,
    coalesce(s.item_revenue_usd, 0)             as item_revenue_usd
from item_events as e
full outer join sales as s
    on  e.item_id    = s.item_id
    and e.event_date = s.event_date
