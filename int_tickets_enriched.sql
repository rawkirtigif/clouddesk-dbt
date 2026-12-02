-- Adds resolution time and SLA logic to each ticket.

with tickets as (
    select * from {{ ref('stg_clouddesk__tickets') }}
),

{% set sla = var('sla_hours') %}

enriched as (
    select
        ticket_id,
        account_id,
        opened_at,
        closed_at,
        to_date(opened_at)                                    as opened_date,
        priority,
        category,
        status,
        status in ('closed', 'resolved')                      as is_resolved,
        case when status in ('closed', 'resolved')
             then datediff('minute', opened_at, closed_at) / 60.0
        end                                                   as resolution_hours,
        case priority
            {% for p, hrs in sla.items() %}
            when '{{ p }}' then {{ hrs }}
            {% endfor %}
        end                                                   as sla_target_hours
    from tickets
)

select
    *,
    case when is_resolved then resolution_hours > sla_target_hours end  as is_sla_breached
from enriched
