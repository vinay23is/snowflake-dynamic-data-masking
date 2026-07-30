--============================================================================
-- 04_masking_policies.sql
-- Define all masking policies. Policies live in MASKING_SAMPLE.MASKING_POLICIES
-- and are created with ACCOUNTADMIN.
--
-- Design: ANALYST_FULL and ACCOUNTADMIN always see the real value; every other
-- role sees the masked value.
--============================================================================

USE ROLE ACCOUNTADMIN;
USE SCHEMA MASKING_SAMPLE.MASKING_POLICIES;

--------------------------------------------------------------------------------
-- Helper UDF: keep the first and last character of a string, mask the middle.
-- Used by the email policy so the logic is written once and stays readable.
--   "gmail"       -> "g***l"
--   "lmacdwyer10" -> "l*********0"
-- Strings of length <= 2 are returned unchanged (nothing to hide in the middle).
--------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION MASKING_SAMPLE.MASKING_POLICIES.MASK_MIDDLE(s STRING)
    RETURNS STRING
    LANGUAGE SQL
AS
$$
    IFF(s IS NULL OR LENGTH(s) <= 2,
        s,
        LEFT(s, 1) || REPEAT('*', LENGTH(s) - 2) || RIGHT(s, 1))
$$;

--------------------------------------------------------------------------------
-- 1. PERSONAL_PHONE_NUMBER  -- full mask
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.PHONE_NUMBER
    AS (val VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE '**********'
        END;

--------------------------------------------------------------------------------
-- 2. C_ID  -- partial: '*' + last 4 characters   (ND000 -> *D000)
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.C_ID
    AS (val VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE CONCAT('*', RIGHT(val, 4))
        END;

--------------------------------------------------------------------------------
-- 3. DOB  -- keep the year, reset month/day to 01-01  (1975-03-15 -> 1975-01-01)
--    Uses DATE_FROM_PARTS so the result is a real DATE, not a cast-from-string.
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.DOB
    AS (val DATE) RETURNS DATE ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE DATE_FROM_PARTS(YEAR(val), 1, 1)
        END;

--------------------------------------------------------------------------------
-- 4. EMAIL  -- partial, TLD-agnostic
--    lmacdwyer10@gmail.org -> l*********0@g***l.org
--    Splits on '@' and the final '.', so it works for .org/.com/.co.in/etc.
--    (The original hardcoded '.com', which broke on the .org sample data.)
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.EMAIL
    AS (email VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN email
            ELSE
                -- local part
                MASK_MIDDLE(SPLIT_PART(email, '@', 1))
                || '@'
                -- domain name (everything after '@' up to the final dot)
                || MASK_MIDDLE(
                       LEFT(
                           SPLIT_PART(email, '@', 2),
                           LENGTH(SPLIT_PART(email, '@', 2))
                               - LENGTH(SPLIT_PART(SPLIT_PART(email, '@', 2), '.', -1))
                               - 1
                       )
                   )
                || '.'
                -- top-level domain (segment after the final dot)
                || SPLIT_PART(SPLIT_PART(email, '@', 2), '.', -1)
        END;

--------------------------------------------------------------------------------
-- 5. EMAIL_V2  -- full mask (a simpler alternative to the partial email policy)
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.EMAIL_V2
    AS (email VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN email
            ELSE '**********'
        END;

--------------------------------------------------------------------------------
-- 6. CREDIT_CARD_NUMBER  -- show only the last 4 digits
--    Stored as VARCHAR (see 02_table_and_data.sql) so masking keeps the shape.
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.CREDIT_CARD
    AS (val VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE REPEAT('*', GREATEST(LENGTH(val) - 4, 0)) || RIGHT(val, 4)
        END;

--------------------------------------------------------------------------------
-- 7. BANK_ACCOUNT  -- show only the last 4 digits
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.BANK_ACCOUNT
    AS (val VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE REPEAT('*', GREATEST(LENGTH(val) - 4, 0)) || RIGHT(val, 4)
        END;

--------------------------------------------------------------------------------
-- 8. DRIVERS_LICENSE  -- show only the last 4 characters
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.DRIVERS_LICENSE
    AS (val VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE REPEAT('*', GREATEST(LENGTH(val) - 4, 0)) || RIGHT(val, 4)
        END;

--------------------------------------------------------------------------------
-- 9. PASSPORT_NUMBER  -- full mask
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.PASSPORT_NUMBER
    AS (val VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE '**********'
        END;

--------------------------------------------------------------------------------
-- 10. PERSONAL_NAME  -- keep the first character, mask the rest
--------------------------------------------------------------------------------
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.PERSONAL_NAME
    AS (val VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() IN ('ANALYST_FULL', 'ACCOUNTADMIN') THEN val
            ELSE LEFT(val, 1) || REPEAT('*', GREATEST(LENGTH(val) - 1, 0))
        END;
