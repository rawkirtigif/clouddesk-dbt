with source as (
    select * from {{ source('clouddesk', 'tickets') }}
)

select
    try_to_number(ticket_id)              as ticket_id,
    try_to_number(account_id)             as account_id,
    try_to_timestamp_ntz(opened_at)       as opened_at,
    try_to_timestamp_ntz(closed_at)       as closed_at,
    initcap(trim(priority))               as priority,       -- raw has 'URGENT', 'high', 'High'
    trim(category)                        as category,
    lower(trim(status))                   as status,         -- raw has 'closed' and 'Closed'
    try_to_timestamp_ntz(updated_at)      as updated_at
from source
