-- Regression check on the marts: counts verified in Stage 1 and 2C.
with c as (
    select
        (select count(*) from {{ ref('dim_users') }})                  as users,
        (select count(*) from {{ ref('dim_products') }})               as products,
        (select count(*) from {{ ref('dim_date') }})                   as days,
        (select count(*) from {{ ref('dim_channel') }})                as channels,
        (select count(*) from {{ ref('fct_sessions') }})               as sessions,
        (select count(*) from {{ ref('fct_orders') }})                 as orders,
        (select round(sum(revenue_usd), 2) from {{ ref('fct_orders') }}) as revenue_usd
)
select * from c
where users != 270154
   or products != 1393
   or days != 92
   or channels != 8
   or sessions != 360129
   or orders != 4918
   or revenue_usd != 340145.00
