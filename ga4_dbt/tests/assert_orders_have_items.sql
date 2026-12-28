{{ config(severity='warn') }}
-- Every order should have at least one item row. A warning (not a failure) so we can inspect it.
select o.order_key
from {{ ref('fct_orders') }} as o
left join {{ ref('fct_order_items') }} as i
    on o.order_key = i.order_key
where i.order_key is null
