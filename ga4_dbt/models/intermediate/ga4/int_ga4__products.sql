-- One row per product with a single canonical name and category.
-- In the raw data 65% of products appear under several categories, because the category
-- reflects where the shopper browsed (Sale, New, a brand page) and not a fixed attribute.
-- Rule: prefer the most frequent category that is NOT a browse collection; fall back to a
-- collection only if the product has nothing else.

{% set collection_prefixes = var('ga4_collection_category_prefixes') %}

with item_rows as (

    select item_id, item_name, item_category
    from {{ ref('stg_ga4__items') }}
    where item_id is not null

),

name_counts as (

    select item_id, item_name, count(*) as n
    from item_rows
    where item_name is not null
    group by item_id, item_name

),

best_name as (

    select item_id, item_name
    from name_counts
    where true  -- BigQuery wants a WHERE, GROUP BY or HAVING alongside QUALIFY
    qualify row_number() over (partition by item_id order by n desc, item_name) = 1

),

category_counts as (

    select
        item_id,
        item_category,
        count(*) as n,
        {% for p in collection_prefixes -%}
        starts_with(item_category, '{{ p }}'){% if not loop.last %} or {% endif %}
        {%- endfor %} as is_collection
    from item_rows
    where item_category is not null
    group by item_id, item_category

),

best_category as (

    select item_id, item_category, is_collection
    from category_counts
    where true  -- BigQuery wants a WHERE, GROUP BY or HAVING alongside QUALIFY
    qualify row_number() over (
        partition by item_id
        order by is_collection, n desc, length(item_category) desc, item_category
    ) = 1

),

product_stats as (

    select
        item_id,
        count(*)                        as item_rows,
        count(distinct item_name)       as n_names_seen,
        count(distinct item_category)   as n_categories_seen
    from item_rows
    group by item_id

),

with_path as (

    select
        p.item_id,
        n.item_name,
        c.item_category                                         as canonical_category,
        -- "Men's / Unisex" contains a slash that would break the path split
        replace(c.item_category, "Men's / Unisex", "Men's Unisex") as clean_path,
        case
            when c.item_category is null then 'none'
            when c.is_collection         then 'collection_only'
            else 'product_category'
        end                                                     as category_quality,
        p.item_rows,
        p.n_names_seen,
        p.n_categories_seen
    from product_stats as p
    left join best_name     as n on p.item_id = n.item_id
    left join best_category as c on p.item_id = c.item_id

)

select
    item_id,
    item_name,
    canonical_category,
    category_quality,
    nullif(trim(split(clean_path, '/')[safe_offset(0)]), '')    as category_group,
    nullif(trim(split(clean_path, '/')[safe_offset(1)]), '')    as category,
    nullif(trim(split(clean_path, '/')[safe_offset(2)]), '')    as subcategory,
    item_rows,
    n_names_seen,
    n_categories_seen
from with_path
