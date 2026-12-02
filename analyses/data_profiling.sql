-- Data profiling run against the raw sources before modeling.
-- In dbt Cloud: open this file and click Preview. It does not build anything.
-- Each row is one check and how many raw rows hit it.

select 'accounts: region coded NA (North America)' as check_name, count(*) as rows_affected
from {{ source('clouddesk', 'accounts') }} where region = 'NA'
union all
select 'accounts: industry is null', count(*)
from {{ source('clouddesk', 'accounts') }} where industry is null
union all
select 'users: role not lowercase (Admin)', count(*)
from {{ source('clouddesk', 'users') }} where role <> lower(role)
union all
select 'users: never logged in', count(*)
from {{ source('clouddesk', 'users') }} where last_login is null
union all
select 'users: last_login before created_at', count(*)
from {{ source('clouddesk', 'users') }} where try_to_date(last_login) < try_to_date(created_at)
union all
select 'subscriptions: status not lowercase (Active)', count(*)
from {{ source('clouddesk', 'subscriptions') }} where status <> lower(status)
union all
select 'subscriptions: mrr = 99999 placeholder', count(*)
from {{ source('clouddesk', 'subscriptions') }} where mrr = '99999'
union all
select 'subscriptions: updated_at before started_at', count(*)
from {{ source('clouddesk', 'subscriptions') }}
where try_to_date(left(updated_at, 10)) < try_to_date(started_at)
union all
select 'subscriptions: accounts with more than one', count(*)
from (select account_id from {{ source('clouddesk', 'subscriptions') }} group by 1 having count(*) > 1)
union all
select 'tickets: priority not in standard casing', count(*)
from {{ source('clouddesk', 'tickets') }} where priority in ('URGENT', 'high')
union all
select 'tickets: status Closed vs closed', count(*)
from {{ source('clouddesk', 'tickets') }} where status = 'Closed'
union all
select 'tickets: open with no closed_at', count(*)
from {{ source('clouddesk', 'tickets') }} where status = 'open' and closed_at is null
