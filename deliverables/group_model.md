# Modeling
Ian Christiansen, Helen He, Phan Chung, Rex Linder
2026-11-08

## 1. The business problem and the analytic problem

PBS Utah’s development team wants to find the donors most likely to give
\$1,200 to \$25,000 in a fiscal year, a range this notebook calls the
band. Fundraisers can work only so many names. The station needs a
ranked list that puts likely band givers near the top, and it needs to
know whether officer contact changes what those donors give. The
business problem statement sets the tests for success. A model needs a
ROC-AUC of 0.75 or higher. Its top-ranked list needs at least three
times the band givers of a random list of the same size, and it must
improve on what fundraisers already target.

The analytic problem is a ranking problem. For each person who gave in
fiscal year t, we predict whether that person’s total giving in year t +
1 is in the band. Totals include the person’s own payments, soft
credits, and legacy gifts. The unit is the person rather than the
household, because the cleaned tables record giving by person and the
group’s exploratory analysis found that spouses give like strangers. A
second model predicts who doesn’t give at all the next year, and section
7 uses the cultivation trial to estimate what officer contact adds. All
data are synthetic. The data dictionary says the project invented the
cultivation and officer tables for teaching. The trial results show the
method, not PBS Utah’s operations.

The setup chunk loads five cleaned tables and only the spouse link from
the constituent table. That table’s giving fields run through FY2026 and
would leak the outcome.

``` r
library(tidyverse)  # data handling and plots
library(knitr)      # tables
library(scales)     # number formats in the text
library(ranger)     # random forests
library(xgboost)    # gradient boosting
library(estimatr)   # regressions with cluster-robust standard errors for the trial
# Quarto deletes group_model_files/ after building the self-contained HTML, so the markdown copy keeps its figures here.
if (!knitr::is_html_output()) knitr::opts_chunk$set(fig.path = "group_model_figures/")
options(knitr.kable.NA = "")

seed_val  <- 1235  # one seed for every random step in this notebook
n_threads <- 4     # a fixed thread count for the tree models

fy      <- function(d) year(d) + (month(d) >= 7)   # fiscal year, July to June, named for the year it ends
in_band <- function(x) x >= 1200 & x <= 25000      # the target range, both ends included
pct     <- function(x, accuracy = 0.1) percent(x, accuracy)
dec     <- function(x, digits = 3) sub("^-", "−", formatC(x, format = "f", digits = digits))  # fixed decimals, true minus sign

# Paths run from the project root (_quarto.yml sets execute-dir: project).
unite_payments     <- readRDS("data/r/unite_payments.rds")
soft_credits       <- readRDS("data/r/soft_credits.rds")
legacy             <- readRDS("data/r/team_approach_legacy_payments.rds")
cultivation        <- readRDS("data/r/cultivation.rds")
officer_portfolios <- readRDS("data/r/officer_portfolios.rds")
list_size <- sum(officer_portfolios$capacity)  # the outreach list: the nominees the officer portfolios take each year
# From the constituent table we keep only the spouse link. Its giving fields run through FY2026 and would leak the outcome.
spouses <- readRDS("data/r/constituents_w_memberships.rds") |> select(constituent_id, spouse_constituent_id)
```

## 2. Data preparation and features

We build one row per person and fiscal year from the three payment
tables. The chunk below adds up every gift that counts toward the band.
It keeps the person’s own payments and donor-advised fund credits apart
for the trial analysis in section 7.

``` r
# One row per person and fiscal year. Own payments, soft credits (donor-advised funds and sponsors) and legacy
# gifts all count toward the band. The two organization accounts and rows with no person are left out.
person_year <- bind_rows(
  unite_payments |> transmute(constituent_id, fiscal_year = fy(credit_date), amount = payment_amount, source = "own"),
  soft_credits   |> transmute(constituent_id, fiscal_year = fy(credit_date), amount = credit_amount,
                              source = if_else(hard_credit_org_id == "SYN-ORG-DAF", "daf", "sponsor")),
  # A legacy gift is credited to the first constituent listed; a listed spouse gets none of it.
  legacy         |> transmute(constituent_id = constituent_id_1, fiscal_year = fy(gift_date),
                              amount = payment_amount, source = "legacy")
) |>
  filter(!is.na(constituent_id), !str_starts(constituent_id, "SYN-ORG"), amount > 0) |>
  summarise(total  = sum(amount),                                   # everything that counts toward the band
            credit = sum(amount[source %in% c("daf", "sponsor")]),  # soft credits
            own    = sum(amount[source == "own"]),                  # the person's own payments
            daf    = sum(amount[source == "daf"]),                  # donor-advised fund credits
            .by = c(constituent_id, fiscal_year))

# Givers and band givers by year, and how many are in the band only because of soft credits.
givers <- person_year |>
  filter(fiscal_year >= 2021) |>
  summarise(givers = n(), band = sum(in_band(total)),
            band_through_credits = sum(in_band(total) & total - credit < 1200),
            .by = fiscal_year) |>
  arrange(fiscal_year)
g26 <- filter(givers, fiscal_year == 2026)
givers |>
  mutate(fiscal_year = as.character(fiscal_year)) |>
  kable(format.args = list(big.mark = ","),
        col.names = c("Fiscal year", "Givers", "In the band", "In the band only through soft credits"),
        caption = "Givers and band givers by fiscal year")
```

| Fiscal year | Givers | In the band | In the band only through soft credits |
|:------------|-------:|------------:|--------------------------------------:|
| 2021        | 30,961 |         116 |                                    91 |
| 2022        | 31,300 |         102 |                                    94 |
| 2023        | 33,322 |         114 |                                   108 |
| 2024        | 32,867 |          82 |                                    77 |
| 2025        | 32,972 |          84 |                                    82 |
| 2026        | 38,350 |         127 |                                   120 |

Givers and band givers by fiscal year

The band is rare. In FY2026, 127 of 38,350 givers gave in the band,
about 0.33%. Of those band givers, 120 reached the band only through
soft credits. A model that left soft credits out would miss all but 7 of
them. Every total here includes soft credits.

The next chunk adds each person’s giving history up to each year and
builds the modeling panel. Each row is a person who gave in year t, and
the outcome comes from year t + 1. The ranking models learn only from
people officers didn’t contact in year t. That way contact in that year
can’t inflate their scores. Held-out nominees get a weight of 125/31,
because each one stands for about four nominees, and the 31 held out in
a stratum stand for all 125. The same chunk writes current practice as a
rule, the benchmark in section 3.

