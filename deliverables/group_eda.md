# Exploratory Data Analysis
Ian Christiansen, Helen He, Phan Chung, Rex Linder
2026-10-06

## The question

PBS Utah lost about \$230,000 a year in federal funding in 2026 and
wants to find more donors who give **\$1,200 to \$25,000 in a fiscal
year** (July to June), a range it struggles to reach
(`deliverables/business_problem_statement.md`). This notebook is our
joint exploration of the synthetic PBS Utah data for that question.
Every number about the data is computed from the nine clean tables in
`data/r` when the page renders; the few that are not name their source.

We count giving per **person** per fiscal year: a person’s own payments,
plus soft credits, plus legacy gifts, with the two organization accounts
and unlinked rows left out. The range includes exactly \$1,200 and
excludes years above \$25,000. The problem statement speaks of
households. We count people because couples in this data look like
random pairs who give like strangers (section 8, inferred), and counting
a couple as one household changes the yearly count in the range in 1 of
the 13 years FY2014-FY2026, by at most 1 (FY2026: 128 households against
127 people).

## In brief

- People in the range are rare: 74 to 139 a year in FY2014-FY2026, or
  0.25% to 0.63% of each year’s givers.
- In the Unite years (FY2021-FY2026) most people in the range reach it
  only with a soft credit. In FY2026, 120 of the 127 people in the range
  would be under \$1,200 without one.
- Last year’s giving goes with this year’s. In the Unite years 43.0% of
  people in the range are in it again the next year, against 12.6% of
  people at \$600-1,199 and 0.72% or less of people below \$600.
- Many fields and tables are built from the same year’s giving.
- Among people at \$600-1,199 the year before, solicitations, responses,
  Passport viewing and a spouse’s giving show no gap beyond chance. The
  cultivation list does.
- Gender and constituent type go with the range mostly through the year
  a person first gave. Within the same first-gift year, age, gender,
  state and type show no gap beyond chance, and neither do Utah zips
  within the same era.
- The raw files hold copied and planted rows, and the data hold two
  recording systems that meet between FY2020 and FY2021.

## The data

| Table                         |      Rows | Columns | Fiscal years  |
|:------------------------------|----------:|--------:|:--------------|
| constituents_w_memberships    |   196,167 |      13 |               |
| unite_payments                | 1,686,654 |      11 | FY2021-FY2026 |
| team_approach_legacy_payments |   986,729 |      10 | FY1984-FY2020 |
| soft_credits                  |     3,953 |       7 | FY2021-FY2026 |
| campaign_members              | 5,233,404 |       5 | FY2021-FY2026 |
| campaign_codes                |    29,249 |       3 |               |
| passport_viewing              |   444,741 |       5 | FY2021-FY2026 |
| cultivation                   |     4,000 |       7 | FY2022-FY2025 |
| officer_portfolios            |         8 |       4 |               |

The nine clean tables

Legacy payments (FY1984-FY2020) and Unite payments (FY2021-FY2026) are
two recording systems with no overlap, and they record payments
differently. Payment rows per payer change from 3.9 in FY2020 to 7.6 in
FY2021, and 75.4% of legacy payment rows (FY2016-FY2020) fall in July to
November, against 44.9% of Unite rows (FY2022-FY2025). Giving continues
across the switch
(<a href="#fig-years" class="quarto-xref">Figure 1</a>): 74.7% of FY2020
givers gave again in FY2021, against 72.5% the year before and 75.1% the
year after. Before FY1999 the records are thin: 62 people gave in
FY1998, and FY1999 holds the first recorded gift of 17,218 people.
Giving per person per fiscal year has 572,487 rows.

<div id="fig-years">

<img src="group_eda_figures/fig-years-1.png"
data-fig-alt="Two bar charts by fiscal year, FY1984 to FY2026: people who gave, and dollars given. Both are small before FY1999 and continue across the switch between FY2020 and FY2021."
alt="Two bar charts by fiscal year, FY1984 to FY2026: people who gave, and dollars given. Both are small before FY1999 and continue across the switch between FY2020 and FY2021." />

