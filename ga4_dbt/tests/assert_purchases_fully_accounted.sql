-- Every raw purchase event must end up in exactly one place:
-- behind a valid order (including collapsed duplicates) or in the rejected table.
select
    p.purchase_events,
    a.accounted_events
from (
    select count(*) as purchase_events
    from {{ ref('stg_ga4__events') }}
    where event_name = 'purchase'
) as p
cross join (
    select
        (select sum(n_events_collapsed) from {{ ref('int_ga4__orders') }})
      + (select count(*) from {{ ref('int_ga4__rejected_purchases') }}) as accounted_events
) as a
where p.purchase_events != a.accounted_events
