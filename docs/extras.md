# Extras

Optional variations that don't belong in the main run order but are useful to
know.

## Time-based masking

A policy can key off anything available in SQL, including the clock. This one
shows the real email during even minutes and the masked email during odd
minutes — handy for demoing that a policy is evaluated per query, not baked in
at write time.

```sql
CREATE OR REPLACE MASKING POLICY MASKING_SAMPLE.MASKING_POLICIES.MSK_EMAIL_TIME
    AS (email VARCHAR) RETURNS VARCHAR ->
        CASE
            WHEN MINUTE(CURRENT_TIMESTAMP()) % 2 = 0 THEN email
            ELSE MASKING_SAMPLE.MASKING_POLICIES.MASK_MIDDLE(SPLIT_PART(email, '@', 1))
                 || '@'
                 || MASKING_SAMPLE.MASKING_POLICIES.MASK_MIDDLE(
                        LEFT(SPLIT_PART(email, '@', 2),
                             LENGTH(SPLIT_PART(email, '@', 2))
                                 - LENGTH(SPLIT_PART(SPLIT_PART(email, '@', 2), '.', -1)) - 1))
                 || '.' || SPLIT_PART(SPLIT_PART(email, '@', 2), '.', -1)
        END;
```

## Deciding access by more than role

`CURRENT_ROLE()` is the simplest gate. Real deployments often combine it with:

- `IS_ROLE_IN_SESSION('ANALYST_FULL')` — respects role hierarchy, so a role that
  *inherits* `ANALYST_FULL` also passes.
- `INVOKER_ROLE()` / `INVOKER_SHARE()` — useful with views and shares.
- A lookup/entitlement table joined inside the policy for row-aware decisions.

## Conditional masking

A masking policy can take extra columns as inputs and branch on them, e.g. only
reveal an email when a `consent_flag` column is `TRUE`:

```sql
CREATE OR REPLACE MASKING POLICY email_if_consented
    AS (email VARCHAR, consent BOOLEAN) RETURNS VARCHAR ->
        CASE
            WHEN CURRENT_ROLE() = 'ANALYST_FULL' THEN email
            WHEN consent THEN email
            ELSE '**********'
        END;
-- ALTER TABLE ... MODIFY COLUMN email
--   SET MASKING POLICY email_if_consented USING (email, consent_flag);
```
