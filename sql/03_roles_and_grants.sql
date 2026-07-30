--============================================================================
-- 03_roles_and_grants.sql
-- Role-based access control for the demo.
--
--   ANALYST_FULL   -> sees complete, unmasked data
--   ANALYST_MASKED -> sees masked data
--
-- Run as a role that can create/manage roles (SECURITYADMIN or ACCOUNTADMIN).
--============================================================================

USE ROLE SECURITYADMIN;

-- 1. Roles ------------------------------------------------------------------
CREATE OR REPLACE ROLE ANALYST_MASKED;
CREATE OR REPLACE ROLE ANALYST_FULL;

-- 2. Object privileges ------------------------------------------------------
GRANT USAGE ON DATABASE MASKING_SAMPLE          TO ROLE ANALYST_MASKED;
GRANT USAGE ON DATABASE MASKING_SAMPLE          TO ROLE ANALYST_FULL;

GRANT USAGE ON SCHEMA MASKING_SAMPLE.PUBLIC     TO ROLE ANALYST_MASKED;
GRANT USAGE ON SCHEMA MASKING_SAMPLE.PUBLIC     TO ROLE ANALYST_FULL;

GRANT SELECT ON TABLE MASKING_SAMPLE.PUBLIC.CUSTOMERS TO ROLE ANALYST_MASKED;
GRANT SELECT ON TABLE MASKING_SAMPLE.PUBLIC.CUSTOMERS TO ROLE ANALYST_FULL;

-- Warehouse to run the queries (replace COMPUTE_WH if needed).
GRANT USAGE ON WAREHOUSE COMPUTE_WH             TO ROLE ANALYST_MASKED;
GRANT USAGE ON WAREHOUSE COMPUTE_WH             TO ROLE ANALYST_FULL;

-- 3. Assign the roles to a user --------------------------------------------
-- Replace <YOUR_USER> with the Snowflake login name you test with.
SET demo_user = '<YOUR_USER>';
GRANT ROLE ANALYST_MASKED TO USER IDENTIFIER($demo_user);
GRANT ROLE ANALYST_FULL   TO USER IDENTIFIER($demo_user);
