-- fct_product_daily must have exactly one row per product per day.
select item_id, event_date, count(*) as n
from {{ ref('fct_product_daily') }}
group by item_id, event_date
having count(*) > 1