``` r
# Running measures of each person's giving up to and including each year, using every year back to FY1984.
history <- person_year |>
  arrange(constituent_id, fiscal_year) |>
  mutate(yrs_band     = cumsum(in_band(total)),                          # years in the band so far
         last_band_fy = cummax(if_else(in_band(total), fiscal_year, 0)), # latest band year so far, 0 if none
         max_before   = lag(cummax(total), default = 0),                 # best year before this one
         credit_years = cumsum(fiscal_year >= 2021 & credit > 0),        # years with a soft credit since FY2021
         gave_years   = row_number(),                                    # years with any gift so far
         avg_total    = cumsum(total) / gave_years,                      # average total per year with a gift
         .by = constituent_id)

# One row per person who gave in year t (FY2021-FY2025), with last year's and next year's totals and the trial flags.
by_year <- c("constituent_id", "fiscal_year")
panel <- history |>
  filter(between(fiscal_year, 2021, 2025)) |>
  left_join(transmute(person_year, constituent_id, fiscal_year = fiscal_year + 1, total_prev = total), by = by_year) |>
  left_join(transmute(person_year, constituent_id, fiscal_year = fiscal_year - 1, total_next = total), by = by_year) |>
  left_join(transmute(cultivation, constituent_id, fiscal_year = as.numeric(fiscal_year), contacted, holdout),
            by = by_year) |>
  mutate(across(c(total_prev, total_next), \(v) coalesce(v, 0)),
         across(c(contacted, holdout), \(v) coalesce(v, FALSE)),
         outcome_fy = fiscal_year + 1,                     # the year being predicted
         y     = as.integer(in_band(total_next)),          # target: in the band next year
         lapse = as.integer(total_next == 0),              # second target: no gift at all next year
         level = factor(case_when(total < 250 ~ "$1-249", total < 600 ~ "$250-599", total < 1200 ~ "$600-1,199",
                                  total <= 25000 ~ "$1,200-25,000", .default = "above $25,000"),
                        levels = c("$1-249", "$250-599", "$600-1,199", "$1,200-25,000", "above $25,000")),
         never_band     = last_band_fy == 0,
         yrs_since_band = if_else(never_band, 10, pmin(fiscal_year - last_band_fy, 10)),  # capped at 10 years
         w = if_else(holdout, 125 / 31, 1),  # each held-out nominee stands for about 4, so the 31 stand for all 125
         untreated = !contacted,
         # Current practice as a rule: this year's giving level (band first, then above $25,000, then the levels
         # below), then any earlier band year, then this year's total.
         rule = c(1, 2, 3, 5, 4)[as.integer(level)] * 1e9 + (yrs_band > 0) * 1e8 + total)

# "Untreated" means not contacted in year t. Some of these people were contacted in an earlier trial year.
first_contact <- cultivation |> filter(contacted) |> summarise(first_contact_fy = min(fiscal_year), .by = constituent_id)
panel <- panel |>
  left_join(first_contact, by = "constituent_id") |>
  mutate(contacted_before = coalesce(first_contact_fy < fiscal_year, FALSE))
ever_selected <- unique(cultivation$constituent_id)  # everyone nominated in any trial year

train <- filter(panel, untreated, between(outcome_fy, 2022, 2025))  # outcome years FY2022-FY2025
test  <- filter(panel, untreated, outcome_fy == 2026)                 # the most recent year, held back until the end
bind_rows(training = train, test = test, .id = "set") |>
  summarise(rows = n(), band_givers_next_year = sum(y), band_rate = pct(mean(y), 0.01),
            outcome_years = paste(min(outcome_fy), "to", max(outcome_fy)), .by = set) |>
  kable(format.args = list(big.mark = ","), caption = "Training and test rows: people officers didn't contact that year")
```

| set      |    rows | band_givers_next_year | band_rate | outcome_years |
|:---------|--------:|----------------------:|:----------|:--------------|
| training | 126,194 |                   267 | 0.21%     | 2022 to 2025  |
| test     |  32,221 |                    65 | 0.20%     | 2026 to 2026  |

Training and test rows: people officers didn’t contact that year

Training covers the outcome years FY2022 to FY2025, with 126,194 rows
and 267 band givers. The test year, FY2026, has 32,221 rows and 65 band
givers. No model sees it until section 5. Officers contacted some of
these people in an earlier trial year, including 29 of the test year’s
band givers. Any effect of that earlier contact stays in their history.

Course guidelines require splits by donor with spouses kept together, or
by time, and never by random rows. We use both. Cross-validation splits
the training rows into five folds by household, and the test year comes
after every training year.

``` r
# Households: a person and a spouse share one id, so cross-validation never splits a couple.
spouse_of    <- set_names(spouses$spouse_constituent_id, spouses$constituent_id)
household_of <- function(id) unname(coalesce(pmin(id, spouse_of[id]), id))

# Five folds by household. Households with a band year in training are dealt out separately from the rest,
# so each fold gets about the same number of households with a band giver.
set.seed(seed_val)
households <- train |>
  mutate(household = household_of(constituent_id)) |>
  summarise(any_band = any(y == 1), .by = household) |>
  arrange(household) |>
  mutate(fold = sample(rep(1:5, length.out = n())), .by = any_band)
train <- train |>
  mutate(household = household_of(constituent_id)) |>
  left_join(select(households, household, fold), by = "household")
couples_in_train <- train |> distinct(household, constituent_id) |> count(household) |> filter(n > 1) |> nrow()
fold_table <- train |>
  summarise(households = n_distinct(household), band_households = n_distinct(household[y == 1]),
            rows = n(), band_givers = sum(y), .by = fold) |>
  arrange(fold)
fold_table |>
  kable(format.args = list(big.mark = ","), caption = "Five cross-validation folds by household (training rows)")
```

| fold | households | band_households |   rows | band_givers |
|-----:|-----------:|----------------:|-------:|------------:|
|    1 |     10,538 |              31 | 25,276 |          60 |
|    2 |     10,538 |              31 | 25,110 |          56 |
|    3 |     10,538 |              31 | 25,174 |          52 |
|    4 |     10,537 |              31 | 25,427 |          56 |
|    5 |     10,536 |              30 | 25,207 |          43 |

Five cross-validation folds by household (training rows)

The folds keep 1,265 couples together. The code deals out households
with a band year on their own, which gives each fold 30 or 31 of them.
Band givers vary more, from 43 to 60 per fold, because some households
have several band years.

The logistic, forest and boosting models use the same eight inputs, all
built from giving up to year t. They cover this year’s giving level and
total, last year’s total and the best earlier year. Three more describe
band history, which means years in the band, years since the last band
year and whether the person was ever in the band. The eighth counts
years with a soft credit.

``` r
# The same eight inputs for every model. The tree models take the giving level as its code, 1 (lowest) to 5.
features <- function(d) {
  tibble(level = as.integer(d$level), log_total = log1p(d$total), log_total_prev = log1p(d$total_prev),
         log_max_before = log1p(d$max_before), yrs_band = d$yrs_band, yrs_since_band = d$yrs_since_band,
         never_band = as.integer(d$never_band), credit_years = d$credit_years)
}
form <- y ~ level + log1p(total) + log1p(total_prev) + log1p(max_before) +
  yrs_band + yrs_since_band + never_band + credit_years
summary(features(train)) |> kable(caption = "The eight inputs on the training rows")
```

