-- One row per period in which a product looks sold out: shoppers keep adding it to the cart, but it
-- almost never reaches checkout and never sells. The data has no stock levels, so this is inferred.
-- Rule: 7 or more days in a row without a sale, 20 or more cart adds in those days, and checkouts
-- at most 5% of cart adds (the normal rate is over 50%).
with daily as (

    select
        item_name,
        event_date,
        sum(if(event_name = 'purchase', quantity, 0))                       as units,
        countif(event_name = 'add_to_cart' and is_cart_item)                as cart_adds,
        count(distinct if(event_name = 'begin_checkout',
              concat(user_pseudo_id, '-', cast(ga_session_id as string)), null))  as checkouts
    from {{ ref('stg_ga4__items') }}
    where item_name is not null
    group by item_name, event_date

),

products as (

    -- products with some sales, so that a stop in sales means something
    select item_name
    from daily
    group by item_name
    having sum(units) >= 20

),

calendar as (

    -- days on which both cart adds and orders can be trusted
    select date_day
    from {{ ref('dim_date') }}
    where has_reliable_cart_data and has_complete_orders

),

filled as (

    select
        p.item_name,
        c.date_day,
        coalesce(d.units, 0)                                                as units,
        coalesce(d.cart_adds, 0)                                            as cart_adds,
        coalesce(d.checkouts, 0)                                            as checkouts
    from products as p
    cross join calendar as c
    left join daily as d
        on p.item_name = d.item_name and c.date_day = d.event_date

),

numbered as (

    -- every sale starts a new group, so the days without a sale after it share one number
    select
        *,
        countif(units > 0) over (partition by item_name order by date_day)  as sale_group,
        max(date_day) over ()                                               as last_day
    from filled

),

periods as (

    select
        item_name,
        min(date_day)                                                       as first_day,
        max(date_day)                                                       as last_day_out,
        count(*)                                                            as days_out,
        sum(cart_adds)                                                      as cart_adds,
        sum(checkouts)                                                      as checkouts,
        sum(if(date_day <= '2020-12-20', cart_adds, 0))                     as cart_adds_in_peak,
        max(date_day) = any_value(last_day)                                 as still_out_at_end
    from numbered
    where units = 0
    group by item_name, sale_group

)

select *
from periods
where days_out >= 7
  and cart_adds >= 20
  and checkouts <= 0.05 * cart_adds
