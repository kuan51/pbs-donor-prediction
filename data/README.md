# Clean data

Nine typed tables built from the synthetic PBS Utah CSVs by `data_sanitization.qmd`.
The same tables are saved twice:

| Folder | Format | For |
|---|---|---|
| `r/` | `.rds` | R |
| `py/` | `.parquet` | Python |

The tables are not in this repo: the course says not to put project data on GitHub. Build them on your computer with `quarto render data/data_sanitization.qmd` (see the setup steps in the main README). Git ignores `r/` and `py/`, so they are never committed.

## Load a table

R:

```r
unite_payments <- readRDS("data/r/unite_payments.rds")
```

Python (needs `pandas` and `pyarrow`):

```python
import pandas as pd
unite_payments = pd.read_parquet("data/py/unite_payments.parquet")
```

Table names: `officer_portfolios`, `cultivation`, `soft_credits`, `campaign_codes`,
`constituents_w_memberships`, `unite_payments`, `team_approach_legacy_payments`,
`campaign_members`, `passport_viewing`.

## Types

| In R | In the Parquet file | In pandas |
|---|---|---|
| factor | string | text; use `.astype("category")` if you want categories |
| Date | date | `datetime64` |
| logical | boolean | `bool` (nullable if the column has NA) |
| integer / numeric | int32 / double | `Int32` / `float64` |
| character | string | text |

## Rules applied to every table

- Column names are `snake_case` (`Constituent ID` -> `constituent_id`).
- Blank cells are `NA`.
- The constituent key is named `constituent_id` in every table (`constituent_id_1`, `constituent_id_2` in the legacy payments).
- The placeholder `SYN-ORPHAN` (no matching constituent) appears only on planted copies, which are removed. No clean table holds it.
- Columns that held one placeholder value or were empty in the synthetic data were dropped. They are listed in the notebook under "Dropped columns".
- Rows were removed in three tables only: 79 exact duplicate and 113 planted soft credits, 36,044 planted copies of real Unite payments, and 216,128 copies of real legacy payments. The data's author confirmed on Oct 8, 2026 that every planted row is a copy, not a gift.

## Decisions by table

| Table | Rows | Columns | Main decisions |
|---|---|---|---|
| `officer_portfolios` | 8 | 4 -> 4 | IDs to factor; `capacity`, `rollout_fy` to integer (`NA` = never treated) |
| `cultivation` | 4,000 | 7 -> 7 | `synthetic_id` renamed `constituent_id`; `fiscal_year` integer; four flags to logical; `selected` kept (TRUE here, `NA` after a join means not selected) |
| `soft_credits` | 4,145 -> 3,953 | 9 -> 7 | 79 duplicate rows and 113 planted copies of real credits removed (79 with no recipient, 34 with a zero amount), so every credit has a recipient and a positive amount; recipient renamed `constituent_id`; org ID and type to factor; amount numeric, date Date; `credit_gift_type`, `credit_type` dropped (constant) |
| `campaign_codes` | 29,249 | 17 -> 3 | Only `marketing_code`, `campaign_name`, `communication_method` (factor) vary; 12 constant, 1 blank and 1 duplicate column dropped |
| `constituents_w_memberships` | 196,167 | 22 -> 13 | State, giving group, gender, donor class, primary type to factor; age integer; three currency columns numeric; sustainer logical; 9 constant, blank or duplicate columns dropped; the 2 organization rows kept |
| `unite_payments` | 1,722,698 -> 1,686,654 | 13 -> 11 | 36,044 planted copies of real payments removed (33,733 with no donor, 1,225 with no campaign code, 1,086 with a zero amount), so every payment has a donor, a campaign code and a positive amount; the no-donor copies are the same payment recorded twice (confirmed by the data's author, Oct 8, 2026); `donor_id` renamed `constituent_id`; `credit_date` Date; tender, pledge and gift type to factor; amount numeric; `pledge_gift_status` (constant) and `payment_frequency` (repeat of `pledge_gift_type`) dropped |
| `team_approach_legacy_payments` | 1,202,857 -> 986,729 | 44 -> 10 | 216,128 rows with no constituent removed: each repeated a row that has one, field for field, and is the same gift recorded twice (confirmed by the data's author, Oct 8, 2026); every row now has a constituent and `source_code` is unique; `gift_kind`, `gift_type`, `state` to factor; `gift_date` Date; amount numeric; 33 constant or blank columns and `pledge_time` (copy of `gift_date`) dropped; `ta_account_id` is not unique |
| `campaign_members` | 5,233,404 | 8 -> 5 | `responded` to logical; `responded_date`, `campaign_start_date` to Date; `campaign_name` (copy of `campaign_codes`), `response_type` (repeat of `responded`) and `indirect_response` (constant) dropped; 56,689 repeat solicitations kept; no key |
| `passport_viewing` | 444,741 | 5 -> 5 | `fiscal_year`, `titles_viewed` to integer; `genre` to factor; `mean_percent_watched` numeric (0 to 1); one row per constituent, fiscal year and genre |

## Before you model

- Fiscal years run July to June. Compute them from the date columns.
- Payments have many rows per donor; total them to the donor-year first.
- `age`, `sustainer_pbs_utah` and `major_donor_class_pbs_utah` are snapshots as of the extract date, not history.
- Legacy rows with two constituents are one household gift. Do not unpivot and sum.
- Soft credits recognise giving; they are not extra revenue.
- `campaign_members.responded` and `responded_date` are built from that year's payments. Using them to predict giving in the same year leaks the answer.
- `campaign_members.campaign_start_date` is always July 1. It marks the fiscal year (year + 1), not a contact date.
- No `passport_viewing` rows for a constituent-year can mean no account, no consent, or no viewing. It is not the same as "watched nothing".

Full detail, with before/after structure and the reason for every change, is in `data_sanitization.qmd`.
