# Clean data

Seven typed tables built from the synthetic PBS Utah CSVs by `data_sanitization.qmd`.
The same tables are saved twice:

| Folder | Format | For |
|---|---|---|
| `r/` | `.rds` | R |
| `py/` | `.parquet` | Python |

The files are stored with Git LFS. Run `git lfs install` once, then `git lfs pull` after cloning.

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
`constituents_w_memberships`, `unite_payments`, `team_approach_legacy_payments`.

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
- The placeholder `SYN-ORPHAN` (no matching constituent or campaign) is `NA`.
- Columns that held one placeholder value or were empty in the synthetic data were dropped. They are listed in the notebook under "Dropped columns to re-evaluate on real data".
- Rows were removed in one place only: 79 exact duplicate soft credits. Zero-amount payments and rows with no constituent were kept.

## Decisions by table

| Table | Rows | Columns | Main decisions |
|---|---|---|---|
| `officer_portfolios` | 8 | 4 -> 4 | IDs to factor; `capacity`, `rollout_fy` to integer (`NA` = never treated) |
| `cultivation` | 4,000 | 7 -> 7 | `synthetic_id` renamed `constituent_id`; `fiscal_year` integer; four flags to logical; `selected` kept (TRUE here, `NA` after a join means not selected) |
| `soft_credits` | 4,145 -> 4,066 | 9 -> 7 | 79 duplicate rows removed; recipient renamed `constituent_id`; org ID and type to factor; amount numeric, date Date; `credit_gift_type`, `credit_type` dropped (constant) |
| `campaign_codes` | 29,249 | 17 -> 3 | Only `marketing_code`, `campaign_name`, `communication_method` (factor) vary; 12 constant, 1 blank and 1 duplicate column dropped |
| `constituents_w_memberships` | 196,167 | 22 -> 13 | State, giving group, gender, donor class, primary type to factor; age integer; three currency columns numeric; sustainer logical; 9 constant, blank or duplicate columns dropped; the 2 organization rows kept |
| `unite_payments` | 1,722,698 | 13 -> 11 | `donor_id` renamed `constituent_id`; `credit_date` Date; tender, pledge and gift type to factor; amount numeric; `pledge_gift_status` (constant) and `payment_frequency` (repeat of `pledge_gift_type`) dropped; 1,086 zero-amount rows kept |
| `team_approach_legacy_payments` | 1,202,857 | 44 -> 10 | `gift_kind`, `gift_type`, `state` to factor; `gift_date` Date; amount numeric; 33 constant or blank columns and `pledge_time` (copy of `gift_date`) dropped; 216,128 rows with no constituent kept with `NA`; `ta_account_id` is not unique |

## Before you model

- Fiscal years run July to June. Compute them from the date columns.
- Payments have many rows per donor; total them to the donor-year first.
- `age`, `sustainer_pbs_utah` and `major_donor_class_pbs_utah` are snapshots as of the extract date, not history.
- Legacy rows with two constituents are one household gift. Do not unpivot and sum.
- Soft credits recognise giving; they are not extra revenue.

Full detail, with before/after structure and the reason for every change, is in `data_sanitization.qmd`.
