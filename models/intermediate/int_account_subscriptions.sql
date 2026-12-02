-- Rolls subscriptions up to one row per account.
-- 24 accounts hold more than one subscription, so this is where the grain changes.

with subscriptions as (
    select * from {{ ref('stg_clouddesk__subscriptions') }}
),

ranked as (
    select
        *,
        case plan
            when 'Starter'    then 1
            when 'Team'       then 2
            when 'Business'   then 3
            when 'Enterprise' then 4
        end as plan_rank
    from subscriptions
)

select
    account_id,
    count(*)                                                  as total_subscriptions,
    count_if(status = 'active')                               as active_subscriptions,
    coalesce(sum(case when status = 'active' then mrr_usd end), 0)  as active_mrr_usd,
    count_if(status = 'active' and is_mrr_placeholder)        as active_subs_missing_mrr,
    sum(case when status = 'active' then seats else 0 end)    as active_seats,
    max_by(case when status = 'active' then plan end,
           case when status = 'active' then plan_rank end)    as top_active_plan,
    min(started_date)                                         as first_subscription_date
from ranked
group by account_id
