-- Orders and revenue rolled up from sessions must equal the orders fact.
select s.orders as session_orders, o.orders as fact_orders,
       s.revenue_usd as session_revenue, o.revenue_usd as fact_revenue
from (select sum(orders) as orders, round(sum(revenue_usd), 2) as revenue_usd
      from {{ ref('fct_sessions') }}) as s
cross join (select count(*) as orders, round(sum(revenue_usd), 2) as revenue_usd
            from {{ ref('fct_orders') }}) as o
where s.orders != o.orders
   or s.revenue_usd != o.revenue_usd