Figure 1: People who gave and dollars given in each fiscal year. The
dashed line marks the switch from legacy to Unite payments.

</div>

## 1. The range is rare, and many yearly totals are fixed amounts

We start with the outcome itself: how many people are in the range each
year.

| Fiscal year | Givers | Median yearly total | In the range | Share in the range | Above \$25,000 |
|:---|---:|:---|---:|:---|---:|
| FY2014 | 17,975 | \$23 | 75 | 0.42% | 1 |
| FY2015 | 16,985 | \$57 | 85 | 0.50% | 0 |
| FY2016 | 16,327 | \$60 | 74 | 0.45% | 0 |
| FY2017 | 19,830 | \$60 | 86 | 0.43% | 1 |
| FY2018 | 22,119 | \$60 | 139 | 0.63% | 0 |
| FY2019 | 25,178 | \$60 | 121 | 0.48% | 3 |
| FY2020 | 28,069 | \$60 | 128 | 0.46% | 4 |
| FY2021 | 30,961 | \$60 | 116 | 0.37% | 2 |
| FY2022 | 31,300 | \$60 | 102 | 0.33% | 0 |
| FY2023 | 33,322 | \$60 | 114 | 0.34% | 0 |
| FY2024 | 32,867 | \$60 | 82 | 0.25% | 1 |
| FY2025 | 32,972 | \$60 | 84 | 0.25% | 2 |
| FY2026 | 38,350 | \$61 | 127 | 0.33% | 2 |

Givers and people in the \$1,200 to \$25,000 range by fiscal year

- In FY2014-FY2026, 74 to 139 people a year are in the range, or 0.25%
  to 0.63% of each year’s givers; 127 are in it in FY2026. The median
  yearly total is \$60 in every year from FY2016 to FY2025 (\$61 in
  FY2026).
- FY2026, the last year, is larger: 16.3% more givers and 28.5% more
  dollars than FY2025, and 127 people in the range against 84.
- Payments are small: the median Unite payment is \$6. Of the 383
  payments of \$1,200 or more, 346 are the two organizations’ payments
  behind soft credits, and a person’s own largest Unite payment is
  \$11,142.
- Yearly totals come from a short list of amounts
  (<a href="#fig-totals" class="quarto-xref">Figure 2</a>). Without
  monthly payments, a total is a whole dollar amount from \$5 to \$74 or
  from \$251 to \$298, exactly \$250, \$600, \$1,200 or \$2,000, or
  above \$2,000, with 0 exceptions. Of sustainer-years, 93.4% are a
  whole number of the monthly amount. Every total from \$1,200 to
  \$1,999 is exactly \$1,200 (0 exceptions).
- A year above \$25,000 happens 0 to 4 times a year (32 person-years
  since FY1984) and is outside the range.

<div id="fig-totals">

<img src="group_eda_figures/fig-totals-1.png"
data-fig-alt="Spike chart of yearly totals, both axes on log scales. The most common totals are $5 and $60. The spikes at $600, $1,200 and $2,000 stand well above the totals near them, and totals above $2,000 are rare."
alt="Spike chart of yearly totals, both axes on log scales. The most common totals are $5 and $60. The spikes at $600, $1,200 and $2,000 stand well above the totals near them, and totals above $2,000 are rare." />

Figure 2: Every yearly total that occurs, and how many person-years have
it (both axes on a log scale).

</div>

## 2. Soft credits decide the range in the Unite years

The fixed amounts tell us how a total is made. In the Unite years, the
part that takes a total to \$1,200 or more is most often a soft credit.

- In FY2026, 127 of the 127 people in the range have a soft credit, and
  120 would be under \$1,200 without it. In each Unite year 78.4% to
  97.6% of the people in the range reach it only with the credit
  (<a href="#fig-credit" class="quarto-xref">Figure 3</a>).
