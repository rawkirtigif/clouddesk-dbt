-- Rolls users up to one row per account.

with users as (
    select * from {{ ref('stg_clouddesk__users') }}
)

select
    account_id,
    count(*)                                  as total_users,
    count_if(user_role = 'admin')             as admin_users,
    count_if(last_login_date is null)         as never_logged_in_users,
    max(last_login_date)                      as latest_login_date
from users
group by account_id