|  | level | log_total | log_total_prev | log_max_before | yrs_band | yrs_since_band | never_band | credit_years |
|:---|:---|:---|:---|:---|:---|:---|:---|:---|
|  | Min. :1.00 | Min. : 1.792 | Min. : 0.000 | Min. : 0.000 | Min. : 0.00000 | Min. : 0.000 | Min. :0.0000 | Min. :0.00000 |
|  | 1st Qu.:1.00 | 1st Qu.: 2.773 | 1st Qu.: 0.000 | 1st Qu.: 2.565 | 1st Qu.: 0.00000 | 1st Qu.:10.000 | 1st Qu.:1.0000 | 1st Qu.:0.00000 |
|  | Median :1.00 | Median : 4.111 | Median : 4.111 | Median : 4.190 | Median : 0.00000 | Median :10.000 | Median :1.0000 | Median :0.00000 |
|  | Mean :1.07 | Mean : 3.937 | Mean : 3.037 | Mean : 3.634 | Mean : 0.03151 | Mean : 9.944 | Mean :0.9925 | Mean :0.03638 |
|  | 3rd Qu.:1.00 | 3rd Qu.: 4.796 | 3rd Qu.: 4.575 | 3rd Qu.: 4.890 | 3rd Qu.: 0.00000 | 3rd Qu.:10.000 | 3rd Qu.:1.0000 | 3rd Qu.:0.00000 |
|  | Max. :5.00 | Max. :10.319 | Max. :10.325 | Max. :11.441 | Max. :28.00000 | Max. :10.000 | Max. :1.0000 | Max. :4.00000 |

The eight inputs on the training rows

## 3. Performance benchmark

The bar has two parts. In the business statement, the thresholds are a
ROC-AUC of 0.75 and a lift of three. Current practice sets the other
part, written as a rule that ranks donors by this year’s giving level,
with the band first. ROC-AUC measures the whole ranking. PR-AUC, also
called average precision, rewards putting band givers at the top, which
matters when they make up 0.2% of the pool. The list metrics use a list
of 1,000 names, the number of nominees the officer portfolios take each
year. Lift compares the list’s share of band givers with the pool’s
share.

``` r
# ROC-AUC by mid-ranks: the chance that a random band giver outranks a random non-band giver, ties counting half.
roc_auc <- function(score, y) {
  r <- rank(score)
  n1 <- sum(y == 1)
  n0 <- sum(y == 0)
  (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
# Tied scores form one group; the list takes groups from the highest score down.
tie_groups <- function(score, y) {
  tibble(score, y) |>
    summarise(n = n(), pos = sum(y), .by = score) |>
    arrange(desc(score)) |>
    mutate(start = cumsum(n) - n, precision = cumsum(pos) / cumsum(n))
}
# Band givers in the top k names; a tied group at the cut counts in proportion to the share of it that fits.
hits_at <- function(score, y, k) {
  g <- tie_groups(score, y)
  sum(g$pos * pmin(pmax(k - g$start, 0), g$n) / g$n)
}
# PR-AUC (average precision): the precision reached as each band giver enters the list, averaged.
pr_auc <- function(score, y) {
  g <- tie_groups(score, y)
  sum(g$pos / sum(g$pos) * g$precision)
}
# A check on six rows, worked by hand: positive mid-ranks 5.5, 3 and 1 give a ROC-AUC of 3.5 / 9.
stopifnot(near(roc_auc(c(3, 3, 2, 2, 2, 1), c(1, 0, 1, 0, 0, 1)), 3.5 / 9),
          near(hits_at(c(3, 3, 2, 2, 2, 1), c(1, 0, 1, 0, 0, 1), 3), 4 / 3),
          near(pr_auc(c(3, 3, 2, 2, 2, 1), c(1, 0, 1, 0, 0, 1)), 14 / 30))

# Everything we report for one scorer on one year's rows.
score_metrics <- function(score, y, k = list_size) {
  hits <- hits_at(score, y, k)
  tibble(roc_auc = roc_auc(score, y), pr_auc = pr_auc(score, y), hits = hits,
         precision = hits / k, recall = hits / sum(y), lift = (hits / k) / mean(y))
}

# The benchmark: the rule on each training year and on the test year.
rule_by_year <- bind_rows(train, test) |>
  summarise(rows = n(), band_givers = sum(y), score_metrics(rule, y), .by = outcome_fy) |>
  arrange(outcome_fy)
rule26 <- filter(rule_by_year, outcome_fy == 2026)
rule_by_year |>
  mutate(outcome_fy = as.character(outcome_fy)) |>
  kable(digits = 3, format.args = list(big.mark = ","),
        col.names = c("Outcome year", "Rows", "Band givers", "ROC-AUC", "PR-AUC", "Hits in list",
                      "Precision", "Recall", "Lift"),
        caption = "The giving-level rule, the benchmark to beat (list of 1,000 names)")
```

| Outcome year | Rows | Band givers | ROC-AUC | PR-AUC | Hits in list | Precision | Recall | Lift |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2022 | 30,961 | 100 | 0.953 | 0.351 | 87.307 | 0.087 | 0.873 | 27.031 |
| 2023 | 30,548 | 72 | 0.942 | 0.440 | 63.834 | 0.064 | 0.887 | 27.083 |
| 2024 | 32,570 | 50 | 0.972 | 0.393 | 46.422 | 0.046 | 0.928 | 30.240 |
| 2025 | 32,115 | 45 | 0.973 | 0.538 | 42.000 | 0.042 | 0.933 | 29.974 |
| 2026 | 32,221 | 65 | 0.929 | 0.403 | 55.199 | 0.055 | 0.849 | 27.362 |

The giving-level rule, the benchmark to beat (list of 1,000 names)

The rule already passes both thresholds. On the FY2026 test year its
ROC-AUC is 0.929, and its list of 1,000 names finds 55.2 of the 65 band
givers, a lift of 27.4. The thresholds don’t separate models from
current practice. A model has to improve on the rule.

## 4. Models explored and tuned

The individual notebooks tried logistic regression, random forests,
gradient boosting, and a decision tree. The tree did worst in the
notebook that tried it, and we leave it out. Logistic regression is the
simplest of the remaining families, and its coefficients are the easiest
to explain to fundraisers. A random forest averages many trees and can
find interactions a logistic model misses. Gradient boosting adds trees
one at a time, each fitting what the earlier ones missed.

Each family gets a small tuning grid, with leaf sizes for the forest and
depth and round settings for boosting. Five-fold cross-validation scores
every setting on the training rows, and every model scores the same rows
in each fold.

