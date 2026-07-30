--============================================================================
-- 01_setup.sql
-- Create the database, schemas, and (optionally) a warehouse used by the demo.
-- Run as a role that can create databases (e.g. SYSADMIN or ACCOUNTADMIN).
--============================================================================

USE ROLE SYSADMIN;

-- Database that holds the demo data and the policy definitions.
CREATE DATABASE IF NOT EXISTS MASKING_SAMPLE;

USE DATABASE MASKING_SAMPLE;

-- Dedicated schema for masking policies, kept separate from the data schema.
CREATE SCHEMA IF NOT EXISTS MASKING_SAMPLE.MASKING_POLICIES;

-- The demo uses the PUBLIC schema for the CUSTOMERS table.
USE SCHEMA MASKING_SAMPLE.PUBLIC;

-- A warehouse is required to run queries. COMPUTE_WH is Snowflake's default
-- trial warehouse; replace the name if your account uses a different one.
CREATE WAREHOUSE IF NOT EXISTS COMPUTE_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND   = 60
    AUTO_RESUME    = TRUE
    INITIALLY_SUSPENDED = TRUE;
