--============================================================================
-- 07_tag_based_masking.sql
-- Alternative approach: attach a masking policy to a TAG, then tag columns.
-- Any column carrying the tag is masked automatically -- handy at scale.
--
-- This uses its own table (CUSTOMERS_TAGGED) so it does NOT overwrite the
-- CUSTOMERS table from the column-level demo above.
-- Docs: https://docs.snowflake.com/en/user-guide/tag-based-masking-policies
--============================================================================

USE ROLE ACCOUNTADMIN;
USE SCHEMA MASKING_SAMPLE.PUBLIC;

-- 1. Tags -------------------------------------------------------------------
CREATE TAG IF NOT EXISTS MASKING_SAMPLE.PUBLIC.EMAIL_TAG;
CREATE TAG IF NOT EXISTS MASKING_SAMPLE.PUBLIC.PHONE_TAG;

-- 2. Table with tags applied in the DDL -------------------------------------
CREATE OR REPLACE TABLE MASKING_SAMPLE.PUBLIC.CUSTOMERS_TAGGED (
    CUSTOMER_ID   NUMBER,
    CUSTOMER_NAME STRING,
    EMAIL         STRING WITH TAG (EMAIL_TAG = 'PII'),
    PHONE         STRING WITH TAG (PHONE_TAG = 'PII')
);

INSERT INTO MASKING_SAMPLE.PUBLIC.CUSTOMERS_TAGGED VALUES
    (1, 'Ravi Shastri', 'lmacdwyer10@gmail.org', '262-665-9168'),
    (2, 'Ravi Kumar',   'lmkumar10@un.org',      '262-665-0000');

-- 3. One policy for every tagged column -------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.PII_MASK_POLICY
    AS (val STRING) RETURNS STRING ->
        CASE
            WHEN CURRENT_ROLE() IN ('ACCOUNTADMIN', 'SECURITYADMIN') THEN val
            ELSE 'XXXXXX'
        END;

-- 4. Attach the policy to the tags ------------------------------------------
ALTER TAG MASKING_SAMPLE.PUBLIC.EMAIL_TAG
    SET MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.PII_MASK_POLICY;

ALTER TAG MASKING_SAMPLE.PUBLIC.PHONE_TAG
    SET MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.PII_MASK_POLICY;

-- 5. Test -- ACCOUNTADMIN/SECURITYADMIN see real values, others see XXXXXX ---
SELECT CUSTOMER_ID, EMAIL, PHONE FROM MASKING_SAMPLE.PUBLIC.CUSTOMERS_TAGGED;

-- 6. Verify which columns the tags touch ------------------------------------
SELECT *
FROM TABLE(
    MASKING_SAMPLE.INFORMATION_SCHEMA.TAG_REFERENCES('MASKING_SAMPLE.PUBLIC.CUSTOMERS_TAGGED', 'TABLE')
);
