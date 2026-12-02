-- Business rule: a ticket's status and its closed_at timestamp must agree.
--   closed or resolved -> must have a closed_at that is not before opened_at
--   open               -> must not have a closed_at
--
-- WHY: in this data 170 tickets are open with no closed_at and 430 are closed or resolved
-- with one. Status and timestamp come from different updates in a ticketing system, so
-- they drift apart in real support data (a ticket reopened without clearing closed_at,
-- or closed by a bulk script that never stamps the time).
--
-- IF IT FAILS: resolution_hours in fct_tickets comes out null or negative for those rows,
-- which drags the average resolution time down and makes is_sla_breached false for tickets
-- that never actually closed, so the SLA breach rate looks better than it is.

select
    ticket_id,
    status,
    opened_at,
    closed_at
from {{ ref('stg_clouddesk__tickets') }}
where
    (status in ('closed', 'resolved') and (closed_at is null or closed_at < opened_at))
    or (status = 'open' and closed_at is not null)
