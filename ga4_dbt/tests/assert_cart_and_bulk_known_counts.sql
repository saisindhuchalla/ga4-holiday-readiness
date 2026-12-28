-- Regression check: 35,790 identified cart adds (automated sessions excluded), and 55 bulk lines with 1,880 units.
with c as (
    select
        (select sum(add_to_carts) from {{ ref('fct_product_daily') }})                       as cart_adds,
        (select countif(is_bulk_line) from {{ ref('fct_order_items') }})                     as bulk_lines,
        (select sum(if(is_bulk_line, quantity, 0)) from {{ ref('fct_order_items') }})        as bulk_units
)
select * from c
where cart_adds != 35790 or bulk_lines != 55 or bulk_units != 1880