- Of person-years with a credit and no payment of their own, 145 of
  1,036 (14.00%) are in the range (FY2021-FY2026), against 15.87% of
  those with both and 0.01% of those with own payments only.
- A soft credit passes on a gift that one of the two organization
  accounts paid. Their payments total \$1,802,435 and the credits
  \$1,802,435, so adding both counts the same gifts twice.
- Of the 294 times a person enters the range in FY2022-FY2026 from under
  \$1,200, 232 would reach \$1,200 on the change in their soft credit
  alone. Of people in the range in FY2021-FY2025, 214 of 289 (74.0%)
  with a credit the next year are in the range again, against 0 of 209
  (0.0%) without one. The credit is part of the total, so this shows how
  a total is built.

<div id="fig-credit">

<img src="group_eda_figures/fig-credit-1.png"
data-fig-alt="Stacked bar chart, FY2014 to FY2026. Before FY2021 everyone in the range is there without a soft credit; in FY2021 most, and from FY2022 nearly all, are there only with one."
alt="Stacked bar chart, FY2014 to FY2026. Before FY2021 everyone in the range is there without a soft credit; in FY2021 most, and from FY2022 nearly all, are there only with one." />

Figure 3: People in the range by fiscal year: in it without the soft
credit too, or only with it.

</div>

## 3. Giving one year goes with giving the next

Next we look at where the people at each level are a year later.

| This year’s level | Legacy years, FY2014-FY2019 | Unite years, FY2021-FY2025 |
|:------------------|:----------------------------|:---------------------------|
| \$1-249           | 20 of 110,253 (0.02%)       | 35 of 150,814 (0.02%)      |
| \$250-599         | 45 of 6,575 (0.68%)         | 63 of 8,778 (0.72%)        |
| \$600-1,199       | 164 of 1,001 (16.38%)       | 167 of 1,327 (12.58%)      |
| \$1,200-25,000    | 391 of 580 (67.41%)         | 214 of 498 (42.97%)        |
| above \$25,000    | 5 of 5 (100.00%)            | 1 of 5 (20.00%)            |

In the range the next year, by this year’s level (person-years; the
switch year FY2020 left out)

- People in the range are in it again the next year 43.0% of the time in
  the Unite years (67.4% in the legacy years). From \$600-1,199 it is
  12.6%; below \$600, 0.72% or less.
- Over every constituent, 0.05% are in the range in a year
  (FY2022-FY2026), against 0.30% of people who gave the year before. Of
  the person-years in the range in those years, 480 of 509 (94.3%)
  follow a gift the year before.
- Earlier years count too. Among people at \$600-1,199, those who were
  in the range in some earlier year are in it the next year 3.4 to 5.7
  times as often as people never in it (next years in FY2015-FY2020,
  FY2021-FY2025 and FY2026). Of the 127 people in the FY2026 range, 0
  are first-time givers and 81 were in the range before.

## 4. Many fields are built from the same year’s giving

Several fields look like facts about a person but are computed from that
person’s giving, much of it in the same year as the outcome.

| Rule | People it fits |
|:---|:---|
| `sustainer_pbs_utah` is TRUE exactly when the person made a monthly payment in FY2026 | 144,670 of 144,670 (100.00%) |
| `prospect_committed_giving_amount_uofu` is 12 times the FY2026 monthly amount | 144,670 of 144,670 (100.00%) |
| `annual_giving_group` is ND exactly when the person gave nothing in FY2026 | 144,670 of 144,670 (100.00%) |
| `major_donor_class_pbs_utah` is Broadcaster or Director exactly when the person gave \$1,200 or more in FY2026 | 144,670 of 144,670 (100.00%) |
| `major_donor_class_pbs_utah` is filled in exactly when the person gave \$1,200 or more in some year | 144,670 of 144,670 (100.00%) |
| `previous_fy_uofu_cash` is the code of the person’s FY2025 giving level | 144,670 of 144,670 (100.00%) |
| `lifetime_uofu_fundraising` is the codes of every year’s giving level, added up | 144,670 of 144,670 (100.00%) |

