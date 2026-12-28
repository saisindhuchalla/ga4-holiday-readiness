-- Fails (returns a row) if staging row counts differ from the raw GA4 source.
with src as (
    select
        count(*)                as events,
        sum(array_length(items)) as items
    from {{ source('ga4_public', 'events') }}
    where _table_suffix between '{{ var("ga4_start_date") }}' and '{{ var("ga4_end_date") }}'
),

stg as (
    select
        (select count(*) from {{ ref('stg_ga4__events') }}) as events,
        (select count(*) from {{ ref('stg_ga4__items') }})  as items
)

select
    src.events as source_events, stg.events as staged_events,
    src.items  as source_items,  stg.items  as staged_items
from src
cross join stg
where src.events != stg.events
   or src.items  != stg.items
