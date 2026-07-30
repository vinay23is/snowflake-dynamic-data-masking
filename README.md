# Snowflake Dynamic Data Masking

A hands-on, runnable reference for protecting PII in Snowflake with
[dynamic data masking](https://docs.snowflake.com/en/user-guide/security-column-ddm-intro).
The same `CUSTOMERS` table is served two ways from a single query, decided
entirely by the caller's role:

| Column                  | `ANALYST_FULL` sees      | `ANALYST_MASKED` sees   | Policy style      |
| ----------------------- | ------------------------ | ----------------------- | ----------------- |
| `C_ID`                  | `ND000`                  | `*D000`                 | keep last 4       |
| `DOB`                   | `1975-03-15`             | `1975-01-01`            | year only         |
| `DRIVERS_LICENSE`       | `MH1420210062821`        | `***********2821`       | keep last 4       |
| `BANK_ACCOUNT`          | `1371971315812340`       | `************2340`      | keep last 4       |
| `CREDIT_CARD_NUMBER`    | `1371971315883530`       | `************3530`      | keep last 4       |
| `EMAIL`                 | `lmacdwyer10@gmail.org`  | `l*********0@g***l.org` | partial, TLD-safe |
| `EMAIL_V2`              | `lmacdwyer10@gmail.org`  | `**********`            | full mask         |
| `PERSONAL_NAME`         | `Ravi Shastri`           | `R***********`          | keep first        |
| `PERSONAL_PHONE_NUMBER` | `262-665-9168`           | `**********`            | full mask         |
| `PASSPORT_NUMBER`       | `140AWSEDRF567890`       | `**********`            | full mask         |

The data never changes on disk — masking is applied at query time based on
`CURRENT_ROLE()`.

## How it works

```
                 SELECT * FROM CUSTOMERS
                          │
                          ▼
        ┌─────────────────────────────────┐
        │  Masking policy evaluated per    │
        │  column using CURRENT_ROLE()     │
        └─────────────────────────────────┘
           │                          │
  role = ANALYST_FULL        any other role
           │                          │
           ▼                          ▼
     real values               masked values
```

Policies live in a dedicated `MASKING_SAMPLE.MASKING_POLICIES` schema, separate
from the data in `MASKING_SAMPLE.PUBLIC`, and are attached to columns with
`ALTER TABLE … MODIFY COLUMN … SET MASKING POLICY`.

## Prerequisites

- A Snowflake account where you can use `ACCOUNTADMIN` / `SECURITYADMIN`
  (needed to create policies, roles, and grants).
- A warehouse. The scripts use `COMPUTE_WH` (Snowflake's default trial
  warehouse); change the name if yours differs.

## Quickstart

Run the scripts in order in a Snowflake worksheet or via
[SnowSQL](https://docs.snowflake.com/en/user-guide/snowsql). Before running
`03`, set the `demo_user` variable to your Snowflake login name.

```text
sql/01_setup.sql              -- database, schemas, warehouse
sql/02_table_and_data.sql     -- CUSTOMERS table + sample rows
sql/03_roles_and_grants.sql   -- ANALYST_FULL / ANALYST_MASKED + grants
sql/04_masking_policies.sql   -- all masking policies (+ MASK_MIDDLE helper)
sql/05_apply_policies.sql     -- attach policies to columns
sql/06_validate.sql           -- SELECT under each role and compare
```

Optional:

```text
sql/07_tag_based_masking.sql  -- same result via tag-based masking
sql/99_teardown.sql           -- drop everything the demo created
```

With SnowSQL:

```bash
snowsql -a <account> -u <user> -f sql/01_setup.sql
snowsql -a <account> -u <user> -f sql/02_table_and_data.sql
# ... and so on
```

## Repository layout

```
.
├── README.md
├── LICENSE
├── sql/
│   ├── 01_setup.sql
│   ├── 02_table_and_data.sql
│   ├── 03_roles_and_grants.sql
│   ├── 04_masking_policies.sql
│   ├── 05_apply_policies.sql
│   ├── 06_validate.sql
│   ├── 07_tag_based_masking.sql
│   └── 99_teardown.sql
└── docs/
    ├── email-masking-walkthrough.md   # how l*********0@g***l.org is built
    └── extras.md                      # time-based & conditional masking
```

## Two ways to attach a policy

1. **Column-level** (`05_apply_policies.sql`) — bind a policy directly to a
   column. Explicit and easy to audit.
2. **Tag-based** (`07_tag_based_masking.sql`) — attach a policy to a *tag*, then
   tag columns. Any column carrying the tag is masked automatically, which
   scales better across many tables. See
   [tag-based masking policies](https://docs.snowflake.com/en/user-guide/tag-based-masking-policies).

## Notes on the implementation

- **Email masking is TLD-agnostic.** It splits on `@` and on the *final* dot
  (`SPLIT_PART(domain, '.', -1)`), so `.org`, `.com`, `.co.in`, etc. all work.
  See [docs/email-masking-walkthrough.md](docs/email-masking-walkthrough.md).
- **`DOB` returns a real `DATE`** via `DATE_FROM_PARTS(YEAR(val), 1, 1)` rather
  than concatenating a string and relying on an implicit cast.
- **Card / account numbers are stored as `VARCHAR`** so partial masking keeps
  the number's shape (and any leading zeros) instead of being forced through
  numeric arithmetic.
- **A user needs the role to test it.** Masking is decided by `CURRENT_ROLE()`,
  so grant `ANALYST_FULL` / `ANALYST_MASKED` to your login and `USE ROLE`
  between the two `SELECT`s in `06_validate.sql`.

## License

[MIT](LICENSE)
