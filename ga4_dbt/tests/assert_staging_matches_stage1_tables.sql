-- Fails if the dbt staging models differ in size from the hand-built Stage 1 tables
-- in the ga4_project dataset.
with stage1 as (
    select
        (select count(*) from `{{ target.database }}.ga4_project.stg_events`) as events,
        (select count(*) from `{{ target.database }}.ga4_project.stg_items`)  as items
),

dbt as (
    select
        (select count(*) from {{ ref('stg_ga4__events') }}) as events,
        (select count(*) from {{ ref('stg_ga4__items') }})  as items
)

select
    stage1.events as stage1_events, dbt.events as dbt_events,
    stage1.items  as stage1_items,  dbt.items  as dbt_items
from stage1
cross join dbt
where stage1.events != dbt.events
   or stage1.items  != dbt.items
