# Conventions

Current rules for this project. Edit in place when a rule changes.

## Where things go

- Personal work goes in `team/<your-name>/`. Do not edit another person's folder.
- Group submissions go in `deliverables/`.
- Reference material (dictionaries, diagrams, notes) goes in `reference/`.

## Data

- Raw CSVs live in the sibling folder `../donor_prediction_capstone_project/tables/`. Never edit them.
- Clean tables come only from `data/data_sanitization.qmd`, which writes `data/r/<table>.rds` (R) and `data/py/<table>.parquet` (Python). The two hold the same rows and columns. Both folders are gitignored: project data never goes on GitHub.
- To change how a column is cleaned, change that notebook and re-render. Do not patch an `.rds` or `.parquet` by hand.
- Every cleaning change is listed in the notebook with why and how. Removed rows are counted, never dropped silently.
- Columns that hold one placeholder value or are 100% blank in the synthetic data are dropped. Each one is listed in the notebook's "Dropped columns" table.
- The constituent key is named `constituent_id` in every clean table (`constituent_id_1`, `constituent_id_2` in the legacy payments).

## Paths

- `_quarto.yml` sets `execute-dir: project`, so every notebook runs from the project root.
- Write paths from the root: `data/r/unite_payments.rds`, not `../../data/r/...`.

## R

- Load packages with `library()` or `pacman::p_load()`. `p_load()` installs a missing package without asking, so check its list before you render someone else's notebook. Do not put `install.packages()` in a notebook.
