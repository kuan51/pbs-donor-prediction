# MSBA Capstone - PBS Utah donor prediction (Group 4)

Team workspace for the IS 6813 capstone. The data is synthetic; see the data repo's README.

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
