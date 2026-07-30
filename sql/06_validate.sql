--============================================================================
-- 06_validate.sql
-- Prove the policies work by querying the same table under each role.
-- The signed-in user must have been granted both roles (see 03_roles_and_grants).
--============================================================================

-- Full, unmasked view -------------------------------------------------------
USE ROLE ANALYST_FULL;
USE WAREHOUSE COMPUTE_WH;
SELECT * FROM MASKING_SAMPLE.PUBLIC.CUSTOMERS;

-- Masked view ---------------------------------------------------------------
-- Expected (row ND000):
--   C_ID                *D000
--   DOB                 1975-01-01
--   DRIVERS_LICENSE     ***********2821
--   BANK_ACCOUNT        ************2340
--   CREDIT_CARD_NUMBER  ************3530
--   EMAIL               l*********0@g***l.org
--   PERSONAL_NAME       R***********
--   PERSONAL_PHONE_...  **********
--   PASSPORT_NUMBER     **********
--   EMAIL_V2            **********
USE ROLE ANALYST_MASKED;
USE WAREHOUSE COMPUTE_WH;
SELECT * FROM MASKING_SAMPLE.PUBLIC.CUSTOMERS;