``` r
# Each learner fits on one data set and returns a function that scores new rows.
# glm takes `w` from the data; only the expected non-integer-successes warning from the weights is muffled.
glm_fit <- function(d) {
  withCallingHandlers(
    glm(form, family = binomial, data = d, weights = w),
    warning = \(cnd) if (grepl("non-integer #successes", conditionMessage(cnd))) invokeRestart("muffleWarning"))
}
fit_glm <- function(d) {
  fit <- glm_fit(d)
  \(new) predict(fit, new, type = "response")
}
# ranger's case weights set how often a row is drawn into each tree, close to but not the same as glm's weights.
fit_forest <- function(d, min_bucket) {
  fit <- ranger(x = features(d), y = factor(d$y), probability = TRUE, num.trees = 200, min.bucket = min_bucket,
                case.weights = d$w, seed = seed_val, num.threads = n_threads)
  \(new) predict(fit, features(new), num.threads = n_threads)$predictions[, "1"]
}
# Gradient boosting from the settings first tried in the team's Python notebook: learning rate 0.05, depth 3,
# 150 rounds, no subsampling. xgboost's leaf-size control is a weight sum, so ten rows at the band rate is
# 10 * p * (1 - p).
fit_boost <- function(d, depth, rounds) {
  p <- weighted.mean(d$y, d$w)
  fit <- xgb.train(params = list(objective = "binary:logistic", eta = 0.05, max_depth = depth,
                                 min_child_weight = 10 * p * (1 - p), lambda = 1, base_score = p,
                                 tree_method = "hist", nthread = n_threads, seed = seed_val),
                   data = xgb.DMatrix(as.matrix(features(d)), label = d$y, weight = d$w),
                   nrounds = rounds, verbose = 0)
  \(new) predict(fit, as.matrix(features(new)))
}

# The tuning grid: one logistic regression, three forest leaf sizes, nine boosting settings.
grid <- bind_rows(tibble(family = "logistic"),
                  tibble(family = "forest", min_bucket = c(5, 25, 100)),
                  expand_grid(family = "boosting", depth = 2:4, rounds = c(150, 300, 600))) |>
  mutate(model = case_when(family == "logistic" ~ "logistic regression",
                           family == "forest"   ~ paste("random forest, min.bucket", min_bucket),
                           .default = paste0("boosting, depth ", depth, ", ", rounds, " rounds")))
fit_setting <- function(s, d) {
  switch(s$family, logistic = fit_glm(d), forest = fit_forest(d, s$min_bucket),
         boosting = fit_boost(d, s$depth, s$rounds))
}

# Out-of-fold scores: for each fold, every setting fits on the other four folds and scores this one.
cv_scores <- map(1:5, \(k) {
  fit_rows <- filter(train, fold != k)
  held     <- filter(train, fold == k)
  scores   <- map(seq_len(nrow(grid)), \(i) fit_setting(grid[i, ], fit_rows)(held))
  tibble(fold = k, outcome_fy = held$outcome_fy, y = held$y, rule = held$rule) |>
    bind_cols(as_tibble(set_names(scores, grid$model)))
}) |>
  list_rbind() |>
  pivot_longer(c(rule, all_of(grid$model)), names_to = "model", values_to = "score")

# ROC-AUC and PR-AUC on each fold, then the mean and standard error across the five folds.
cv_folds <- cv_scores |>
  summarise(roc_auc = roc_auc(score, y), pr_auc = pr_auc(score, y), .by = c(model, fold))
cv_table <- cv_folds |>
  # The standard error comes first, while pr_auc still holds the five fold values.
  summarise(pr_auc_se = sd(pr_auc) / sqrt(n()), roc_auc = mean(roc_auc), pr_auc = mean(pr_auc), .by = model) |>
  relocate(pr_auc_se, .after = pr_auc) |>
  arrange(desc(pr_auc))
cv_of <- function(m) filter(cv_table, model == m)  # one model's row, for the text
kable(cv_table, digits = 3, col.names = c("Model", "ROC-AUC", "PR-AUC", "PR-AUC standard error"),
      caption = "Five-fold cross-validation by household, training rows (means across folds)")
```

| Model                         | ROC-AUC | PR-AUC | PR-AUC standard error |
|:------------------------------|--------:|-------:|----------------------:|
| random forest, min.bucket 100 |   0.954 |  0.482 |                 0.049 |
| random forest, min.bucket 25  |   0.955 |  0.480 |                 0.044 |
| logistic regression           |   0.954 |  0.468 |                 0.043 |
| random forest, min.bucket 5   |   0.954 |  0.459 |                 0.042 |
| boosting, depth 2, 300 rounds |   0.952 |  0.457 |                 0.050 |
| boosting, depth 2, 150 rounds |   0.953 |  0.455 |                 0.040 |
| boosting, depth 3, 150 rounds |   0.954 |  0.448 |                 0.042 |
| boosting, depth 2, 600 rounds |   0.951 |  0.444 |                 0.048 |
| boosting, depth 4, 150 rounds |   0.953 |  0.429 |                 0.041 |
| boosting, depth 3, 300 rounds |   0.954 |  0.427 |                 0.040 |
| boosting, depth 3, 600 rounds |   0.953 |  0.412 |                 0.044 |
| boosting, depth 4, 300 rounds |   0.954 |  0.411 |                 0.044 |
| rule                          |   0.955 |  0.400 |                 0.044 |
| boosting, depth 4, 600 rounds |   0.953 |  0.396 |                 0.046 |

Five-fold cross-validation by household, training rows (means across
folds)

Cross-validation can’t separate the models on ROC-AUC. Every setting,
and the rule, scores between 0.951 and 0.955. PR-AUC spreads them
further, though the leading settings are within one standard error of
each other. The forest with the largest leaves ranks first at 0.482,
another forest second, and logistic regression third at 0.468. Boosting
does worse with deeper trees, and at depths 3 and 4 it also does worse
with more rounds. The setting with depth 4 and 600 rounds scores 0.396,
below the rule’s 0.400.

## 5. Model comparison and selection

We choose the model with the best mean PR-AUC, unless a simpler model
scores within one standard error of it. The standard errors are large,
0.040 to 0.050, because each fold has only 43 to 60 band givers. The
FY2026 test year plays no part in the choice. The chunk then refits the
best setting of each family on all training rows and scores the test
year once.

``` r
# The best mean PR-AUC, then the simplest model within one standard error of it.
complexity <- function(model) case_when(model == "logistic regression" ~ 1,
                                        str_starts(model, "random forest") ~ 2, .default = 3)
models_only <- filter(cv_table, model != "rule")
top <- slice_max(models_only, pr_auc, n = 1)
chosen <- models_only |>
  filter(pr_auc >= top$pr_auc - top$pr_auc_se) |>
  arrange(complexity(model), desc(pr_auc)) |>
  slice(1)
best_in_family <- models_only |>
  mutate(family = c("logistic", "forest", "boosting")[complexity(model)]) |>
  slice_max(pr_auc, n = 1, by = family)
kable(select(best_in_family, family, model, roc_auc, pr_auc, pr_auc_se), digits = 3,
      col.names = c("Family", "Best setting", "ROC-AUC", "PR-AUC", "PR-AUC standard error"),
      caption = "The best setting in each family")
```

| Family   | Best setting                  | ROC-AUC | PR-AUC | PR-AUC standard error |
|:---------|:------------------------------|--------:|-------:|----------------------:|
| forest   | random forest, min.bucket 100 |   0.954 |  0.482 |                 0.049 |
| logistic | logistic regression           |   0.954 |  0.468 |                 0.043 |
| boosting | boosting, depth 2, 300 rounds |   0.952 |  0.457 |                 0.050 |

The best setting in each family

``` r
# Refit the best setting of each family on all training rows and score the held-back FY2026 rows.
final_scorers <- map(set_names(best_in_family$model), \(m) fit_setting(filter(grid, model == m), train))
test_scores <- tibble(rule = test$rule) |>
  bind_cols(as_tibble(map(final_scorers, \(f) f(test))))
test_table <- imap(test_scores, \(s, m) tibble(model = m, score_metrics(s, test$y))) |>
  list_rbind()
test_of <- function(m) filter(test_table, model == m)  # one model's test row, for the text
kable(test_table, digits = 3,
      col.names = c("Model", "ROC-AUC", "PR-AUC", "Hits in list", "Precision", "Recall", "Lift"),
      caption = "Every family's best setting on the FY2026 test year (list of 1,000 names)")
```

