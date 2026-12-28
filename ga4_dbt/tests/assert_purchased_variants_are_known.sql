-- Every purchased variant must fall into a known size_type.
-- If a new size or color is sold, this fails so that it can be classified on purpose.
select distinct item_variant
from {{ ref('stg_ga4__items') }}
where event_name = 'purchase'
  and size_type = 'other'
