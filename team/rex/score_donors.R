# Model 1 on new data: read the tables, build the inputs the way model_final.qmd builds them,
# and score them with the saved fit in model1_fit.rds. Nothing in this file fits a model.
# Used by test_new_data.qmd.

library(tidyverse)

# Fiscal years run July to June, and the band is $1,200 to $25,000 in one fiscal year
fy <- function(date) year(date) + (month(date) >= 7)
in_band <- function(x) x >= 1200 & x <= 25000

# The tables and the columns each one needs. Only the payments table is required
needed_columns <- list(
  unite_payments                = c("constituent_id", "credit_date", "payment_amount"),
  soft_credits                  = c("constituent_id", "credit_date", "credit_amount"),
  team_approach_legacy_payments = c("constituent_id_1", "gift_date", "payment_amount"),
  cultivation                   = c("constituent_id", "fiscal_year", "contacted", "holdout")
)
date_columns <- c(unite_payments = "credit_date", soft_credits = "credit_date",
                  team_approach_legacy_payments = "gift_date")

# One table from data_dir as .rds or .csv, or NULL when neither file is there
read_table <- function(data_dir, name) {
  rds <- file.path(data_dir, paste0(name, ".rds"))
  csv <- file.path(data_dir, paste0(name, ".csv"))
  if (file.exists(rds)) return(readRDS(rds))
  # Ids stay text, so leading zeros survive; every other column gets its type guessed
  if (file.exists(csv)) return(read_csv(csv, col_types = cols(.default = col_character())) |>
                                 mutate(across(!any_of(c("constituent_id", "constituent_id_1")), parse_guess)))
  NULL
}

# Read every table, then stop with a plain message if the folder, the payments table, a column or a date is wrong
read_pbs_tables <- function(data_dir) {
  if (!dir.exists(data_dir)) {
    stop("The data folder does not exist: ", data_dir, ". Set data_dir in the settings chunk.", call. = FALSE)
  }
  tables <- map(set_names(names(needed_columns)), \(name) read_table(data_dir, name)) |> compact()
  if (is.null(tables$unite_payments)) {
    stop("No payments table in ", data_dir, ". Expected unite_payments.rds or unite_payments.csv.", call. = FALSE)
  }
  missing <- imap(tables, \(d, name) setdiff(needed_columns[[name]], names(d))) |> compact()
  if (length(missing) > 0) {
    stop("Columns missing: ", paste(imap_chr(missing, \(cols, name) paste0(name, " needs ", paste(cols, collapse = ", "))),
                                    collapse = "; "), call. = FALSE)
  }
  # Dates read from a CSV can arrive as text, so turn them into dates and stop if any will not convert
  for (name in intersect(names(date_columns), names(tables))) {
    col <- date_columns[[name]]
    dates <- as.Date(tables[[name]][[col]], optional = TRUE)
    if (anyNA(dates) && !anyNA(tables[[name]][[col]])) {
      stop(name, "$", col, " has values that are not dates in the form YYYY-MM-DD.", call. = FALSE)
    }
    tables[[name]][[col]] <- dates
  }
  tables
}

# One row per person per fiscal year: total giving (own payments plus soft credits) and the soft credit part.
# Rows paid by an organisation are dropped, because the person's soft credit already counts those dollars.
build_person_years <- function(tables, org_payer_pattern) {
  # A table that is not there gives NULL here, and bind_rows skips it
  gifts <- bind_rows(
    tables$unite_payments |>
      transmute(constituent_id, fiscal_year = fy(credit_date), amount = payment_amount, is_credit = FALSE),
    if (!is.null(tables$soft_credits)) tables$soft_credits |>
      transmute(constituent_id, fiscal_year = fy(credit_date), amount = credit_amount, is_credit = TRUE),
    if (!is.null(tables$team_approach_legacy_payments)) tables$team_approach_legacy_payments |>
      transmute(constituent_id = constituent_id_1, fiscal_year = fy(gift_date), amount = payment_amount, is_credit = FALSE)
  ) |>
    filter(!is.na(constituent_id), amount > 0)
  if (nzchar(org_payer_pattern)) gifts <- filter(gifts, !str_detect(constituent_id, org_payer_pattern))
  summarise(gifts, total = sum(amount), credit = sum(amount[is_credit]), .by = c(constituent_id, fiscal_year))
}

