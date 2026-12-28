-- An add_to_cart event must mark at most one product as the one added.
select user_pseudo_id, event_ts, countif(is_cart_item) as marked_items
from {{ ref('stg_ga4__items') }}
where event_name = 'add_to_cart'
group by user_pseudo_id, event_ts
having countif(is_cart_item) > 1