Constituent fields against giving, for the 144,670 people who gave in
some year (the two organizations and the never-givers marked SYN-ND left
out)

- The constituent table has 196,167 rows, one per constituent, so these
  fields and `age` hold one value each, as of the end of the data rather
  than for each year (data dictionary,
  `docs/student_data_dictionary_synthetic.md` in the course data
  repository).
- 66 of the 66 Directors and 63 of the 63 Broadcasters gave \$1,200 or
  more in FY2026.
- `responded` in the campaign table is computed from payments: 72,707 of
  the 72,707 responses have a payment by that person on that code in
  that fiscal year, and 0 rows without a response do.
- Having rows goes with giving in the same year. In FY2021-FY2026, 94.2%
  of person-years with a gift have a solicitation row, against 29.2% of
  person-years without one; for Passport viewing rows it is 52.2%
  against 2.7%. 3,999 of the 4,000 cultivation rows are people who gave
  in the year they were selected.
- Payment counts describe the recording system: 72.2% of Unite
  sustainer-years (FY2022-FY2025) have 11 `Recurring` payments and one
  `Outright` payment. By the number of own Unite payments in a year, the
  share in the range is highest with none (the credit-only person-years
  of section 2) and does not rise with the count: at most 1.33% (2
  payments) for any count from 1 to 15, and 0.10% at 12 payments, the
  most common count (FY2021-FY2026).

## 5. Solicitations, responses and Passport add little once last year’s giving is known

On their own, Passport viewing and campaign responses go with the range
the next year. Over every constituent in FY2022-FY2026, 0.152% of people
with Passport rows the year before are in the range, against 0.040%
without; with and without a response the year before, it is 0.306%
against 0.039%.

At the level just below the range, these gaps are within chance. Among
people at \$600-1,199 the year before, solicitations, responses,
Passport viewing and a spouse’s giving show no gap beyond chance (p =
0.12 to 0.88). The cultivation list does.

| Measure, the year before | In the range the next year, by group | p (Fisher’s exact test) |
|:---|:---|:---|
| Solicitation rows | 0: 6.2%; 1-5: 14.3%; 6-12: 10.0%; 13-24: 14.8%; 25 or more: 11.9% | 0.118 |
| Responses | 0: 13.2%; 1 or more: 11.9% | 0.457 |
| Passport titles viewed | no rows: 12.7%; 1-10: 9.0%; 11-30: 10.7%; 31-60: 13.0%; over 60: 16.5% | 0.632 |
| Passport mean percent watched | no rows: 12.7%; up to 60%: 7.1%; 60-80%: 15.8%; over 80%: 11.2% | 0.202 |
| Spouse | no spouse: 12.5%; spouse did not give: 13.9%; spouse gave: 12.2% | 0.882 |
| Cultivation list | no list (FY2021): 13.8%; not on the list: 1.9%; held out: 8.8%; contacted: 20.8% | \< 0.001 |

People at \$600-1,199 the year before (FY2021-FY2025): the share in the
range the next year

## 6. Cultivation is a designed experiment

Cultivation is the one measure that still shows a gap, and its design
lets us compare people who were selected the same way.

- 8 portfolios each select 125 people a year in FY2022-FY2025: 94
  contacted and 31 held out in every portfolio-year (3,008 contacted and
  992 held out of 4,000 rows). Portfolios adopt the program in stages, 2
  in FY2023, 2 in FY2024, 2 in FY2025; 2 never adopt in the data
  (rollout years: FY2026 and none).
- In the selection year contacted and held-out people give alike: a
  median of \$250 and \$250, and 51.1% and 51.4% at \$250 or more. 3,999
  of the 4,000 selected rows gave that year, and 0 reached \$1,200.
- The next year, in adopted portfolios, 85 of 1,128 (7.5%) contacted
  people are in the range, against 8 of 372 (2.2%) held-out people
  (Fisher p = 0.00006). Only 8 held-out people are in the range, so the
  size of the gap rests on a few people.
