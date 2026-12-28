-- Every day marked as reliable must have a normal number of cart events: at least 10 per 100 product views.
select d.date_day, countif(e.event_name = 'add_to_cart') as carts, countif(e.event_name = 'view_item') as views
from {{ ref('dim_date') }} as d
left join {{ ref('stg_ga4__events') }} as e
    on e.event_date = d.date_day
where d.has_reliable_cart_data
group by d.date_day
having countif(e.event_name = 'add_to_cart') < 0.10 * countif(e.event_name = 'view_item')
    or countif(e.event_name = 'view_item') = 0
