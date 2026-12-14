# Builds the dashboard's data from the files team/rex/model_final.qmd writes.
# Run from the project root after rendering model_final: Rscript dashboard/build_data.R
# Writes dashboard/data/list.json, dashboard/data/curve.json and dashboard/numbers.csv (the number register).
# Base R and jsonlite only, so anyone who can render the site can run it.

src <- "team/rex/model_final_dashboard"
out <- "dashboard/data"
dir.create(out, showWarnings = FALSE)

top <- read.csv(file.path(src, "list.csv"))
curve <- read.csv(file.path(src, "curve.csv"))
trial <- read.csv(file.path(src, "trial.csv"))
values <- read.csv(file.path(src, "values.csv"))
v <- setNames(values$value, values$name)
stopifnot(nrow(top) == 1000, identical(top$rank, 1:1000), nrow(curve) == 1000, !anyDuplicated(values$name))

cutoff <- v[["cutoff"]]
at <- function(k) curve[curve$names_contacted == k, ]

# Next year's marks on the example list: a random quarter of the top names is set aside, the rest are called
set.seed(20261213)
set_aside <- sample(cutoff, round(cutoff / 4))
top$next_year <- ifelse(top$rank > cutoff, "", ifelse(top$rank %in% set_aside, "Set aside", "Call"))

# Power of a yearly test on the top names, a quarter set aside: a re-run of the team's earlier power simulation (2026-11-30)
sim_power <- function(p0, held_share, odds_ratio, sims = 1000) {
  lp0 <- qlogis(p0); n <- length(p0); n_held <- round(held_share * n)
  mean(vapply(seq_len(sims), function(i) {
    contacted <- sample(rep(c(0L, 1L), times = c(n_held, n - n_held)))
    y <- rbinom(n, 1, plogis(lp0 + contacted * log(odds_ratio)))
    if (sum(y[contacted == 0]) == 0)
      return(sum(y[contacted == 1]) > 0 && fisher.test(table(contacted, y))$p.value < 0.05)
    est <- summary(glm(y ~ contacted + lp0, family = binomial))$coefficients["contacted", ]
    est[["Estimate"]] > 0 && est[["Pr(>|z|)"]] < 0.05
  }, logical(1)))
}
# The simulated test's odds ratio and the low end of its range, to two decimals as the professor-feedback grid used them.
# Same seed and loop order as the 2026-12-13 check run of that simulation, so the draws match it
or_trial <- 4.12
or_weak <- 1.92
stopifnot(round(v[["odds_ratio"]], 2) == or_trial, round(v[["odds_ratio_low"]], 2) == or_weak)
set.seed(20261213)
power <- list()
for (yrs in 1:3) for (or in c(or_trial, or_weak))
  power[[sprintf("%d_%.2f", yrs, or)]] <- sim_power(rep(top$p0[1:cutoff], yrs), 0.25, or)

# The register: every figure the site shows, as shown, with where it comes from
# Halves round up, as a reader and the page's JavaScript expect (R's round() sends 62.5 to 62)
half_up <- function(x, digits = 0) sign(x) * floor(abs(x) * 10^digits + 0.5) / 10^digits
comma <- function(x) formatC(half_up(x), big.mark = ",", format = "d")
dollars <- function(x) paste0("$", formatC(half_up(x, -2), big.mark = ",", format = "d"))
one <- function(x) sprintf("%.1f", half_up(x, 1))
pct <- function(x) paste0(half_up(100 * x), "%")
reg <- list()
add <- function(key, page, figure, value, shown, source) {
  reg[[length(reg) + 1]] <<- data.frame(key = key, page = page, figure = figure, value = value, shown = shown, source = source)
}
mf <- function(what) paste0("model_final.qmd, section 'The cut-off on the dashboard': ", what)
tier <- function(t) trial[trial$tier == t, ]