- Among people at \$600-1,199 the year before (FY2022-FY2025), 20.8% of
  contacted, 8.8% of held-out and 1.9% of people not on the list are in
  the range the next year
  (<a href="#fig-cultivation" class="quarto-xref">Figure 4</a>).

<div id="fig-cultivation">

<img src="group_eda_figures/fig-cultivation-1.png"
data-fig-alt="Bar chart of three groups at $600-1,199: contacted, held out and not on the list. The share in the range the next year is highest for contacted people and lowest for people not on the list."
alt="Bar chart of three groups at $600-1,199: contacted, held out and not on the list. The share in the range the next year is highest for contacted people and lowest for people not on the list." />

Figure 4: People at \$600-1,199 the year before (FY2022-FY2025): share
in the range the next year, by their place on the cultivation list.

</div>

## 7. Who a person is goes with giving mostly through when they first gave

Gender and constituent type also go with the range, but both mark when a
person first gave.

- On their own they do. In FY2021-FY2026, 0.09% of person-years of
  people with `Unknown` gender are in the range, against 0.44% (Female)
  and 0.42% (Male); for `Friends` it is 0.61%, against 0.14% for
  `Donors`.
- Both fields mark the first-gift year
  (<a href="#fig-firstgift" class="quarto-xref">Figure 5</a>). `Unknown`
  gender is 4.6% to 23.3% of each first-gift year from FY1999 to FY2020
  and 62.5% to 73.1% from FY2021 on. Of people who first gave from
  FY2021, 16 of 36,117 (0.04%) are `Friends`, against 59,591 of 108,553
  (54.9%) of those who first gave before.
- Among people who first gave in the same year, age, gender, state and
  type show no gap at the 5% level for ever being in the range, giving
  in FY2026 or being in the range in FY2026 (Cochran-Mantel-Haenszel;
  the lowest p is 0.10, for age). Utah zips show no gap within the same
  era of first gift either (p = 0.22 for giving in FY2026, from 2,000
  random deals).

<div id="fig-firstgift">

<img src="group_eda_figures/fig-firstgift-1.png"
data-fig-alt="Line chart, first-gift years FY1999 to FY2026. The share with Unknown gender stays low through FY2020 and jumps to well over half from FY2021."
alt="Line chart, first-gift years FY1999 to FY2026. The share with Unknown gender stays low through FY2020 and jumps to well over half from FY2021." />

Figure 5: Share of people with Unknown gender, by the fiscal year of
their first gift. The dashed line marks the switch to Unite.

</div>

## 8. Households and legacy gifts

Couples matter because the problem statement counts households.

- Couples look like random pairs inside a state (inferred) and give like
  strangers. 28 couples share a zip code, against 26.2 if spouses were
  paired at random within their state. In FY2014-FY2026 both spouses
  gave in the same year 4,009 times, against 4,060.5 at random.
- A legacy gift lists at most two constituents: 9,440 rows list a second
  one, and in 9,440 of them it is the first’s spouse. The raw file’s
  five other constituent ID columns are blank and were dropped in
  cleaning (`data/data_sanitization.qmd`).
- People who gave in the legacy years are in the range in FY2021 more
  often: 0.102% against 0.006% of other constituents.

## 9. Data quality

Some rows are copies or planted, and they change counts if they are left
in.

- Cleaning removed 36,044 planted copies of real Unite payments (33,733
  with no donor, 1,225 with an unknown campaign code and 1,086 with a
  zero amount) and 79 exact duplicate soft credits, and dropped constant
  and blank columns. These counts come from `data/README.md`, since the
  removed rows are no longer in the clean tables.
- Cleaning also removed 216,128 legacy rows with no constituent, each a
  copy of a row with one (same source code, kind, type, date, amount,
  state and zip), \$6,299,033 in all. The data owner confirmed on
  October 8, 2026 that they are copies, not gifts. These counts come
  from `data/README.md` and `data/data_sanitization.qmd`, section 7.