| Model | ROC-AUC | PR-AUC | Hits in list | Precision | Recall | Lift |
|:---|---:|---:|---:|---:|---:|---:|
| rule | 0.929 | 0.403 | 55.199 | 0.055 | 0.849 | 27.362 |
| random forest, min.bucket 100 | 0.956 | 0.541 | 55.699 | 0.056 | 0.857 | 27.610 |
| logistic regression | 0.937 | 0.485 | 56.000 | 0.056 | 0.862 | 27.760 |
| boosting, depth 2, 300 rounds | 0.949 | 0.505 | 54.576 | 0.055 | 0.840 | 27.054 |

Every family’s best setting on the FY2026 test year (list of 1,000
names)

The best forest leads logistic regression by 0.014 in mean PR-AUC, less
than its standard error of 0.049. We choose logistic regression. It’s
also the easiest model to explain, and the business statement lists the
reasons behind each ranking as a deliverable.

On the test year both tree models do better at the top of the list. The
forest’s PR-AUC is 0.541 and boosting’s is 0.505, compared with 0.485
for logistic regression, which comes last of the three on both ROC-AUC
and PR-AUC. One year can’t settle those differences, but they mark the
forest as the model to retest next year. In the full list of 1,000
names, every scorer finds 54.6 to 56.0 of the 65 band givers, the rule
included.

## 6. Performance of the chosen model

The table reports the chosen model at three distances from its training
data. In-sample scores come from the model refit on all training years
and scored on those same rows. The cross-validation row reuses section
4’s out-of-fold scores, pooled within each outcome year before computing
the metrics. So its PR-AUC differs from section 4’s average over folds.
The FY2026 test gives the fairest estimate in this notebook, because no
choice here used it. It isn’t fully untouched, though. All four
individual notebooks used FY2026 outcomes, three as a test year and one
inside its cross-validation. This notebook’s logistic model and rule
come from one of them. The code computes list metrics within each year
and then averages them, and every list draws from one year’s donors.

``` r
best <- final_scorers[[chosen$model]]
train_scored <- mutate(train, score = best(train))
cv_best <- filter(cv_scores, model == chosen$model)
test_best <- mutate(test, score = best(test))

# List metrics are computed within each outcome year, then averaged, so every list draws from one year's donors.
per_year <- function(d) {
  d |>
    summarise(score_metrics(score, y), expected = sum(score), observed = sum(y), .by = outcome_fy) |>
    summarise(across(-outcome_fy, mean))
}
best_table <- bind_rows(
  `in-sample (training years, refit on all of them)` = per_year(train_scored),
  `cross-validation (out-of-fold, training years)`   = per_year(cv_best),
  `FY2026 test`                                      = per_year(test_best),
  .id = "estimate")
kable(best_table, digits = 3,
      col.names = c("Estimate", "ROC-AUC", "PR-AUC", "Hits in list", "Precision", "Recall", "Lift",
                    "Expected band givers", "Observed band givers"),
      caption = "The chosen model: in-sample and out-of-sample performance (per outcome year, list of 1,000)")
```

| Estimate | ROC-AUC | PR-AUC | Hits in list | Precision | Recall | Lift | Expected band givers | Observed band givers |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| in-sample (training years, refit on all of them) | 0.963 | 0.529 | 59.553 | 0.060 | 0.898 | 28.332 | 66.050 | 66.75 |
| cross-validation (out-of-fold, training years) | 0.955 | 0.499 | 59.172 | 0.059 | 0.894 | 28.214 | 65.965 | 66.75 |
| FY2026 test | 0.937 | 0.485 | 56.000 | 0.056 | 0.862 | 27.760 | 57.497 | 65.00 |

The chosen model: in-sample and out-of-sample performance (per outcome
year, list of 1,000)

Performance drops as the rows get further from the fit, as it should.
ROC-AUC is 0.963 in-sample, 0.955 in cross-validation and 0.937 on the
test year. PR-AUC goes from 0.529 to 0.499 to 0.485. The small gap
between the in-sample and cross-validated scores suggests the model
isn’t overfit. The test year also had more band givers than the model
expected, 65 compared with 57.5.

The business statement lists the reasons behind each ranking as a
deliverable. The next table gives the chosen model’s odds ratios.

``` r
# The chosen model refit on all training rows. An odds ratio above 1 raises the odds of band giving next year for a
# one-unit rise in that input, holding the others fixed. The giving level is compared with $1-249. The intervals
# treat each weighted row as independent, so they're too narrow.
final_glm <- glm_fit(train)
odds <- tibble(term = names(coef(final_glm)), odds_ratio = exp(coef(final_glm)),
               low = exp(confint.default(final_glm)[, 1]), high = exp(confint.default(final_glm)[, 2])) |>
  filter(term != "(Intercept)")
kable(odds, digits = 2, col.names = c("Input", "Odds ratio", "95% low", "95% high"),
      caption = "Odds ratios of the chosen model, trained on FY2022-FY2025 (Wald intervals)")
```

| Input               | Odds ratio | 95% low | 95% high |
|:--------------------|-----------:|--------:|---------:|
| level\$250-599      |      10.71 |    5.38 |    21.30 |
| level\$600-1,199    |      57.98 |   24.47 |   137.40 |
| level\$1,200-25,000 |      84.67 |   24.76 |   289.55 |
| levelabove \$25,000 |      26.17 |    1.19 |   576.43 |
| log1p(total)        |       1.34 |    0.98 |     1.82 |
| log1p(total_prev)   |       1.07 |    0.95 |     1.21 |
| log1p(max_before)   |       1.19 |    1.03 |     1.39 |
| yrs_band            |       0.97 |    0.93 |     1.01 |
| yrs_since_band      |       0.87 |    0.74 |     1.03 |
| never_bandTRUE      |       0.46 |    0.11 |     1.84 |
| credit_years        |       1.09 |    0.93 |     1.27 |

Odds ratios of the chosen model, trained on FY2022-FY2025 (Wald
intervals)

This year’s giving level drives the ranking. The giving levels have the
largest odds ratios in the table, and they rise with each level up to
the band. A higher best earlier year also points toward band giving.
Each odds ratio assumes the other inputs don’t change, which real donors
can’t do, because the history inputs move with the giving level. The
table shows direction, not size. The other inputs’ intervals include 1,
and the collinearity check in an individual notebook found the
band-history inputs overlap. These Wald intervals also treat each
weighted row as independent, which makes them too narrow.

A ROC-AUC near 0.94 makes the problem look easier than it is. An
individual notebook showed, for any gift, that much of a high ROC-AUC
comes from separating recent givers from lapsed ones. Here this year’s
giving level does most of that work. The harder and more useful test is
people not yet in the band.

``` r
# Where the ranking is hard: people not yet in the band and people never in the band. The data dictionary asks for
# people never nominated in any trial year separately.
subgroups <- bind_rows(`everyone` = test_best,
                       `not in the band this year` = filter(test_best, !in_band(total)),
                       `never in the band` = filter(test_best, never_band),
                       `never selected in any trial year` = filter(test_best, !constituent_id %in% ever_selected),
                       .id = "group") |>
  summarise(rows = n(), band_givers = sum(y), rule = roc_auc(rule, y), model = roc_auc(score, y), .by = group)
sg <- function(g, col) subgroups[[col]][subgroups$group == g]  # one group's value, for the text
kable(subgroups, digits = 3, format.args = list(big.mark = ","),
      col.names = c("FY2026 test rows", "Rows", "Band givers", "Rule ROC-AUC", "Chosen model ROC-AUC"),
      caption = "ROC-AUC within harder groups, FY2026 test year")
```

