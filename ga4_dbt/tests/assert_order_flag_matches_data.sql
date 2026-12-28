-- Days marked complete must lose fewer than half of their purchase events to missing order IDs or revenue,
-- and days marked incomplete must lose at least half.
select d.date_day, d.has_complete_orders, count(*) as purchase_events,
       countif(e.transaction_id is null or coalesce(e.purchase_revenue_usd, 0) = 0) as unusable
from {{ ref('dim_date') }} as d
join {{ ref('stg_ga4__events') }} as e
    on e.event_date = d.date_day
where e.event_name = 'purchase'
group by d.date_day, d.has_complete_orders
having (countif(e.transaction_id is null or coalesce(e.purchase_revenue_usd, 0) = 0) >= 0.5 * count(*))
       = d.has_complete_orders
