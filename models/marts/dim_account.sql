with accounts as (
    select * from {{ ref('stg_clouddesk__accounts') }}
),

subs as (
    select * from {{ ref('int_account_subscriptions') }}
),

users as (
    select * from {{ ref('int_account_users') }}
)

select
    a.account_id,
    a.company_name,
    a.industry,
    a.region,
    a.signup_date,
    case
        when coalesce(s.active_subscriptions, 0) > 0 then 'Active'
        when coalesce(s.total_subscriptions, 0) > 0 then 'Churned'
        else 'No Subscription'
    end                                         as customer_status,
    s.top_active_plan,
    coalesce(s.active_subscriptions, 0)         as active_subscriptions,
    coalesce(s.active_seats, 0)                 as active_seats,
    coalesce(s.active_mrr_usd, 0)               as active_mrr_usd,
    coalesce(s.active_subs_missing_mrr, 0)      as active_subs_missing_mrr,
    coalesce(u.total_users, 0)                  as total_users,
    coalesce(u.admin_users, 0)                  as admin_users,
    coalesce(u.never_logged_in_users, 0)        as never_logged_in_users
from accounts a
left join subs  s on a.account_id = s.account_id
left join users u on a.account_id = u.account_id