| FY2026 test rows | Rows | Band givers | Rule ROC-AUC | Chosen model ROC-AUC |
|:---|---:|---:|---:|---:|
| everyone | 32,221 | 65 | 0.929 | 0.937 |
| not in the band this year | 32,137 | 24 | 0.809 | 0.832 |
| never in the band | 32,008 | 18 | 0.749 | 0.780 |
| never selected in any trial year | 31,106 | 30 | 0.851 | 0.871 |

ROC-AUC within harder groups, FY2026 test year

Among people not in the band this year, the model’s ROC-AUC is 0.832,
compared with 0.809 for the rule. Among people never in the band, it’s
0.780 compared with 0.749. The model’s lead over the rule is larger in
these groups, which is where new prospects come from. People never
selected in any trial year, a group the data dictionary asks to see on
its own, have a ROC-AUC of 0.871 for the model and 0.851 for the rule.

## 7. Business validation

The business statement’s tests are a list with three times the band
givers of a random list, and a list that improves on current practice.
The chart shows band givers found as the list grows, for the rule and
the best setting of each family. The grey line marks the officers’
capacity.

``` r
sizes <- seq(0, 1500, by = 10)  # the curves are flat beyond about 1,500 names
gains <- imap(test_scores, \(s, m) tibble(model = m, names = sizes, found = map_dbl(sizes, \(k) hits_at(s, test$y, k)))) |>
  list_rbind()
# One colour per model family in a fixed order (a validated colour-blind-safe palette); the rule is grey and dashed.
gains <- mutate(gains, family = case_when(model == "rule" ~ "rule (current practice)",
                                          model == "logistic regression" ~ "logistic regression",
                                          str_starts(model, "random forest") ~ "random forest",
                                          .default = "gradient boosting"))
family_colours <- c(`logistic regression` = "#2a78d6", `random forest` = "#eb6834",
                    `gradient boosting` = "#1baf7a", `rule (current practice)` = "#52514e")
ggplot(gains, aes(names, found, colour = family, linetype = family == "rule (current practice)")) +
  geom_vline(xintercept = list_size, colour = "grey80") +
  geom_line(linewidth = 0.8) +
  scale_colour_manual(values = family_colours, breaks = names(family_colours)) +
  scale_linetype_manual(values = c(`FALSE` = "solid", `TRUE` = "22"), guide = "none") +
  scale_x_continuous(labels = comma) +
  labs(x = "Names on the list", y = "Band givers found", colour = NULL) +
  theme_minimal() +
  theme(legend.position = "bottom", panel.grid.minor = element_blank())
```

<img src="group_model_figures/gains-1.png"
data-fig-alt="Line chart of band givers found against list size from 0 to 1,500 names for the rule and the three models; the curves nearly overlap."
alt="Band givers found by list size, FY2026 test year" />

The rule and all three models pass the threshold by a wide margin. A
random list of 1,000 names from the FY2026 pool would contain about 2.0
band givers. The logistic list contains 56.0, a lift of 27.8. Current
practice comes close at that size. The model improves on current
practice in where it places band givers within the list and in how it
ranks new prospects. In a full list it finds about as many as the rule.

A list helps only if contact changes what donors give, and the
cultivation trial tests that. Each year officers nominated 125 donors
under \$1,200 per portfolio, a random draw kept 31 from contact, and
officers contacted the rest. The chunk below compares the two arms,
first in portfolios that had adopted the officer program and then in the
rest.

``` r
# The trial: officers nominated 125 donors under $1,200 per portfolio and year, and a random draw held 31 back.
trial <- cultivation |>
  left_join(select(person_year, constituent_id, fiscal_year, sel_total = total), by = by_year) |>
  left_join(transmute(person_year, constituent_id, fiscal_year = fiscal_year - 1, next_total = total,
                      next_own = own, next_daf = daf), by = by_year) |>
  mutate(across(c(sel_total, next_total, next_own, next_daf), \(v) coalesce(v, 0)),
         y = as.integer(in_band(next_total)),
         contacted = as.integer(contacted),
         tier = factor(case_when(sel_total < 250 ~ "$1-249", sel_total < 600 ~ "$250-599", .default = "$600-1,199")),
         portfolio_year = paste(portfolio_id, fiscal_year))
adopted <- filter(trial, program_adopted)

# Balance check: if the draw was random, selection-year giving can't tell the two arms apart (ROC-AUC near 0.5).
balance_auc <- roc_auc(trial$sel_total, trial$contacted)

# Wilson interval for one share, and Newcombe's interval for a difference of two shares.
wilson <- function(events, n, z = qnorm(0.975)) {
  p <- events / n
  centre <- (p + z^2 / (2 * n)) / (1 + z^2 / n)
  half <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / (1 + z^2 / n)
  c(centre - half, centre + half)
}
newcombe <- function(e1, n1, e0, n0) {
  p1 <- e1 / n1
  p0 <- e0 / n0
  w1 <- wilson(e1, n1)
  w0 <- wilson(e0, n0)
  c(p1 - p0 - sqrt((p1 - w1[1])^2 + (w0[2] - p0)^2), p1 - p0 + sqrt((w1[2] - p1)^2 + (p0 - w0[1])^2))
}
# Band givers next year by arm, for portfolios that had adopted the officer program and those that hadn't.
effect_table <- function(d) {
  d |>
    summarise(held_events = sum(y[contacted == 0]), held_n = sum(contacted == 0),
              contacted_events = sum(y[contacted == 1]), contacted_n = sum(contacted == 1)) |>
    mutate(effect = 100 * (contacted_events / contacted_n - held_events / held_n),
           low  = 100 * newcombe(contacted_events, contacted_n, held_events, held_n)[1],
           high = 100 * newcombe(contacted_events, contacted_n, held_events, held_n)[2])
}
by_adoption <- bind_rows(`adopted the program` = effect_table(adopted),
                         `not yet adopted` = effect_table(filter(trial, !program_adopted)), .id = "portfolios")
tiers <- adopted |> group_by(tier) |> group_modify(\(d, k) effect_table(d)) |> ungroup()
adopted_effect <- filter(by_adoption, portfolios == "adopted the program")
other_effect   <- filter(by_adoption, portfolios == "not yet adopted")
top_tier       <- filter(tiers, tier == "$600-1,199")
kable(by_adoption, digits = 1, caption = "Band givers next year by arm (effect in percentage points, 95% interval)")
```

| portfolios | held_events | held_n | contacted_events | contacted_n | effect | low | high |
|:---|---:|---:|---:|---:|---:|---:|---:|
| adopted the program | 8 | 372 | 85 | 1128 | 5.4 | 2.9 | 7.4 |
| not yet adopted | 14 | 620 | 63 | 1880 | 1.1 | -0.6 | 2.4 |

Band givers next year by arm (effect in percentage points, 95% interval)

``` r
kable(tiers, digits = 1, caption = "Adopted portfolios by selection-year giving tier (effect in points)")
```

