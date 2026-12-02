{{ config(severity = 'warn') }}

-- Business rule: a subscription cannot be updated before it started.
--
-- WHY: this currently returns 8 rows (subscriptions 2, 5, 29, 34, 36, 47, 51, 69), which is
-- why snap_subscriptions uses the check strategy instead of timestamp. It is set to warn so the
-- pipeline still builds, but the problem stays visible on every run.
--
-- IF IT FAILS (warns): updated_at cannot be trusted as a change marker. Anyone who switches the
-- snapshot to the timestamp strategy would miss changes on these rows, and the MRR history in
-- snap_subscriptions would show an old plan or price as still current.

select
    subscription_id,
    started_date,
    updated_at
from {{ ref('stg_clouddesk__subscriptions') }}
where updated_at::date < started_date