- Cleaning also removed 113 planted soft credits (79 with no recipient,
  34 of \$0), each a copy of a real credit. The data owner confirmed on
  October 8, 2026 that they are copies. These counts come from
  `data/README.md` and `data/data_sanitization.qmd`, section 3.
- No legacy `source_code` matches a campaign code (0 matching rows).

## Open questions for PBS Utah

- Is the group of interest every constituent, or only people who gave
  the year before? In FY2022-FY2026, 480 of 509 (94.3%) person-years in
  the range follow a gift the year before.
- Were the solicitation and cultivation lists drawn before or after the
  year’s giving was known?
- Do credits from `SYN-ORG-DAF` recur by design? Among people at
  \$600-1,199 with a credit, 62.9% of those whose credit came through it
  get a credit again the next year, against 29.1% through
  `SYN-ORG-SOFT`.
- Did the 17,218 people first recorded in FY1999 give earlier?

## Appendix: how these numbers relate to the individual notebooks

Each of us first explored the data in an individual notebook: Ian
Christiansen and Phan Chung on the raw files, Helen He on an earlier
version of the clean tables, and Rex Linder on the current ones. The
numbers above are recomputed on the current clean tables, so some differ
from the individual notebooks. The table lists what each analysis read
and how that moves its numbers. None of these differences reverses a
finding; they move each year’s count at \$1,200 or more by 0 to 5. The
counts in this appendix come from re-running each analysis and are typed
in, since this notebook does not load the raw files.

| Analysis | Data read | Main difference | Effect on its numbers |
|:---|:---|:---|:---|
| Ian Christiansen | raw CSVs | Keeps 1,221 of the 1,225 no-code Unite copies (the other 4 are organization payments, left out); no \$25,000 cap; next-year rates counted only over people who gave again | Payment counts and some bins shift slightly; no \$1,200 count changes (632 at \$1,200 or more against 625 in the range). Next-year rates are higher (49.66% against 43.0%) because 68 of the 503 person-years at \$1,200 or more, whose person gave nothing the next year, are not in that base |
| Helen He | clean tables before PR \#3 | Old Unite table; the two organizations counted as donors; no \$25,000 cap | 3 extra donors a year at \$1,200 or more, none of them a person: one stand-in donor made of the copies, and the two organizations (86 to 132 against 82 to 127 people in the range) |
| Phan Chung | raw CSVs | Keeps the 33,733 no-donor copies (as one stand-in donor) and the 1,225 no-code copies; counts the two organizations as donors and their \$1.8 million twice; no \$25,000 cap | Unite totals \$447,530 higher (\$433,233 of no-donor and \$14,297 of no-code copies); 3 extra \$1,200 crossers a year (the stand-in and the two organizations) |
| Rex Linder | clean tables (current) | Person-level, organizations out, range capped at \$25,000 | The numbers in this notebook |

The four individual analyses: what each read and how that moves its
numbers

## Contributions

- **Ian Christiansen** (`team/IanChristiansen/pbs_utah_eda.qmd`): data
  quality on the raw files, the donor-year target and its distribution,
  gender and constituent type, payment counts and sizes, cultivation,
  and giving the year before.
- **Helen He** (`team/yutong_he/Yutong_He_Individual_EDA.qmd`): the
  target by year and which population to count, the effect of soft
  credits, giving the year before, campaign and Passport history, legacy
  history, cultivation and officer portfolios, and fields recorded at
  the end of the data.
- **Phan Chung** (`team/PhanChung/EDA_PhanC.ipynb`): the table
  inventory, identifier, join and missing-value checks, payment and
  soft-credit distributions, donor-year totals by fiscal year, campaign
  and cultivation design, and an audit of keys, impossible values and
  when each field is recorded.
- **Rex Linder** (`team/rex/eda.qmd`): the links between the tables,
  each table on its own, giving per person per year and its levels,
  households, movement between levels, and what relates to giving.

The individual notebooks also hold recommendations for the modeling
phase (time-based validation, metrics for a rare outcome, fields to
leave out). This notebook keeps to what the data show.
