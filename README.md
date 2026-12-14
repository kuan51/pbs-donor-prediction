# MSBA Capstone - PBS Utah donor prediction (Group 4)

**[View the project site: dashboard and team notebooks](https://kuan51.github.io/pbs-donor-prediction/)**

Team workspace for the IS 6813 capstone. The data is synthetic; see the data repo's README.

## Project Overview
Following the loss of approximately $2.2 million in annual federal funding, our group explored how PBS Utah could increase donor contributions and better allocate its fundraising resources. Our project focused on band crossers, defined as donors who contributed less than $1,200 one year and between $1,200 and $25,000 the following year. Using simulated data provided by the University of Utah's MSBA program, we found that simple sorting performed nearly as well as logistic regression. We then explored uplift modeling to identify donors most likely to cross into the band because of outreach. Donors contributing between $600 and $1,199 annually showed the strongest estimated response. We recommend that PBS Utah use its own donor data to rank potential band crossers, randomly assign treatment and control groups, and evaluate giving outcomes the following year. Repeating this process annually could help PBS Utah refine its uplift model, determine an appropriate outreach threshold, increase donor contributions, and make better use of gift officer time.


## Layout

| Folder | What goes here |
|---|---|
| `deliverables/` | Group submissions. The final deliverable lives here. |
| `team/<name>/` | Each person's working notebooks. Rex's are in `team/rex/`. |
| `data/` | `data_sanitization.qmd` (the cleaning notebook) and `README.md` (how to use the clean tables). |
| `data/r/` | Clean tables as `.rds` for R, written by `data/data_sanitization.qmd`. Generated, never hand-edited. |
| `data/py/` | The same clean tables as `.parquet` for Python. Generated, never hand-edited. |
| `reference/` | Data dictionaries, the entity relationship diagram, Q&A notes. |

## Setup

1. Clone the data repo **next to** this folder, so the two are siblings:

   ```bash
   git lfs install
   git clone https://github.com/jefftwebb/donor_prediction_capstone_project.git
   cd donor_prediction_capstone_project
   git lfs pull
   ```

   As of 2026-10-03, `tables/passport_viewing.csv` stays a 133-byte pointer after `git lfs pull`, because the data repo's `.gitattributes` still lists the file's old name. Until that is fixed there, fetch it by hand in Git Bash (not PowerShell), from inside the data repo:

   ```bash
   git cat-file -p HEAD:tables/passport_viewing.csv | git lfs smudge > tables/passport_viewing.csv
   ```

   Git then shows that one file as modified. That is expected; do not commit it.

2. R packages used: `tidyverse`, `janitor`, `knitr`, `nanoparquet`. Python users need `pandas` and `pyarrow`.

3. Build the clean tables once, from this folder:

   ```bash
   quarto render data/data_sanitization.qmd
   ```

4. In your own notebook, load a clean table:

   ```r
   unite_payments <- readRDS("data/r/unite_payments.rds")
   ```

   ```python
   import pandas as pd
   unite_payments = pd.read_parquet("data/py/unite_payments.parquet")
   ```

Rules for working here are in [CONVENTIONS.md](CONVENTIONS.md).
