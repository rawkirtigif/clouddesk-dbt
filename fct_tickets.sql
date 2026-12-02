select
    ticket_id,
    account_id,
    opened_date,
    opened_at,
    closed_at,
    priority,
    category,
    status,
    is_resolved,
    resolution_hours,
    sla_target_hours,
    is_sla_breached
from {{ ref('int_tickets_enriched') }}
