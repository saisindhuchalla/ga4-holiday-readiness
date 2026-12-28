{{ config(materialized='table', cluster_by=['event_name', 'user_pseudo_id']) }}

-- One row per GA4 event: nested fields flattened, placeholders cleaned.
-- Clustered, not partitioned: the free BigQuery sandbox expires partitions after
-- 60 days, which empties tables partitioned on 2020-2021 dates.

with base as (

    select
        parse_date('%Y%m%d', event_date)                  as event_date,
        timestamp_micros(event_timestamp)                 as event_ts,
        event_name,
        user_pseudo_id,
        timestamp_micros(user_first_touch_timestamp)      as user_first_touch_ts,

        -- session keys
        {{ ga4_param('ga_session_id', 'int') }}           as ga_session_id,
        {{ ga4_param('ga_session_number', 'int') }}       as ga_session_number,

        -- page and engagement params
        {{ ga4_param('page_location') }}                  as page_location,
        {{ ga4_param('page_title') }}                     as page_title,
        {{ ga4_param('page_referrer') }}                  as page_referrer,
        {{ ga4_param('engagement_time_msec', 'int') }}    as engagement_time_msec,
        {{ ga4_param('percent_scrolled', 'int') }}        as percent_scrolled,
        {{ ga4_param('entrances', 'int') }}               as entrances,
        {{ ga4_param_str_or_int('session_engaged') }}     as session_engaged_raw,

        -- event-level (session) attribution params
        {{ ga4_param('source') }}                         as evt_source,
        {{ ga4_param('medium') }}                         as evt_medium,
        {{ ga4_param('campaign') }}                       as evt_campaign,
        {{ ga4_param('term') }}                           as evt_term,
        {{ ga4_param_exists('gclid') }}                   as has_gclid,
        {{ ga4_param('search_term') }}                    as search_term,

        -- purchase params (mixed types are cast to one type)
        {{ ga4_param_str_or_int('transaction_id') }}      as txn_id_param,
        {{ ga4_param_number('value') }}                   as order_value,
        {{ ga4_param_number('tax') }}                     as order_tax,
        {{ ga4_param('payment_type') }}                   as payment_type,
        nullif(trim({{ ga4_param('shipping_tier') }}), '')  as shipping_tier,
        {{ ga4_param('coupon') }}                         as coupon,
        {{ ga4_param('promotion_name') }}                 as promotion_name,

        -- device and geo
        device.category                                   as device_category,
        device.operating_system                           as operating_system,
        device.web_info.browser                           as browser,
        device.language                                   as device_language,
        geo.country                                       as country,
        geo.region                                        as region,
        geo.city                                          as city,

        -- first-touch source (user level)
        traffic_source.source                             as ft_source,
        traffic_source.medium                             as ft_medium,
        traffic_source.name                               as ft_campaign,

        -- ecommerce
        nullif(ecommerce.transaction_id, '(not set)')     as txn_id_ecom,
        ecommerce.purchase_revenue_in_usd                 as purchase_revenue_usd,
        ecommerce.tax_value_in_usd                        as tax_usd,
        ecommerce.shipping_value_in_usd                   as shipping_usd,
        ecommerce.refund_value_in_usd                     as refund_usd,
        ecommerce.total_item_quantity                     as total_item_quantity,
        ecommerce.unique_items                            as unique_items,
        array_length(items)                               as item_count

    from {{ source('ga4_public', 'events') }}
    where _table_suffix between '{{ var("ga4_start_date") }}' and '{{ var("ga4_end_date") }}'

)

select
    * except (session_engaged_raw, txn_id_param, txn_id_ecom),
    concat(user_pseudo_id, '-', cast(ga_session_id as string))  as session_key,
    safe_cast(session_engaged_raw as int64)                     as session_engaged,
    coalesce(txn_id_ecom, txn_id_param)                         as transaction_id
from base