| tier        | held_events | held_n | contacted_events | contacted_n | effect |  low | high |
|:------------|------------:|-------:|-----------------:|------------:|-------:|-----:|-----:|
| \$1-249     |           0 |    177 |                5 |         550 |    0.9 | -1.3 |  2.1 |
| \$250-599   |           3 |    138 |               24 |         380 |    4.1 | -0.4 |  7.4 |
| \$600-1,199 |           5 |     57 |               56 |         198 |   19.5 |  7.8 | 27.8 |

Adopted portfolios by selection-year giving tier (effect in points)

``` r
# Extra next-year dollars per contacted nominee, with stratum fixed effects and person-clustered errors.
dollar_fit <- function(d, v) {
  lm_robust(reformulate("contacted", v), data = d, fixed_effects = ~portfolio_year,
            clusters = constituent_id, se_type = "CR2") |> tidy()
}
# Sponsor credits count toward the band but stay out of the dollar measures, as in the individual notebook it reuses.
trial <- mutate(trial, own_plus_daf = next_own + next_daf)
adopted <- filter(trial, program_adopted)
dollars <- bind_rows(dollar_fit(adopted, "next_own"), dollar_fit(adopted, "own_plus_daf"),
                     dollar_fit(trial, "next_own")) |>
  mutate(portfolios = c("adopted", "adopted", "all")) |>
  select(portfolios, outcome, estimate, conf.low, conf.high)
kable(dollars, digits = 1, caption = "Extra next-year dollars per contacted nominee (95% interval)")
```

| portfolios | outcome      | estimate | conf.low | conf.high |
|:-----------|:-------------|---------:|---------:|----------:|
| adopted    | next_own     |     22.9 |      1.7 |      44.1 |
| adopted    | own_plus_daf |     49.4 |     22.9 |      76.0 |
| all        | next_own     |      8.3 |     -5.0 |      21.6 |

Extra next-year dollars per contacted nominee (95% interval)

``` r
# The band label without donor-advised fund credits, adopted portfolios.
no_daf <- effect_table(mutate(adopted, y = as.integer(in_band(next_total - next_daf))))
```

The draw looks random. Selection-year giving separates the two arms with
a ROC-AUC of 0.506, which is what chance alone would give. In adopted
portfolios, 8 of 372 held-out nominees gave in the band the next year,
compared with 85 of 1,128 contacted nominees. That’s a gain of 5.4
points, with a 95% interval of 2.9 to 7.4 points. In portfolios that
hadn’t adopted the program, the gain was 1.1 points, with an interval of
−0.6 to 2.4 points. Among adopted nominees who gave \$600 to \$1,199,
the gain was 19.5 points. These intervals treat each nomination as
independent, although officers nominated some people in more than one
year.

In dollars, contact added about \$23 in own payments per contacted
nominee in adopted portfolios, with an interval of \$1.7 to \$44.1. With
donor-advised fund credits counted, it added about \$49. Across all
portfolios, the own-payment gain was \$8.3, with an interval that
includes zero. An individual notebook didn’t find a clear effect of
contact on same-year giving across all portfolios. That’s a different
question, because contact aims to change the following year. Without
donor-advised fund credits in the band label, the adopted gain is 3.8
points.

Whether the officer program itself raised the effect remains open.
Adoption wasn’t randomized, so the larger gain in adopted portfolios may
reflect other differences between portfolios. A placebo check in an
individual notebook found a small gap between the first two adopters and
the rest before adoption, reported without an interval. The data
dictionary also asks for crossing-propensity results with the contacted
indicator as a model input. Section 5’s models leave contact out, and
the trial compares the two arms directly. That request is only partly
met.

## 8. A second model for donors who stop giving

Officers also need to know who might stop giving. This model predicts
which people who gave in year t give nothing in year t + 1. It reuses
the band model’s rows, folds and test year. It adds two inputs from an
individual notebook’s lapse work, years with a gift and average giving
per year with a gift. The simple rule ranks the lowest average givers
first, and that notebook found it close to a forest.

``` r
# Same rows and folds; the outcome is no gift at all next year. Two inputs come from the team's lapse work:
# years with a gift so far and the average total per year with a gift.
lapse_form <- lapse ~ level + log1p(total) + log1p(total_prev) + log1p(max_before) + yrs_band + yrs_since_band +
  never_band + credit_years + log1p(gave_years) + log1p(avg_total)
lapse_features <- function(d) mutate(features(d), log_gave_years = log1p(d$gave_years), log_avg_total = log1p(d$avg_total))
fit_lapse <- list(
  `logistic regression` = function(d) {
    fit <- withCallingHandlers(
      glm(lapse_form, family = binomial, data = d, weights = w),
      warning = \(cnd) if (grepl("non-integer #successes", conditionMessage(cnd))) invokeRestart("muffleWarning"))
    \(new) predict(fit, new, type = "response")
  },
  `random forest` = function(d) {
    fit <- ranger(x = lapse_features(d), y = factor(d$lapse), probability = TRUE, num.trees = 100,
                  min.node.size = 100, case.weights = d$w, seed = seed_val, num.threads = n_threads)
    \(new) predict(fit, lapse_features(new), num.threads = n_threads)$predictions[, "1"]
  },
  # The simple rule: the lowest average giving per year first.
  `lowest average giving first` = function(d) \(new) -new$avg_total)

# Share of next year's lapsers among the riskiest 20% of names.
capture_20 <- function(score, y) hits_at(score, y, round(0.2 * length(y))) / sum(y)
lapse_cv <- map(1:5, \(k) {
  fit_rows <- filter(train, fold != k)
  held     <- filter(train, fold == k)
  imap(fit_lapse, \(f, m) tibble(model = m, fold = k, roc_auc = roc_auc(f(fit_rows)(held), held$lapse))) |> list_rbind()
}) |>
  list_rbind() |>
  summarise(cv_roc_auc = mean(roc_auc), .by = model)
lapse_test <- imap(fit_lapse, \(f, m) {
  s <- f(train)(test)
  tibble(model = m, test_roc_auc = roc_auc(s, test$lapse), test_capture_20 = capture_20(s, test$lapse))
}) |>
  list_rbind()
lapse_table <- left_join(lapse_cv, lapse_test, by = "model")
lapse_rate26 <- mean(test$lapse)
lp <- function(m, col) lapse_table[[col]][lapse_table$model == m]  # one model's value, for the text
kable(lapse_table, digits = 3,
      col.names = c("Model", "Cross-validation ROC-AUC", "FY2026 ROC-AUC", "FY2026 lapsers in riskiest 20%"),
      caption = "Who stops giving: cross-validation and the FY2026 test")
```

| Model | Cross-validation ROC-AUC | FY2026 ROC-AUC | FY2026 lapsers in riskiest 20% |
|:---|---:|---:|---:|
| logistic regression | 0.749 | 0.765 | 0.499 |
| random forest | 0.769 | 0.783 | 0.514 |
| lowest average giving first | 0.676 | 0.677 | 0.445 |

Who stops giving: cross-validation and the FY2026 test

Lapse is common. Of the people in the FY2026 test rows, who gave in
FY2025, 20.7% gave nothing in FY2026. The forest ranks lapsers best,
with an FY2026 ROC-AUC of 0.783, compared with 0.765 for logistic
regression and 0.677 for the simple rule. Its riskiest 20% of names
contain 51.4% of next year’s lapsers, compared with 44.5% for the rule.
Here the forest adds more over a simple rule than it does for band
giving.