# Page 1 and the shared cut-off
cut_row <- at(cutoff)
add("cutoff", "1-5", "Names on the shortlist (the cut-off)", cutoff, comma(cutoff), mf("values.csv cutoff"))
add("no_call", "1", "Upgrades among the top names without calls", cut_row$no_contact, comma(cut_row$no_contact), mf("curve.csv no_contact"))
add("with_call", "1", "Upgrades among the top names with calls", cut_row$no_contact + cut_row$added,
    comma(cut_row$no_contact + cut_row$added), mf("curve.csv no_contact + added"))
add("added", "1, 4", "Upgrades the calls add", cut_row$added, comma(cut_row$added), mf("curve.csv added"))
add("credit", "1, 4", "Credited giving the calls add", cut_row$added * v[["dollars_per_added"]],
    dollars(cut_row$added * v[["dollars_per_added"]]), mf("curve.csv added x values.csv dollars_per_added"))
add("own", "1, 4", "Own money the calls add", cut_row$added * v[["own_dollars_per_added"]],
    dollars(cut_row$added * v[["own_dollars_per_added"]]), mf("curve.csv added x values.csv own_dollars_per_added"))
add("added_test_year", "1", "Upgrades the calls add in a test year (three quarters called)", 0.75 * cut_row$added,
    comma(0.75 * cut_row$added), "build_data.R: 0.75 x added")

# Page 2
gain_half <- min(which(top$rank > cutoff & top$gain <= top$gain[cutoff] / 2))
add("list_rows", "2", "Names in the example list", nrow(top), comma(nrow(top)), mf("list.csv rows"))
add("top_600", "2", "Top names who gave $600-1,199", sum(top$level[1:cutoff] == "$600-1,199"),
    comma(sum(top$level[1:cutoff] == "$600-1,199")), mf("list.csv level"))
add("top_250", "2", "Top names who gave $250-599", sum(top$level[1:cutoff] == "$250-599"),
    comma(sum(top$level[1:cutoff] == "$250-599")), mf("list.csv level"))
add("top_under_250", "5", "Top names who gave under $250", sum(top$level[1:cutoff] == "$1-249"),
    comma(sum(top$level[1:cutoff] == "$1-249")), mf("list.csv level"))
add("set_aside", "2, 5", "Top names set aside", length(set_aside), comma(length(set_aside)), "build_data.R: random quarter, seed 20261213")
add("called", "2, 5", "Top names called", cutoff - length(set_aside), comma(cutoff - length(set_aside)), "build_data.R: cut-off less set aside")
add("rank1_adds", "2", "What a call adds for rank 1 (points)", 100 * top$gain[1], one(100 * top$gain[1]), mf("list.csv gain"))
add("cut_adds", "2, 4", "What a call adds at the cut-off (points)", 100 * top$gain[cutoff], one(100 * top$gain[cutoff]), mf("list.csv gain"))
add("half_names", "2", "Names past the cut-off until what a call adds halves", gain_half - cutoff, comma(gain_half - cutoff), mf("list.csv gain"))

# Page 3
all <- tier("All")
add("trial_names", "3", "Names in the simulated test", v[["trial_nominations"]], comma(v[["trial_nominations"]]), mf("values.csv trial_nominations"))
add("trial_shortlists", "3", "Shortlists in the simulated test", v[["trial_shortlists"]], comma(v[["trial_shortlists"]]), mf("values.csv trial_shortlists"))
add("shortlist_size", "3", "Names on each shortlist", v[["trial_nominations"]] / v[["trial_shortlists"]],
    comma(v[["trial_nominations"]] / v[["trial_shortlists"]]), mf("values.csv trial_nominations / trial_shortlists"))
