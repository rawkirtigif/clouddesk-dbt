with source as (
    select * from {{ source('clouddesk', 'users') }}
)

select
    try_to_number(user_id)                as user_id,
    try_to_number(account_id)             as account_id,
    lower(trim(email))                    as email,
    lower(trim(role))                     as user_role,      -- raw mixes 'admin' and 'Admin'
    try_to_date(created_at)               as created_date,
    try_to_date(last_login)               as last_login_date, -- null means the user never logged in
    try_to_timestamp_ntz(updated_at)      as updated_at
from source
