-- Run this in a Snowflake worksheet BEFORE setting up dbt.
-- It creates the raw landing tables that dbt reads through source().
-- Every column lands as VARCHAR on purpose: casting is the staging layer's job.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE SNOWFLAKE_LEARNING_WH;   -- change if your warehouse has a different name
CREATE DATABASE IF NOT EXISTS ALY6600_DB;
CREATE SCHEMA IF NOT EXISTS ALY6600_DB.CLOUDDESK_RAW;
USE SCHEMA ALY6600_DB.CLOUDDESK_RAW;

CREATE OR REPLACE FILE FORMAT CSV_HEADER
  TYPE = CSV
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL = TRUE
  NULL_IF = ('', 'NULL', 'null');

CREATE OR REPLACE STAGE CLOUDDESK_STAGE FILE_FORMAT = CSV_HEADER;

CREATE OR REPLACE TABLE ACCOUNTS (
  account_id VARCHAR, company_name VARCHAR, industry VARCHAR, region VARCHAR,
  signup_date VARCHAR, updated_at VARCHAR
);
CREATE OR REPLACE TABLE USERS (
  user_id VARCHAR, account_id VARCHAR, email VARCHAR, role VARCHAR,
  created_at VARCHAR, last_login VARCHAR, updated_at VARCHAR
);
CREATE OR REPLACE TABLE SUBSCRIPTIONS (
  subscription_id VARCHAR, account_id VARCHAR, plan VARCHAR, seats VARCHAR,
  mrr VARCHAR, status VARCHAR, started_at VARCHAR, updated_at VARCHAR
);
CREATE OR REPLACE TABLE TICKETS (
  ticket_id VARCHAR, account_id VARCHAR, opened_at VARCHAR, closed_at VARCHAR,
  priority VARCHAR, category VARCHAR, status VARCHAR, updated_at VARCHAR
);

-- STOP HERE. Upload the 4 CSVs to the stage in Snowsight:
-- Data > Databases > ALY6600_DB > CLOUDDESK_RAW > Stages > CLOUDDESK_STAGE > + Files
-- Then run the rest.

COPY INTO ACCOUNTS      FROM @CLOUDDESK_STAGE FILES = ('mp2_accounts.csv');
COPY INTO USERS         FROM @CLOUDDESK_STAGE FILES = ('mp2_users.csv');
COPY INTO SUBSCRIPTIONS FROM @CLOUDDESK_STAGE FILES = ('mp2_subscriptions.csv');
COPY INTO TICKETS       FROM @CLOUDDESK_STAGE FILES = ('mp2_tickets.csv');

-- Expected: 60, 301, 70, 600
SELECT 'accounts' AS tbl, COUNT(*) AS n FROM ACCOUNTS
UNION ALL SELECT 'users', COUNT(*) FROM USERS
UNION ALL SELECT 'subscriptions', COUNT(*) FROM SUBSCRIPTIONS
UNION ALL SELECT 'tickets', COUNT(*) FROM TICKETS;