for (t in c("All", "$600-1,199", "$250-599", "$1-249")) {
  r <- tier(t)
  k <- c("All" = "all", "$600-1,199" = "t600", "$250-599" = "t250", "$1-249" = "t1")[[t]]
  add(paste0(k, "_names"), "3", paste("Names,", t), r$held_n + r$contacted_n, comma(r$held_n + r$contacted_n), mf("trial.csv"))
  add(paste0(k, "_aside_n"), "3", paste("Set aside,", t), r$held_n, comma(r$held_n), mf("trial.csv held_n"))
  add(paste0(k, "_aside_up"), "3", paste("Set-aside upgrades,", t), r$held_events, comma(r$held_events), mf("trial.csv held_events"))
  add(paste0(k, "_called_n"), "3", paste("Called,", t), r$contacted_n, comma(r$contacted_n), mf("trial.csv contacted_n"))
  add(paste0(k, "_called_up"), "3", paste("Called upgrades,", t), r$contacted_events, comma(r$contacted_events), mf("trial.csv contacted_events"))
  add(paste0(k, "_aside_pct"), "3", paste("Set aside who upgraded (%),", t), 100 * r$held_events / r$held_n,
      one(100 * r$held_events / r$held_n), mf("trial.csv held_events / held_n"))
  add(paste0(k, "_called_pct"), "3", paste("Called who upgraded (%),", t), 100 * r$contacted_events / r$contacted_n,
      one(100 * r$contacted_events / r$contacted_n), mf("trial.csv contacted_events / contacted_n"))
  add(paste0(k, "_gain"), "3", paste("Gain in points,", t), r$effect, one(r$effect), mf("trial.csv effect"))
}
add("all_low", "3", "Gain range, low end (Newcombe)", all$low, one(all$low), mf("trial.csv low"))
add("all_high", "3", "Gain range, high end (Newcombe)", all$high, one(all$high), mf("trial.csv high"))
# Page 3, step details: per-shortlist split, the rule against the model, and how rare an upgrade is
for (arm in c("called", "aside")) {
  n <- if (arm == "called") all$contacted_n else all$held_n
  add(paste0(arm, "_per_list"), "3", paste("Per shortlist,", arm), n / v[["trial_shortlists"]], comma(n / v[["trial_shortlists"]]),
      mf("trial.csv / values.csv trial_shortlists"))
}
three <- function(x) sprintf("%.3f", x)
for (k in c("rule_roc_auc", "model_roc_auc", "rule_pr_auc", "model_pr_auc"))
  add(k, "3", paste("Cross-validated", k, "(mean of 50 folds)"), v[[k]], three(v[[k]]), mf(paste("values.csv", k)))
add("no_skill_pr", "3", "PR-AUC of a list with no skill (share who upgrade)", v[["no_skill_pr_auc"]], three(v[["no_skill_pr_auc"]]), mf("values.csv no_skill_pr_auc"))
add("rare_one_in", "3", "One upgrade in this many donors a year", 1 / v[["no_skill_pr_auc"]], comma(1 / v[["no_skill_pr_auc"]]), mf("1 / values.csv no_skill_pr_auc"))
# The page calls the model's top "about a third purer"; stop if the scores no longer say so
stopifnot(abs(v[["model_pr_auc"]] / v[["rule_pr_auc"]] - 4 / 3) < 0.1)
# Three example donors under the one boost: chance with a call from the odds ratio, for starting chances of 1%, 5% and 10%
with_call <- function(p0) plogis(qlogis(p0) + log(v[["odds_ratio"]]))
for (start in c(1, 5, 10)) {
  p1 <- with_call(start / 100)
  add(paste0("ex", start, "_with"), "3", paste0("Chance with a call, starting at ", start, "%"), 100 * p1, one(100 * p1), mf("values.csv odds_ratio"))
  add(paste0("ex", start, "_adds"), "3", paste0("Points a call adds, starting at ", start, "%"), 100 * p1 - start, one(100 * p1 - start), mf("values.csv odds_ratio"))
}
for (k in c("hits_test_years", "hits_crossers", "model_hits_149", "rule_hits_149", "chance_hits_149"))
  add(k, "3", paste("Top 149 a year over the test years:", k), v[[k]], comma(v[[k]]), mf(paste("values.csv", k)))

