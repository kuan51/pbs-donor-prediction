# Exploratory Data Analysis: Group Summary
Ian Christiansen, Helen He, Phan Chung, Rex Linder
2026-10-06

## About this summary

Each of us explored the synthetic PBS Utah data on our own. This page
puts the findings in one place and names who reported each one. The
first three tables are computed from the clean tables in `data/r` when
the page renders; the last table’s numbers come from re-running each
analysis on those tables and are typed in. Where our numbers differ, the
last section says why. The full analyses:

- Ian Christiansen: `team/IanChristiansen/pbs_utah_eda.qmd` (R)
- Helen He: `team/yutong_he/Yutong_He_Individual_EDA.qmd` (R with
  DuckDB)
- Phan Chung: `team/PhanChung/EDA_PhanC.ipynb` (Python)
- Rex Linder: `team/rex/eda.qmd` (R)

The project asks who gives \$1,200 to \$25,000 in a fiscal year (July to
June). This page counts giving per **person** per fiscal year: a
person’s own payments, plus soft credits, plus legacy gifts, with the
two organization accounts left out. The range includes exactly \$1,200
and excludes years above \$25,000. The problem statement speaks of
households; we count people because couples in this data look like
random pairs who give like strangers (inferred), and counting a couple
as one household changes the range in only one of the thirteen years
FY2014-FY2026, by one household (FY2026: 128 households against 127
people; finding 62 of Rex’s notebook).

## The data

| table                         |      rows | columns | fiscal_years  |
|:------------------------------|----------:|--------:|:--------------|
| constituents_w_memberships    |   196,167 |      13 |               |
| unite_payments                | 1,686,654 |      11 | FY2021-FY2026 |
| team_approach_legacy_payments | 1,202,857 |      10 | FY1984-FY2020 |
| soft_credits                  |     4,066 |       7 | FY2021-FY2026 |
| campaign_members              | 5,233,404 |       5 | FY2021-FY2026 |
| campaign_codes                |    29,249 |       3 |               |
| passport_viewing              |   444,741 |       5 | FY2021-FY2026 |
| cultivation                   |     4,000 |       7 | FY2022-FY2025 |
| officer_portfolios            |         8 |       4 |               |

The nine clean tables

Legacy payments (FY1984-FY2020) and Unite payments (FY2021-FY2026) are
two recording systems with no overlap. Payment counts and months change
at the switch; yearly totals continue across. Before FY1999 the records are
thin. Giving per person per fiscal year has 572,487 rows.

## What we found

### 1. The range is rare, and yearly totals sit on fixed amounts

| fiscal_year | givers | median_total | people_in_range | share_in_range | with_a_soft_credit | only_with_the_credit | above_25000 |
|:---|---:|---:|---:|:---|---:|---:|---:|
| 2014 | 17,975 | 23 | 75 | 0.42% | 0 | 0 | 1 |
| 2015 | 16,985 | 57 | 85 | 0.50% | 0 | 0 | 0 |
| 2016 | 16,327 | 60 | 74 | 0.45% | 0 | 0 | 0 |
| 2017 | 19,830 | 60 | 86 | 0.43% | 0 | 0 | 1 |
| 2018 | 22,119 | 60 | 139 | 0.63% | 0 | 0 | 0 |
| 2019 | 25,178 | 60 | 121 | 0.48% | 0 | 0 | 3 |
| 2020 | 28,069 | 60 | 128 | 0.46% | 0 | 0 | 4 |
| 2021 | 30,961 | 60 | 116 | 0.37% | 103 | 91 | 2 |
| 2022 | 31,300 | 60 | 102 | 0.33% | 102 | 94 | 0 |
| 2023 | 33,322 | 60 | 114 | 0.34% | 114 | 108 | 0 |
| 2024 | 32,867 | 60 | 82 | 0.25% | 78 | 77 | 1 |
| 2025 | 32,972 | 60 | 84 | 0.25% | 84 | 82 | 2 |
| 2026 | 38,350 | 61 | 127 | 0.33% | 127 | 120 | 2 |

