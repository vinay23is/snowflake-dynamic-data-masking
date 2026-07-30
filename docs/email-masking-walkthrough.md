# Email masking — how the partial policy is built

Goal: turn a real address into a partially masked one that keeps just enough
shape to be recognizable but hides the identifying characters.

```
lmacdwyer10@gmail.org   ->   l*********0@g***l.org
```

The rule is: **keep the first and last character of each word, mask the middle,
and keep the top-level domain (`.org`, `.com`, `.co.in`, …) intact.**

## The building block: `MASK_MIDDLE`

Everything rests on one small SQL UDF (defined in
[`sql/04_masking_policies.sql`](../sql/04_masking_policies.sql)):

```sql
MASK_MIDDLE(s) =
    IFF(s IS NULL OR LENGTH(s) <= 2,
        s,
        LEFT(s, 1) || REPEAT('*', LENGTH(s) - 2) || RIGHT(s, 1))
```

| input         | output        |
| ------------- | ------------- |
| `lmacdwyer10` | `l*********0` |
| `gmail`       | `g***l`       |
| `un`          | `un`          |

## Splitting the address

| piece            | expression                                              | for `lmacdwyer10@gmail.org` |
| ---------------- | ------------------------------------------------------- | --------------------------- |
| local part       | `SPLIT_PART(email, '@', 1)`                             | `lmacdwyer10`               |
| domain           | `SPLIT_PART(email, '@', 2)`                             | `gmail.org`                 |
| top-level domain | `SPLIT_PART(domain, '.', -1)`                           | `org`                       |
| domain name      | `LEFT(domain, LEN(domain) - LEN(tld) - 1)`             | `gmail`                     |

`SPLIT_PART(..., -1)` counts from the **end**, so this returns the last segment
regardless of how many dots the domain has. That is the key fix over the
original guide, which hardcoded `.com` in a `REPLACE(...)` and therefore
computed the wrong mask length for the `.org` sample data.

## Putting it together

```sql
MASK_MIDDLE(local) || '@' || MASK_MIDDLE(domain_name) || '.' || tld
```

```
l*********0  @  g***l  .  org
```

## Why a UDF instead of one giant expression?

The original one-liner repeated the same `SUBSTR(... CHARINDEX('@', email) ...)`
sub-expressions many times, which made it hard to read and easy to get wrong
(it also contained a `charindex(''@, ...)` typo). Extracting `MASK_MIDDLE`
means the "keep first + last, mask the middle" logic is written once and reused
for both the local part and the domain name.
