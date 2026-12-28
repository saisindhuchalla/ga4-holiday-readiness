-- One row per product, with one canonical name and category (see int_ga4__products)
-- and one department for demand questions (see int_ga4__product_departments).
select
    p.item_id,
    p.item_name,
    coalesce(d.department, 'Other')     as department,
    p.canonical_category,
    p.category_group,
    p.category,
    p.subcategory,
    p.category_quality
from {{ ref('int_ga4__products') }} as p
left join {{ ref('int_ga4__product_departments') }} as d
    on p.item_name = d.item_name