# Page 4 (the slider starts at the cut-off; the other read-offs appear when it moves)
add("list_people", "4", "Names on the whole list", v[["list_people"]], comma(v[["list_people"]]), mf("values.csv list_people"))
add("list_added", "4", "Upgrades added if every name is called", v[["all_names_added"]], comma(v[["all_names_added"]]), mf("values.csv all_names_added"))
add("share_all", "4", "Share of the all-names gain the cut-off brings (%)", 100 * cut_row$added / v[["all_names_added"]],
    pct(cut_row$added / v[["all_names_added"]]), "build_data.R: added at the cut-off / list_added")
for (k in c(150, 500, 1000)) {
  add(paste0("added_", k), "4 (slider)", paste("Upgrades added at", k, "calls"), at(k)$added, comma(at(k)$added), mf("curve.csv added"))
  add(paste0("adds_", k), "4 (slider)", paste("What call", k, "adds (points)"), 100 * top$gain[k], one(100 * top$gain[k]), mf("list.csv gain"))
  add(paste0("credit_", k), "4 (slider)", paste("Credited giving added at", k, "calls"), at(k)$added * v[["dollars_per_added"]],
      dollars(at(k)$added * v[["dollars_per_added"]]), mf("curve.csv added x values.csv dollars_per_added"))
}

# Page 5
for (yrs in 1:3) add(paste0("power_weak_", yrs), "5", paste("Chance a test confirms a weak effect (OR 1.92) after", yrs, "year(s)"),
                     power[[sprintf("%d_1.92", yrs)]], pct(power[[sprintf("%d_1.92", yrs)]]), "build_data.R: power simulation, 1,000 draws")
add("power_trial_1", "5", "Chance a test confirms the simulated effect (OR 4.12) after 1 year", power[["1_4.12"]],
    pct(power[["1_4.12"]]), "build_data.R: power simulation, 1,000 draws")
add("power_weak_or", "5", "Weak call effect used in the power simulation (odds ratio)", or_weak, sprintf("%.2f", or_weak), "build_data.R: or_weak")
add("power_trial_or", "5", "Simulated call effect used in the power simulation (odds ratio)", or_trial, sprintf("%.2f", or_trial), "build_data.R: or_trial")
add("or", "5", "Odds ratio of a call", v[["odds_ratio"]], sprintf("%.2f", v[["odds_ratio"]]), mf("values.csv odds_ratio"))
add("or_low", "5", "Odds ratio, low end (clustered by person)", v[["odds_ratio_low"]], sprintf("%.2f", v[["odds_ratio_low"]]), mf("values.csv odds_ratio_low"))
add("or_high", "5", "Odds ratio, high end (clustered by person)", v[["odds_ratio_high"]], sprintf("%.2f", v[["odds_ratio_high"]]), mf("values.csv odds_ratio_high"))

reg <- do.call(rbind, reg)
stopifnot(!anyDuplicated(reg$key), !anyNA(reg$shown), length(set_aside) == round(cutoff / 4))
write.csv(reg, "dashboard/numbers.csv", row.names = FALSE)

# The rows the page's JavaScript draws: the example list and the running total for the slider
writeLines(jsonlite::toJSON(data.frame(rank = top$rank, id = top$constituent_id, level = top$level,
                                       p0 = half_up(100 * top$p0, 1), p1 = half_up(100 * top$p1, 1),
                                       adds = half_up(100 * top$gain, 1), next_year = top$next_year), digits = NA),
           file.path(out, "list.json"))
# added keeps six decimals, because the page rounds it for display and a second rounding showed 33.49993 as 34
writeLines(jsonlite::toJSON(data.frame(k = curve$names_contacted, added = half_up(curve$added, 6),
                                       adds = half_up(100 * top$gain, 1),
                                       credit = half_up(curve$added * v[["dollars_per_added"]], -2),
                                       own = half_up(curve$added * v[["own_dollars_per_added"]], -2)), digits = NA),
           file.path(out, "curve.json"))
cat("Wrote", nrow(reg), "figures to dashboard/numbers.csv and the list and curve to", out, "\n")
