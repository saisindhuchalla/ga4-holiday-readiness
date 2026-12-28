-- 'Other' is the catch-all department. It must stay under 1% of units sold,
-- so that new products are classified and not hidden.
select sum(if(p.department = 'Other', i.quantity, 0)) as other_units, sum(i.quantity) as all_units
from {{ ref('fct_order_items') }} as i
join {{ ref('dim_products') }} as p
    on i.item_id = p.item_id
having sum(if(p.department = 'Other', i.quantity, 0)) >= 0.01 * sum(i.quantity)
