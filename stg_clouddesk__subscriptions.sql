with source as (
    select * from {{ source('clouddesk', 'subscriptions') }}
)

select
    try_to_number(subscription_id)        as subscription_id,
    try_to_number(account_id)             as account_id,
    initcap(trim(plan))                   as plan,
    try_to_number(seats)                  as seats,
    -- 99999 shows up on every plan, including Starter, and is about 20x the next
    -- highest value (4999). Treated as a placeholder for a missing price, not real revenue.
    case when try_to_number(mrr) = 99999 then null
         else try_to_number(mrr) end      as mrr_usd,
    try_to_number(mrr) = 99999            as is_mrr_placeholder,
    lower(trim(status))                   as status,         -- raw mixes 'active' and 'Active'
    try_to_date(started_at)               as started_date,
    try_to_timestamp_ntz(updated_at)      as updated_at
from source
