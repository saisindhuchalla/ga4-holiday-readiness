-- One row per distinct country / region / city combination.
select distinct
    {{ ga4_key(['country', 'region', 'city']) }}  as geo_key,
    country,
    region,
    city
from {{ ref('int_ga4__sessions') }}