## 9. Results

These are the main points from the group modeling work.

- **A simple rule already meets the business thresholds.** Ranking by
  this year’s giving level gives an FY2026 ROC-AUC of 0.929 and a lift
  of 27.4 in a list of 1,000 names, far beyond the targets.
- **Logistic regression is the chosen model, and it improves on the rule
  modestly.** Its FY2026 PR-AUC is 0.485, compared with 0.403 for the
  rule, and it ranks people outside the band better than the rule does.
- **In cross-validation, tree models didn’t justify their extra
  complexity.** The best forest scored within one standard error of
  logistic regression, and boosting scored lower. Both tree models did
  better on the FY2026 test, and the forest is the model to retest next
  year.
- **Out-of-sample estimates are close to the in-sample score.**
  Cross-validated ROC-AUC is 0.955 and the FY2026 test gives 0.937,
  compared with 0.963 in-sample.
- **Contact matters most where the program runs.** In the synthetic
  trial, contact raised band giving by 5.4 points in adopted portfolios
  and by 1.1 points elsewhere, with an interval that includes zero.
- **A forest finds likely lapsers best.** Its riskiest 20% of names
  contain 51.4% of next year’s lapsers.

Modeling can solve the ranking part of the business problem. Among
people officers didn’t contact that year, a list built from giving
history finds 56 of next year’s 65 band givers within the officers’
capacity. Another 54 of FY2026’s band givers were nominees officers
contacted the year before, and the list covers only part of the year’s
band giving. The model ranks new prospects better than current practice,
though in a list of 1,000 names the gain is small. The trial estimates
what contact adds. It raises band giving most in portfolios running the
officer program and among donors already giving \$600 to \$1,199, who
need the smallest increase to cross \$1,200. But the trial is synthetic,
and the station would need its own held-out test before relying on it.

The model expected 57.5 band givers in FY2026, and 65 occurred. One year
is too little to judge calibration. Scoring counts each held-out nominee
once, although training weighted them. All results come from synthetic
data and one test year, and the ranking models describe donors officers
didn’t contact that year.

## Appendix: Individual notebooks

Each team member first built an individual modeling notebook. Those
notebooks answer related questions with different targets and tests, and
their numbers differ from this notebook’s for that reason. We typed the
figures in this table from each notebook’s printed output instead of
computing them here.

| Notebook | Target and test | Main results there | How this notebook differs |
|----|----|----|----|
| Ian Christiansen, `team/IanChristiansen/Individual_Modeling_IC.qmd` | Any gift next year, scored for everyone who ever gave, with training on FY2022-FY2024, validation on FY2025, and a test on FY2026. Lapse among last year’s donors, with expanding-window validation on FY2023-FY2025 and a test on FY2026. | Random forest ROC-AUC of 0.9240 for any gift in FY2026. Lapse forest ROC-AUC of 0.7205. The forest’s riskiest 20% caught 44.71% of non-returners, and the lowest average givers 44.28%. Contact assignment ROC-AUC of 0.506 in FY2025. Placebo difference-in-differences of −1.60 points in the any-gift rate. | The band as the target, scored only for last year’s givers. Soft credits count, organization accounts are out, and people contacted that year are out of training. |
| Helen He, `team/yutong_he/yutong_model.qmd` | \$1,200 or more with no upper limit, among prior-year donors. A rolling out-of-time test on FY2023-FY2025 and a final test on FY2026. | FY2026 logistic regression PR-AUC of 0.427 and ROC-AUC of 0.939. A one-variable benchmark scored 0.371 and 0.938. The top 10% captured 0.902 of positives, and the benchmark’s top 10% 0.919. | The \$25,000 upper limit, legacy gifts counted, organization accounts out, and people contacted that year out of training. |
| Phan Chung, `team/PhanChung/Modelingupdated_PhanC.ipynb` | \$1,200 or more with no upper limit. Five-fold cross-validation on outcome years FY2022-FY2026, grouped by spouse household, with no labelled test year. | Gradient boosting and logistic regression each had a mean cross-validated ROC-AUC of 0.96 and average precision of 0.40 across folds. A random forest scored 0.93 and 0.31 on the same measures. Soft-credit rows were 3,165 of 161,432 but had 302 of the 495 positives. That notebook picked gradient boosting as its final model. | The \$25,000 upper limit, a labelled test year, legacy gifts counted, organization accounts out, people contacted that year out of training, and R in place of Python. |
| Rex Linder, `team/rex/model.qmd` | The band. A forward test on FY2024-FY2026 and person-level cross-validation. | FY2026 ROC-AUC of 0.937 for logistic regression and 0.929 for the giving-level rule. A trial gain of 5.4 points in adopted portfolios. | Household folds, forest and boosting compared, and a lapse model added. |

This notebook reproduces the two FY2026 ROC-AUC figures from the last
row exactly, because it trains logistic regression on the same rows with
the same weights. Of the notebooks that ranked band or \$1,200-or-more
givers, none found a tree model that clearly beat logistic regression.
Where a notebook compared a simple prior-giving benchmark across all its
donors, the benchmark came close on ROC-AUC. Among recently active
donors, one notebook found its forest clearly ahead of a recency-only
benchmark. The fuller models gained most on PR-AUC in the notebooks that
reported it. This notebook’s FY2026 test gives the first sign that a
forest might rank band givers better. This lapse forest uses more inputs
and a different population than the one in the first row. Either could
explain its larger lead over the simple rule.

## Contributions

- **Ian Christiansen**
  (`team/IanChristiansen/Individual_Modeling_IC.qmd`): models of any
  gift and of lapse, the breakdown of why ROC-AUC runs high, and the
  checks on contact assignment and program adoption.
- **Helen He** (`team/yutong_he/yutong_model.qmd`): a one-variable
  benchmark model, rolling out-of-time validation and list metrics tied
  to outreach capacity.
- **Phan Chung** (`team/PhanChung/Modelingupdated_PhanC.ipynb`): the
  comparison of three model families ranked by average precision,
  cross-validation grouped by spouse household and the soft-credit
  subgroup results.
- **Rex Linder** (`team/rex/model.qmd`): the band ranking with the
  giving-level rule, the cultivation trial analysis and the assembly of
  this group notebook with Claude Code.

## Claude Code use note

One of us assembled this notebook with Claude Code, Anthropic’s AI
coding assistant, as the Contributions list shows. AI agents summarized
each individual notebook and reviewed the plan for this synthesis, and
the team member who assembled the notebook approved the plan before any
code existed. Claude Code wrote the code and drafted the prose. Every
computed result in the text comes from inline code that reads the
objects computed before it. Claude Code checked the typed figures in the
appendix with each notebook’s printed output. The code ran end to end
from the repo root before any prose existed. Independent verifier agents
then checked the numbers, the rubric coverage, and the appendix. Claude
Code fixed the problems they confirmed, except one data-cleaning choice
kept to match the group’s exploratory analysis. The prose passes the
Vale linter with the Microsoft and ai-tells styles, except for the first
person this notebook uses on purpose and the rubric’s own terms.
