-- Optional: proves the SCD Type 2 snapshot works.
-- Run AFTER the first `dbt snapshot` (or `dbt build`), then run `dbt snapshot` again.

USE SCHEMA ALY6600_DB.CLOUDDESK_RAW;

-- Subscription 3 upgrades from Starter to Team
UPDATE SUBSCRIPTIONS SET plan = 'Team', mrr = '99', updated_at = '2025-07-01 00:00:00'
WHERE subscription_id = '3';

-- Subscription 10 churns
UPDATE SUBSCRIPTIONS SET status = 'churned', updated_at = '2025-07-01 00:00:00'
WHERE subscription_id = '10';

-- Subscription 2 changes seats but its updated_at is NOT moved forward.
-- A timestamp strategy would miss this change; the check strategy catches it.
UPDATE SUBSCRIPTIONS SET seats = '150'
WHERE subscription_id = '2';

-- After the second `dbt snapshot`, query the snapshot in your dbt dev schema, e.g.:
-- SELECT subscription_id, plan, seats, mrr_usd, status, dbt_valid_from, dbt_valid_to
-- FROM ALY6600_DB.<your_dev_schema>_snapshots.SNAP_SUBSCRIPTIONS
-- WHERE subscription_id IN (2, 3, 10)
-- ORDER BY subscription_id, dbt_valid_from;
-- Expected: 2 rows for each of these subscriptions, the old row closed out with a dbt_valid_to.
