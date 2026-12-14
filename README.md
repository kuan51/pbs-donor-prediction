<div align="center">

# 📺 PBS Utah Donor Prediction

**Which donors should a gift officer call next?**<br>IS 6813 MSBA Capstone · Group 4 · University of Utah · Fall 2026

![Quarto](https://img.shields.io/badge/Quarto-website-2E4FA0) ![R](https://img.shields.io/badge/R-4.6-276DC3) ![Python](https://img.shields.io/badge/Python-pandas-3776AB) ![data](https://img.shields.io/badge/data-synthetic-F2A900) ![license](https://img.shields.io/badge/license-MIT-6C757D)

### [🌐 Project site](https://kuan51.github.io/pbs-donor-prediction/) · [📊 Dashboard](https://kuan51.github.io/pbs-donor-prediction/dashboard.html) · [📓 Team notebooks](https://kuan51.github.io/pbs-donor-prediction/notebooks.html)

</div>

<a href="https://kuan51.github.io/pbs-donor-prediction/dashboard.html"><img src="docs/readme/dashboard.png" alt="The dashboard's Gain page: the first 520 calls add about 67 upgrades"></a>

## 📖 Project overview

Following the loss of approximately $2.2 million in annual federal funding, our group explored how PBS Utah could increase donor contributions and better allocate its fundraising resources. Our project focused on band crossers, defined as donors who contributed less than $1,200 one year and between $1,200 and $25,000 the following year. Using simulated data provided by the University of Utah's MSBA program, we found that simple sorting performed nearly as well as logistic regression. We then explored uplift modeling to identify donors most likely to cross into the band because of outreach. Donors contributing between $600 and $1,199 annually showed the strongest estimated response. We recommend that PBS Utah use its own donor data to rank potential band crossers, randomly assign treatment and control groups, and evaluate giving outcomes the following year. Repeating this process annually could help PBS Utah refine its uplift model, determine an appropriate outreach threshold, increase donor contributions, and make better use of gift officer time.

## 🤝 Team

<table><tr><td align="center"><a href="https://github.com/ian7764"><img src="https://github.com/ian7764.png?size=120" width="72" alt="Ian Christiansen"><br><b>Ian Christiansen</b></a></td><td align="center"><a href="https://github.com/PhanChung09"><img src="https://github.com/PhanChung09.png?size=120" width="72" alt="Phan Chung"><br><b>Phan Chung</b></a></td><td align="center"><a href="https://github.com/helen0725"><img src="https://github.com/helen0725.png?size=120" width="72" alt="Yutong He"><br><b>Yutong He</b></a></td><td align="center"><a href="https://github.com/kuan51"><img src="https://github.com/kuan51.png?size=120" width="72" alt="Rex Linder"><br><b>Rex Linder</b></a></td></tr></table>

## 🗂️ Repository layout

| Folder | What goes here |
|---|---|
| `deliverables/` | Group submissions. The final deliverable lives here. |
| `team/<name>/` | Each person's working notebooks. Rex's are in `team/rex/`. |
| `data/` | `data_sanitization.qmd` (the cleaning notebook) and `README.md` (how to use the clean tables). |
| `data/r/` | Clean tables as `.rds` for R, written by `data/data_sanitization.qmd`. Built on your computer, never committed. |
| `data/py/` | The same clean tables as `.parquet` for Python. Built on your computer, never committed. |
| `reference/` | Data dictionaries, the entity relationship diagram, Q&A notes. |

## ⚙️ Setup

<details>
<summary><b>Clone the data, build the clean tables, load them</b></summary>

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

</details>

📏 Rules for working here are in [CONVENTIONS.md](CONVENTIONS.md).

> [!NOTE]
> Every donor in this project is simulated; see the data repo's README. Not made or endorsed by PBS or PBS Utah.