Givers and people in the \$1,200 to \$25,000 range by fiscal year. The
last three columns count soft credits and years above the range

- In FY2014-FY2026, 74 to 139 people a year are in the range, 0.25% to
  0.63% of a year’s givers; 127 in FY2026. The median yearly total is
  \$60 in every year from FY2016 to FY2025 (\$61 in FY2026). Ian, Helen
  and Rex each found the target this rare (Ian: 632 donor-years at
  \$1,200 or more in FY2021-FY2026, 0.32%; Helen: 0.26% to 0.39% a
  year); Phan’s counts show it too (86 to 132 a year), though his rate
  column prints as 0.00.
- FY2026, the last year, is bigger: 16.3% more givers and 28.5% more
  dollars than FY2025, and 127 people in the range against 84 (Rex).
- Payments are small: the median Unite payment is \$6 (Phan, Rex). Of
  the 383 payments of \$1,200 or more, 346 are the two organizations’
  payments behind soft credits (Rex); a person’s own largest payment is
  \$11,142 (Ian).
- Yearly totals come from a short menu (Rex): a year without monthly
  payments is a whole dollar from \$5 to \$74 or from \$251 to \$298,
  exactly \$250, \$600, \$1,200 or \$2,000, or above \$2,000, and never
  in between; most sustainer-years are a whole number of the monthly
  amount. Every year between \$1,200 and \$1,999 is exactly \$1,200. Ian
  saw these fixed totals as spikes in his histogram.
- A year above \$25,000 happens 0 to 4 times a year (32 person-years
  since FY1984) and is outside the range (Rex).

### 2. Soft credits decide the range in the Unite years

- In FY2026 all 127 people in the range have a soft credit, and 120
  would be under \$1,200 without it (table above). Helen found that
  about 90% to 94% of her target cases in FY2022-FY2026 reach \$1,200
  only with the credit; her cases include the two organizations and a
  stand-in donor made of copies, and for people in the range it is 92%
  to 98% (table above).
- Donor-years with no direct payment, giving only through a soft credit,
  reach \$1,200 most often: 148 of 1,036 (14.3%) in FY2021-FY2026 (Ian).
- A soft credit hands on a gift that one of the two organization
  accounts paid. Their payments and the credits are the same \$1.8
  million, so counting both double counts it (Helen, Rex).
- Reaching the range in the Unite years is mostly a credit arriving, and
  staying is the credit coming again (Rex). The credit is part of the
  total, so this shows how a total is built.

### 3. Giving one year goes with giving the next

| level          | Unite years, FY2021-FY2025 | legacy years, FY2014-FY2019 |
|:---------------|:---------------------------|:----------------------------|
| \$1-249        | 35 of 150,814 (0.02%)      | 20 of 110,253 (0.02%)       |
| \$250-599      | 63 of 8,778 (0.72%)        | 45 of 6,575 (0.68%)         |
| \$600-1,199    | 167 of 1,327 (12.58%)      | 164 of 1,001 (16.38%)       |
| \$1,200-25,000 | 214 of 498 (42.97%)        | 391 of 580 (67.41%)         |
| above \$25,000 | 1 of 5 (20.00%)            | 5 of 5 (100.00%)            |

In the range the next year, by this year’s level (person-years; the
switch year FY2020 left out)

- People in the range stay in it the next year 43.0% of the time in the
  Unite years (67.4% in the legacy years). From \$600-1,199 it is 12.6%;
  below \$600, under 1%. Helen found the same (43.6% and 12.9%). Ian’s
  rates are higher (49.66% from \$1,200 or more, 14.8% from \$500-1,199)
  because his table counts only people who also gave the next year: 435
  of the 503 person-years at \$1,200 or more in FY2021-FY2025 did, and
  his 216 repeats are 42.9% of all 503.
