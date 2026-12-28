-- One row per session: the ordered list of pages it viewed, and whether it looks automated.
-- Rule: the same full page path appears in at least `automated_min_sessions` checkout sessions
-- and is at least `automated_min_pages` pages long. Real shoppers rarely repeat each other's
-- route page for page. Payment and orders are NOT part of the rule, so they can be used to check it.
-- Sessions are flagged, never deleted, so totals still reconcile.

with events as (

    select
        session_key,
        event_ts,
        event_name,
        if(event_name = 'page_view',
           regexp_extract(page_location, r'https?://[^/]+(/[^?#]*)'), null)     as page_path
    from {{ ref('stg_ga4__events') }}

),

paths as (

    select
        session_key,
        count(page_path)                                                        as pages_in_path,
        logical_or(event_name = 'begin_checkout')                               as is_checkout,
        -- page_path breaks ties between events with the same timestamp, so every build gives the same result
        to_hex(md5(string_agg(page_path, ' > ' order by event_ts, page_path)))  as path_key
    from events
    group by session_key

),

counted as (

    select
        *,
        if(path_key is null, 0,
           countif(is_checkout) over (partition by path_key))                   as checkout_sessions_same_path
    from paths

)

select
    session_key,
    path_key,
    pages_in_path,
    checkout_sessions_same_path,
    checkout_sessions_same_path >= {{ var('automated_min_sessions') }}
        and pages_in_path >= {{ var('automated_min_pages') }}                   as is_automated
from counted
