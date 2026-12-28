-- Regression check: 2,004 automated-looking sessions with the approved rule (5 sessions, 6 pages).
-- If the rule changes on purpose, update the number here.
select countif(is_automated) as automated_sessions
from {{ ref('fct_sessions') }}
having countif(is_automated) != 2004