- Over every constituent the rate is about 0.05% a year, against 0.31%
  among people who gave the year before (Helen). About 94% of the people
  at \$1,200 or more gave the year before (Helen: 495 of 524 target
  cases in FY2022-FY2026, 10 of them the organizations’ years; Rex: 480
  of 509 people in the range).
- Beyond last year (Rex): at \$600-1,199, people who were in the range
  in an earlier year are in it the next year three to six times as often as people who
  never were. Of the 127 people in the FY2026 range, none is a
  first-time giver and 81 were in the range before.

### 4. Many fields are built from the same year’s giving

- Six constituent fields restate giving through FY2026 (Rex):
  `sustainer_pbs_utah`, `annual_giving_group`,
  `major_donor_class_pbs_utah`, `lifetime_uofu_fundraising`,
  `prospect_committed_giving_amount_uofu` and `previous_fy_uofu_cash`.
  Ian, Helen and Phan each flagged `major_donor_class_pbs_utah` as an
  end-of-data snapshot (Helen and Phan also `sustainer_pbs_utah` and
  age), and Helen found it encodes the outcome: every FY2026
  Director (66) and Broadcaster (63) gave \$1,200 or more that year.
- `responded` in the campaign table is computed from payments on the
  same code in the same year (Helen, Rex). Who has solicitation rows,
  Passport rows or a cultivation row follows the same year’s giving
  (Rex).
- Payment counts measure the recording system, not the donor: most Unite
  sustainers make 11 `Recurring` payments and one `Outright` payment a
  year (Rex). Ian found the payment count’s relation to the target is
  not steady.

### 5. Solicitations, responses and Passport add little once last year’s giving is known

- On their own, Passport viewing and campaign responses the year before
  go with the target the next year (Helen: 0.155% against 0.042% with
  and without Passport rows; 0.325% against 0.093% with and without a
  response).
- Among people at \$600-1,199 the year before, the level from which
  people reach the range, solicitations, responses, Passport viewing and
  a spouse’s giving show no gap beyond chance (Rex). Cultivation contact
  does (section 6).

### 6. Cultivation is a designed experiment

- Eight portfolios select 125 donors a year in FY2022-FY2025, and 94 are
  contacted and 31 held out in every portfolio-year. Portfolios adopt
  the program in stages, two each in FY2023, FY2024 and FY2025, while
  P07 (rollout FY2026) and P08 (no rollout year) never adopt in the data
  (Phan, Rex). Ian and Helen counted the totals: 3,008 contacted and 992
  held out of 4,000 rows.
- In the selection year contacted and held-out people give alike, with a
  median of \$250 in both groups, 51.1% and 51.4% at \$250 or more
  (Ian).
- No selected person reaches \$1,200 in the selection year (Ian, Helen):
  3,999 of the 4,000 selected rows gave that year, all under \$1,200
  (Rex).
- The next year, contacted people in adopted portfolios reach \$1,200
  more often than held-out people (85 of 1,128, 7.5%, against 10 of 372,
  2.7%, of whom 8 are in the range), and the gap rests on those few
  held-out people (Rex). Among people at \$600 the year before, 20.8% of
  contacted, 8.8% of held-out and 1.9% of unselected people are in the
  range (Rex).

### 7. Who a person is goes with giving mostly through when they first gave

- Ian found that people of `Unknown` gender reach \$1,200 far less often
  (0.09% against 0.45% and 0.42%), and that the `Friends` type reaches
  it more often than `Donors` (0.61% against 0.15%).
- Both fields mark when a person first gave (Rex): `Unknown` gender is
  62.5% to 73.1% of each first-gift year from FY2021, against 4.6% to
  23.3% for FY1999 to FY2020, and `Friends` are almost absent from
  FY2021 on. Among people who first gave in the same year, age, gender,
  state and type show no gap at the 5% level (the closest is age, p =
  0.10), and zip none within the same era.

### 8. Households and legacy gifts

