# Dashboard

The website: an intro page (`index.qmd`), the dashboard (`dashboard.qmd`), the Team Notebooks page (`notebooks.qmd`), and one page per notebook (`notebook-pages/`) that shows its owner's render under a bar back to the site.
Every number on the site comes from `team/rex/model_final.qmd` on synthetic data, or from `build_data.R` (the set-aside marks and the power simulation). No dashboard figure is typed into its page. The intro page's one outside figure, PBS Utah's FY2025 federal grants, comes from KUED-TV's audited financial statements. The power simulation's two odds ratios, 4.12 and 1.92, are typed in `build_data.R`, which stops if they differ from `model_final`'s.

## Build, from the project root

1. `quarto render team/rex/model_final.qmd`. Its section "The cut-off on the dashboard" writes `team/rex/model_final_dashboard/`.
   In this website project Quarto puts the HTML and Markdown in `_site/team/rex/`. Move both back beside the `.qmd`, where the repo keeps them.
2. `Rscript dashboard/build_data.R`. It writes `dashboard/data/` and the number register `dashboard/numbers.csv` (every figure, as shown, with its source). It needs only base R and jsonlite, and gives the same files on every run.
3. `quarto render --profile site`. It builds `_site/` from the pages that `_quarto-site.yml` lists and copies in the notebook renders. No notebook re-runs.

The site settings live in the `site` profile (`_quarto-site.yml`), so rendering one notebook on its own still runs from the project root.

## Rules

- Synthetic data only. The page holds the top 1,000 names of the example list and nothing more.
- No PBS logo, no PBS Sans, not PBS Blue. Main colour #2E4FA0, Arial, a white top bar, and the footer on every page.
- The Team Notebooks page links each teammate's own render as it is. Two were rendered for the site with stored outputs and no re-run:
  `quarto render team/PhanChung/EDA_PhanC.ipynb --to html -M embed-resources:true` (run on a copy outside the project, then copy the HTML back), and
  `quarto render team/yutong_he/Yutong_He_Individual_EDA.qmd` (needs the duckdb R package; move the HTML back from `_site/` as in step 1).
- Before publishing, check every number against `model_final` and the data again.

## Files

| File | Job |
|---|---|
| `build_data.R` | Turns `model_final`'s files into the page's data and the number register |
| `numbers.csv` | The number register |
| `data/list.json`, `data/curve.json` | The example list and the running total that `dashboard.js` draws |
| `dashboard.js` | The example list's table and the cut-off slider |
| `theme.scss` | Colours, type and layout |
