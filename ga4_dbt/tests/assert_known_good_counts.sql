-- Regression check: headline counts verified by hand in Stage 1.
-- If the source data or a rule changes on purpose, update the numbers here.
with c as (
    select
        (select count(*)                   from {{ ref('int_ga4__orders') }})              as orders,
        (select round(sum(revenue_usd), 2) from {{ ref('int_ga4__orders') }})              as revenue_usd,
        (select count(*)                   from {{ ref('int_ga4__rejected_purchases') }})  as rejected,
        (select count(*)                   from {{ ref('int_ga4__products') }})            as products,
        (select count(*)                   from {{ ref('int_ga4__sessions') }})            as sessions
)
select * from c
where orders != 4918
   or revenue_usd != 340145.00
   or rejected != 450
   or products != 1393
   or sessions != 360129