- Couples look like random pairs inside a state (inferred) and give like
  strangers (Rex).
- A legacy gift lists at most two constituents, and the second is always
  the first’s spouse (Rex). Phan counted seven `constituent_id` columns
  in the raw file; five of them are always blank.
- Helen found that any linked legacy history (before FY2021) goes with a
  higher FY2021 rate (0.103% against 0.008%).

### 9. Data quality

- The raw Unite file holds 36,044 planted copies of real payments:
  33,733 with no donor, 1,225 with an unknown code and 1,086 with a zero
  amount. Ian and Phan found the rows with no donor, Phan the unknown
  codes, and Ian and Helen the zero amounts; the clean table removes all
  of them (PR \#3).
- The legacy table holds 216,128 rows with no constituent (Helen, Phan),
  each a copy of a real row (Rex). Draft PR \#4 removes them, pending
  the data owner’s answer. Soft credits held 79 exact duplicate rows
  (Ian, Phan; removed) and still hold 113 planted rows that drop out of
  person-level giving (Rex).
- Legacy `source_code` matches no campaign code (Phan, Rex). Constant
  and blank columns are dropped in cleaning. First recorded gifts pile
  up in FY1999 (Rex).

## Differences between our numbers, and why

| analysis | data_read | main_difference | effect |
|:---|:---|:---|:---|
| Ian | raw CSVs | Keeps 1,221 of the 1,225 no-code Unite copies (the other 4 are organization payments he leaves out); no \$25,000 cap; next-year rates counted only over people who gave again | Payment counts and some bins shift slightly; no \$1,200 count changes (632 at \$1,200 or more against 625 in the range). Next-year rates are higher (49.66% against 43.0%) because 68 of the 503 person-years at \$1,200 or more, whose person gave nothing the next year, are not in his base |
| Helen | clean tables before PR \#3 | Old Unite table; the two organizations counted as donors; no \$25,000 cap | 3 extra donors a year at \$1,200 or more, none of them a person: one stand-in donor made of the copies, and the two organizations (86 to 132 against 82 to 127 people in the range) |
| Phan | raw CSVs | Keeps the 33,733 no-donor copies (as one stand-in donor) and the 1,225 no-code copies; counts the two organizations as donors and their \$1.8 million twice; no \$25,000 cap | Unite totals \$447,530 higher (\$433,233 of no-donor and \$14,297 of no-code copies); 3 extra \$1,200 crossers a year (the stand-in and the two organizations) |
| Rex | clean tables (current) | Person-level, organizations out, range capped at \$25,000 | The numbers on this page |

The four analyses: what each read and how that moves its numbers

None of these differences reverses a finding above. They move each
year’s \$1,200 count by 0 to 5; Phan’s Unite totals are \$447,530 higher
and count the organizations’ \$1.8 million twice; Ian’s next-year rates
are higher because his base leaves out people who stopped giving. We
re-ran each analysis’s key numbers on the current clean tables to find
these causes.

## Open questions for PBS Utah

- Are the copied rows (Unite no-donor rows, legacy rows with no
  constituent) repeats of a gift, or meant as extra anonymous gifts?
- Should the 113 planted soft-credit rows be dropped from the clean
  table?
- Is the group of interest every constituent, or only people who gave
  the year before? 480 of the 509 person-years in the range in
  FY2022-FY2026 gave the year before (Helen, Rex).
- Were the solicitation and cultivation lists drawn before or after the
  year’s giving was known?
- Do credits from `SYN-ORG-DAF` recur by design? Among people at
  \$600-1,199 with a credit, 62.9% of those whose credit came through it
  get a credit again the next year, against 29.1% through `SYN-ORG-SOFT`
  (Rex).
- Did the 17,218 people first recorded in FY1999 give earlier?

The individual analyses also hold recommendations for the modeling phase
(time-based validation, metrics for a rare outcome, which fields to
leave out). This summary keeps to what the data show.
