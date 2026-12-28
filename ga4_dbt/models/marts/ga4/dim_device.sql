-- One row per distinct device category / operating system / browser combination.
select distinct
    {{ ga4_key(['device_category', 'operating_system', 'browser']) }}  as device_key,
    device_category,
    operating_system,
    browser
from {{ ref('int_ga4__sessions') }}
