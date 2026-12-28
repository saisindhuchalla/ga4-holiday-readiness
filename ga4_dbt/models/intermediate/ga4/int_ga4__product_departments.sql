-- One row per product name with one department, for demand and stock questions.
-- The category on a purchase is often just the list the shopper came from (New, Clearance), so the
-- department is taken from browsing: the most frequent part of the path that is a real department.
-- Small departments are merged so that weekly numbers are large enough to read.

with browse as (

    select
        item_name,
        nullif(if(starts_with(item_category, 'Home/'),
                  split(item_category, '/')[safe_offset(1)],
                  split(item_category, '/')[safe_offset(0)]), '')          as path_department
    from {{ ref('stg_ga4__items') }}
    where event_name in ('view_item', 'select_item', 'add_to_cart')
      and item_name is not null
      and item_category is not null

),

best as (

    select item_name, path_department
    from browse
    where path_department is not null
      and path_department not in ('Sale', 'New', 'Shop by Brand', 'Eco-Friendly', 'Clearance', 'Uncategorized Items')
    group by item_name, path_department
    qualify row_number() over (partition by item_name order by count(*) desc, path_department) = 1

),

names as (

    select distinct item_name
    from {{ ref('int_ga4__products') }}
    where item_name is not null

)

select
    n.item_name,
    b.path_department,
    case
        when starts_with(lower(n.item_name), 'gift card')                                  then 'Gift Cards'
        when b.path_department in ('Apparel', "Men's T-Shirts", "Women's T-Shirts")        then 'Apparel'
        when b.path_department = 'Campus Collection'                                       then 'Campus Collection'
        when b.path_department in ('Stationery', 'Office')                                 then 'Stationery'
        when b.path_department in ('Lifestyle', 'Small Goods', 'Bags', 'Backpacks', 'Drinkware', 'Accessories')
                                                                                           then 'Lifestyle'
        -- products never seen on a department page: clothing can be recognized by name
        when regexp_contains(lower(n.item_name), r'\b(tee|hoodie|sweatshirt|longsleeve|ls|pullover|jacket|shell|crew)\b')
                                                                                           then 'Apparel'
        else 'Other'
    end                                                                    as department
from names as n
left join best as b
    on n.item_name = b.item_name