# Model 1's inputs for every person-year under $1,200, as in the panel-data and the-pool chunks of model_final.qmd.
# y is 1 when the person is in the band the next year, and NA when the next year is not in the data.
build_rows <- function(person_year, levels, cultivation = NULL) {
  by_year <- c("constituent_id", "fiscal_year")
  last_fy <- max(person_year$fiscal_year)
  rows <- person_year |>
    arrange(constituent_id, fiscal_year) |>
    mutate(yrs_band     = cumsum(in_band(total)),
           last_band_fy = cummax(if_else(in_band(total), fiscal_year, 0)),
           max_before   = lag(cummax(total), default = 0),
           credit_years = cumsum(fiscal_year >= 2021 & credit > 0),
           years_given  = row_number(),
           .by = constituent_id) |>
    filter(total < 1200) |>
    left_join(person_year |> transmute(constituent_id, fiscal_year = fiscal_year + 1, total_prev = total), by = by_year) |>
    left_join(person_year |> transmute(constituent_id, fiscal_year = fiscal_year - 1, total_next = total), by = by_year) |>
    mutate(total_prev = coalesce(total_prev, 0),
           outcome_fy = fiscal_year + 1,
           y = if_else(fiscal_year < last_fy, as.integer(in_band(coalesce(total_next, 0))), NA_integer_),
           level = factor(case_when(total < 250 ~ "$1-249", total < 600 ~ "$250-599", .default = "$600-1,199"),
                          levels = levels),
           never_band = last_band_fy == 0,
           yrs_since_band = if_else(never_band, 10, pmin(fiscal_year - last_band_fy, 10)),
           trial_era = fiscal_year >= 2022,
           # The fundraiser's rule: giving level first, then ever in the band, then this year's total
           rule = as.integer(level) * 1e9 + (yrs_band > 0) * 1e8 + total)
  # An officer contact that year changes the outcome, so a contacted row is not a fair test of the base chance
  if (is.null(cultivation)) return(mutate(rows, contacted = FALSE))
  contacts <- cultivation |>
    transmute(constituent_id = as.character(constituent_id), fiscal_year = as.numeric(fiscal_year), contacted) |>
    summarise(contacted = any(contacted), .by = all_of(by_year))
  rows |>
    left_join(contacts, by = by_year) |>
    mutate(contacted = coalesce(contacted, FALSE))
}

# Model 1's base chance from the saved coefficients. This is what predict() does for a glm, written out
score_donors <- function(rows, model) {
  x <- model.matrix(model$terms, rows, xlev = model$xlevels)
  stopifnot(nrow(x) == nrow(rows), identical(colnames(x), names(model$coefficients)))
  as.vector(plogis(x %*% model$coefficients))
}

# The ranking scores of model_final.qmd, copied unchanged: tied scores share their hits
roc_auc <- function(score, y) {
  r <- rank(score)
  n1 <- sum(y == 1)
  n0 <- sum(y == 0)
  (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}
tie_groups <- function(score, y) {
  tibble(score, y) |>
    summarise(n = n(), pos = sum(y), .by = score) |>
    arrange(desc(score)) |>
    mutate(start = cumsum(n) - n, precision = cumsum(pos) / cumsum(n))
}
hits_at <- function(score, y, k) {
  g <- tie_groups(score, y)
  sum(g$pos * pmin(pmax(k - g$start, 0), g$n) / g$n)
}
pr_auc <- function(score, y) {
  g <- tie_groups(score, y)
  sum(g$pos / sum(g$pos) * g$precision)
}

# Check the tie rule on the six rows model_final.qmd works by hand
stopifnot(near(roc_auc(c(3, 3, 2, 2, 2, 1), c(1, 0, 1, 0, 0, 1)), 3.5 / 9),
          near(hits_at(c(3, 3, 2, 2, 2, 1), c(1, 0, 1, 0, 0, 1), 3), 4 / 3))
