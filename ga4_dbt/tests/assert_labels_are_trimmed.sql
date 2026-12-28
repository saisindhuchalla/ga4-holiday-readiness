-- Shipping labels and item variants must have no stray spaces and must not be empty strings.
select 'shipping_tier' as field, shipping_tier as value
from {{ ref('fct_orders') }}
where shipping_tier != trim(shipping_tier) or shipping_tier = ''
union all
select 'item_variant', item_variant
from {{ ref('fct_order_items') }}
where item_variant != trim(item_variant) or item_variant = ''
