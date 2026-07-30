--============================================================================
-- 02_table_and_data.sql
-- Create the CUSTOMERS table and load sample PII records.
--
-- Fixes vs. the original guide:
--   * EMAIL_V2 is part of the table DDL instead of being added later with a
--     TRUNCATE + ALTER dance.
--   * DOB is seeded with real, distinct dates so the year-only masking policy
--     has something meaningful to show (the original relied on the
--     CURRENT_DATE default, which made every DOB identical).
--============================================================================

USE ROLE SYSADMIN;
USE SCHEMA MASKING_SAMPLE.PUBLIC;

CREATE OR REPLACE TABLE CUSTOMERS (
    C_ID                  VARCHAR(15) COLLATE 'en-ci',
    DOB                   DATE DEFAULT CURRENT_DATE,
    DRIVERS_LICENSE       VARCHAR(15) COLLATE 'en-ci',
    BANK_ACCOUNT          VARCHAR(16) COLLATE 'en-ci',
    CREDIT_CARD_NUMBER    VARCHAR(19),   -- stored as text so leading zeros and
                                         -- partial masking are preserved
    EMAIL                 VARCHAR(80),
    PERSONAL_NAME         VARCHAR(80),
    USER_IDENTIFIER       VARCHAR(80),
    PERSONAL_PHONE_NUMBER VARCHAR,
    PASSPORT_NUMBER       VARCHAR(30) COLLATE 'en-ci',
    EMAIL_V2              VARCHAR(80)
);

INSERT INTO CUSTOMERS
    (C_ID, DOB, DRIVERS_LICENSE, BANK_ACCOUNT, CREDIT_CARD_NUMBER,
     EMAIL, PERSONAL_NAME, USER_IDENTIFIER, PERSONAL_PHONE_NUMBER,
     PASSPORT_NUMBER, EMAIL_V2)
VALUES
    ('ND000', '1975-03-15', 'MH1420210062821', '1371971315812340', '1371971315883530',
     'lmacdwyer10@gmail.org',  'Ravi Shastri',    'Ravi Cool', '262-665-9168', '140AWSEDRF567890', 'lmacdwyer10@gmail.org'),
    ('ND222', '1982-07-02', 'MH1420310062199', '2371971315123451', '2371971315883530',
     'ravikumar10@okhdfc.org', 'Teja Shastri',    'Ravi Cool', '262-665-9168', '140AWSEDRF567890', 'ravikumar10@okhdfc.org'),
    ('ND333', '1990-11-23', 'MH1420110063156', '3371971315123452', '3371971315883530',
     'abhishek10@outlook.org', 'Arun Shastri',    'Ravi Cool', '262-665-9168', '140AWSEDRF567890', 'abhishek10@outlook.org'),
    ('ND444', '1968-01-30', 'MH1420110064567', '4371234158123403', '4371971315883530',
     'avinash10@domain.org',   'Avinash Shastri', 'Ravi Cool', '262-665-9168', '140AWSEDRF567890', 'lmacdwyer10@luck.org'),
    ('ND555', '2001-05-09', 'MH1420110056788', '5371971315883534', '5371971315883530',
     'lmacdwyer10@luck.org',   'Cdwer Shastri',   'Ravi Cool', '262-665-9168', '140AWSEDRF567890', 'lmkumar10@un.org'),
    ('ND666', '1995-09-17', 'MH1420110061111', '6371971315883535', '6371971315883530',
     'lmkumar10@un.org',       'Ravi Kumar',      'Ravi Cool', '262-665-9168', '140AWSEDRF567890', 'avinash@gmail.com');

-- Inspect the table definition and rows.
SELECT GET_DDL('table', 'MASKING_SAMPLE.PUBLIC.CUSTOMERS');
SELECT * FROM MASKING_SAMPLE.PUBLIC.CUSTOMERS;
