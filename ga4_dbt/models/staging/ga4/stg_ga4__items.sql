{{ config(materialized='table', cluster_by=['event_name', 'item_id']) }}

-- One row per product per event (the items array unnested).
-- Price and item revenue exist only on purchase items. item_id is null on promotion
-- events by design: those rows describe a promotion, not a product.

select
    parse_date('%Y%m%d', e.event_date)                as event_date,
    timestamp_micros(e.event_timestamp)               as event_ts,
    e.event_name,
    e.user_pseudo_id,
    {{ ga4_param('ga_session_id', 'int', params_column='e.event_params') }}  as ga_session_id,
    coalesce(
        nullif(e.ecommerce.transaction_id, '(not set)'),
        {{ ga4_param_str_or_int('transaction_id', params_column='e.event_params') }}
    )                                                 as transaction_id,
    pos                                               as item_position,
    nullif(i.item_id, '(not set)')                    as item_id,
    nullif(i.item_name, '(not set)')                  as item_name,
    nullif(i.item_brand, '(not set)')                 as item_brand,
    nullif(nullif(trim(i.item_variant), '(not set)'), '')  as item_variant,
    -- What kind of variant this is. 'other' holds placeholders seen while browsing, such as 'Choose Size'
    -- and its browser-translated versions. No purchase should land there (tested).
    case
        when i.item_variant is null
          or trim(i.item_variant) in ('', '(not set)')                        then null
        when trim(i.item_variant) in ('XXS', 'XS', 'SM', 'MD', 'LG', 'XL', '2XL', '3XL')  then 'adult'
        when trim(i.item_variant) in ('BLUE', 'RED', 'GREEN')                 then 'color'
        when trim(i.item_variant) = 'Single Option Only'                      then 'one option'
        when regexp_contains(trim(i.item_variant), r'^(NEWBORN|[0-9/]+ ?(T|M|MONTHS))$')  then 'kids'
        else 'other'
    end                                               as size_type,
    nullif(i.item_category, '(not set)')              as item_category,
    nullif(i.item_category2, '(not set)')             as item_category2,
    nullif(i.item_category3, '(not set)')             as item_category3,
    i.price_in_usd,
    i.quantity,
    -- An add_to_cart event usually lists 12 products from the page. The one with a quantity is the one added.
    -- About 36% of these events mark no product, so the added product is unknown there.
    e.event_name = 'add_to_cart' and coalesce(i.quantity, 0) > 0      as is_cart_item,
    i.item_revenue_in_usd,
    nullif(i.coupon, '(not set)')                     as coupon,
    nullif(i.item_list_name, '(not set)')             as item_list_name,
    nullif(i.promotion_name, '(not set)')             as promotion_name

from {{ source('ga4_public', 'events') }} as e,
    unnest(e.items) as i with offset as pos
where _table_suffix between '{{ var("ga4_start_date") }}' and '{{ var("ga4_end_date") }}'
