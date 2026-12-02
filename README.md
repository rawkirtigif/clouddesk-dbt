# CloudDesk Support & Subscription Pipeline (dbt + Snowflake)

A layered dbt project that turns four raw CloudDesk SaaS extracts (accounts, users, subscriptions and support tickets) into tested, documented marts for support performance and subscription health. Built for ALY6600 Mini Project 2 at Northeastern University.

## Business questions it answers

How many tickets does each account raise, how fast do they get resolved, and how often do they miss their resolution target? Which accounts are active, churned or never subscribed, and how much active MRR and how many seats sit behind each one? How has each subscription's plan, seats, price and status changed over time?

## Lineage

```mermaid
flowchart LR
  subgraph Sources
    A[(accounts)]
    U[(users)]
    S[(subscriptions)]
    T[(tickets)]
  end
  A --> sa[stg_clouddesk__accounts]
  U --> su[stg_clouddesk__users]
  S --> ss[stg_clouddesk__subscriptions]
  T --> st[stg_clouddesk__tickets]
  ss --> ias[int_account_subscriptions]
  su --> iau[int_account_users]
  st --> ite[int_tickets_enriched]
  sa --> da[dim_account]
  ias --> da
  iau --> da
  ite --> ft[fct_tickets]
  ss --> snap[snap_subscriptions]
  dd[dim_date]
```

| Layer | Materialization | What it does |
|---|---|---|
| Staging | view | One model per source. Casts types, renames, fixes casing, labels missing values. Only layer that uses `source()`. |
| Intermediate | view | Rolls subscriptions and users up to the account grain, adds resolution hours and SLA logic to tickets. |
| Marts | table | `dim_account`, `dim_date`, `fct_tickets`. Thin and query-ready, built only through `ref()`. |
| Snapshot | table | `snap_subscriptions`, SCD Type 2 history using the check strategy. |

## What profiling found (and what the pipeline does about it)

| Finding | Handling |
|---|---|
| 17 of 60 accounts have region `NA` (North America), which CSV readers like pandas silently turn into null; 4 have no industry | `NA` renamed `NAMER` in staging, missing industry labeled `Unknown`, region locked with accepted_values || Mixed casing: `Admin` vs `admin` (74 rows), `Active` vs `active` (20), `URGENT` / `high` (241), `Closed` vs `closed` (149) | Standardized in staging, then accepted_values tests on every one of these columns |
| 17 subscriptions have MRR = 99999 on every plan, including Starter | Treated as a missing price: `mrr_usd` set to null, flagged with `is_mrr_placeholder`, warned on by a not_null test |
| 8 subscriptions have `updated_at` earlier than their start date | Reason the snapshot uses the check strategy, tracked by a warn-level custom test |
| 24 accounts have more than one subscription, 21 have none | Rolled up in `int_account_subscriptions`, `customer_status` derived in `dim_account` |
| 56 users never logged in, 4 have a last login before their account was created | Exposed as `never_logged_in_users`; the 4 are listed in the profiling analysis |

The full set of checks lives in `analyses/data_profiling.sql`.

## Snapshot strategy

`snap_subscriptions` tracks `plan`, `seats`, `mrr_usd` and `status` with the **check** strategy and `subscription_id` as the unique key.

The source does have an `updated_at`, so the timestamp strategy was the obvious first choice. It only works if `updated_at` moves forward every time a row changes, and this data shows it doesn't: 8 of 70 subscriptions were supposedly last updated before they even started. With the timestamp strategy, a plan or price change on rows like those would never create a new version. The check strategy compares the actual values instead, which costs a little more per run but at 70 rows that is nothing.

The snapshot reads from the staging model rather than the raw table, so casing fixes like `Active` to `active` don't show up as fake changes.

`setup/02_simulate_subscription_changes.sql` changes three subscriptions in the raw table (an upgrade, a churn, and a seat change with no `updated_at` bump) so you can rerun `dbt snapshot` and see the Type 2 rows.

## Tests

31 tests: unique, not_null, accepted_values and relationships across all three layers, plus two custom SQL tests. Coverage is concentrated where this source is actually fragile: the columns with casing drift, the MRR placeholder, the grain changes in the intermediate layer and the joins into `fct_tickets`. Every test has a comment in its YAML or SQL file explaining why it matters here and what breaks downstream if it fails.

| Custom test | Business rule | Current result |
|---|---|---|
| `assert_ticket_status_matches_closed_at` | Closed or resolved tickets need a `closed_at` on or after `opened_at`; open tickets can't have one | Pass |
| `assert_subscription_updated_after_start` | A subscription can't be updated before it starts | Warn, 8 rows (by design) |

`not_null` on `stg_clouddesk__subscriptions.mrr_usd` also warns (17 rows). Both warnings are real source issues the pipeline surfaces instead of hiding. Expected `dbt test` result: 29 pass, 2 warn, 0 error.

## How to run

1. In Snowflake, run `setup/01_load_raw_tables.sql` (it pauses for you to upload the 4 CSVs to the stage).
2. Connect dbt Cloud to Snowflake (database `ALY6600_DB`) and to this repo.
3. `dbt build`, or step by step: `dbt run`, `dbt snapshot`, `dbt test`.

Expected row counts: `dim_account` 60, `fct_tickets` 600, `dim_date` 731, `snap_subscriptions` 70. Active MRR across `dim_account` is $62,555 excluding the placeholder rows. Customer status splits 36 Active, 3 Churned, 21 No Subscription.

## Assumptions

The resolution targets (Urgent 4h, High 24h, Medium 72h, Low 120h) are my assumptions, since the dataset has no SLA policy. They live in `dbt_project.yml` under `vars` so they can be changed without touching SQL. The 99999 MRR value is assumed to be a placeholder based on how it shows up across every plan.

Tested on dbt Fusion 2.0 (uses the arguments: syntax for generic tests and YAML-defined snapshots).
