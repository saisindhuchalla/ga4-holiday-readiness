-- A product cannot have two sold-out periods starting on the same day, and must have no sale inside one.
select p.item_name, p.first_day
from {{ ref('fct_sold_out_periods') }} as p
left join {{ ref('stg_ga4__items') }} as i
    on p.item_name = i.item_name
   and i.event_name = 'purchase'
   and i.event_date between p.first_day and p.last_day_out
group by p.item_name, p.first_day
having count(i.item_name) > 0

union all

select item_name, first_day
from {{ ref('fct_sold_out_periods') }}
group by item_name, first_day
having count(*) > 1
