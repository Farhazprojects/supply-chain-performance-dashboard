# Project 1 plan: supply chain performance dashboard

## Dataset (checked 26 October 2026, not yet downloaded)

| Item | Detail |
|---|---|
| Title | DataCo SMART SUPPLY CHAIN FOR BIG DATA ANALYSIS |
| Original source | Mendeley Data, Constante, Silva and Pereira, version 5, published 12 March 2019 |
| DOI | 10.17632/8gx2fvg2k6.5 |
| Licence | CC BY 4.0 (from the Mendeley API) |
| Kaggle copy | shashwatwork/dataco-smart-supply-chain-for-big-data-analysis, uploaded by Shashwat Tiwari, last updated 5 December 2019 |

The Kaggle copy is labelled CC0. The original authors released it under CC BY 4.0, and a re-upload cannot remove that. This project follows CC BY 4.0 and credits the authors in the README.

| File | Size | Needed? |
|---|---|---|
| DataCoSupplyChainDataset.csv | 95.9 MB | Yes |
| DescriptionDataCoSupplyChain.csv | 3.4 KB | Yes (variable descriptions) |
| tokenized_access_logs.csv | 95.4 MB | No (web clickstream, not used) |

Downloading the two files from Mendeley directly avoids a Kaggle login and the unused clickstream file. Total download is about 96 MB. SHA-256 hashes from Mendeley will be checked after download.

## Folder structure

```
01-supply-chain-dashboard/
├── README.md              written at the end
├── PLAN.md                this file
├── requirements.txt
├── data/
│   ├── raw/               downloaded CSVs (not in git)
│   └── processed/         star tables exported for Power BI, forecast output
├── sql/
│   ├── 01_staging.sql     raw table that mirrors the CSV
│   ├── 02_dimensions.sql
│   ├── 03_fact.sql
│   └── 04_kpi_views.sql
├── src/
│   ├── load_staging.py    CSV to PostgreSQL
│   ├── dq_checks.py       data-quality checks, writes the report
│   └── forecast.py
├── notebooks/
│   ├── 01_explore.ipynb
│   └── 02_forecast.ipynb
├── reports/
│   ├── data_quality_report.md
│   └── forecast_results.md
├── dashboard/
│   ├── supply_chain.pbix
│   └── screenshots/
└── docs/
    ├── star_schema.md
    └── star_schema.drawio (and .png)
```

## Weekly plan

The full step-by-step guide, with every command, query and script, is in docs/Project1_Step_by_Step_Guide.docx.

This assumes about 10 to 12 hours a week. "You" tasks are the ones worth doing yourself to learn the tool. "Claude" tasks are set-up or checking work. Every number that ends up in the README has to come from a script or query in this folder.

### Week 1: get the data in and build the model

| # | Task | Who | Output |
|---|---|---|---|
| 1 | Read DescriptionDataCoSupplyChain.csv and list any columns you do not understand | You | Notes in docs/ |
| 2 | Download both files, check hashes, count rows and columns | Claude, after your OK | data/raw/ |
| 3 | Draw the star schema in draw.io from docs/star_schema.md | You | docs/star_schema.drawio |
| 4 | Write the staging table and load script (COPY into PostgreSQL) | Claude writes, you run it | sql/01_staging.sql, src/load_staging.py |
| 5 | Write dim_date with generate_series, and dim_shipping_mode | You | sql/02_dimensions.sql |
| 6 | Write dim_product, dim_customer, dim_geography | Claude drafts one, you write the other two | sql/02_dimensions.sql |
| 7 | Write the fact table with key lookups | Claude, you review line by line | sql/03_fact.sql |
| 8 | Check staging row count equals fact row count, and no fact key is missing from its dimension | You | Query results pasted into notes |

### Week 2: data quality and KPIs

| # | Task | Who | Output |
|---|---|---|---|
| 1 | Set up dq_checks.py with the first checks: duplicates on order_item_id, nulls per column, file encoding | Claude | src/dq_checks.py |
| 2 | Add range checks (quantity > 0, discount rate 0 to 1, prices not negative) and date logic (ship date not before order date) | You | src/dq_checks.py |
| 3 | Add consistency checks: sales vs price x quantity, item total vs sales minus discount, is_late vs Late_delivery_risk vs Delivery Status | You and Claude | src/dq_checks.py |
| 4 | Count orders per month to find sparse or missing months | You | Chart in notebooks/01_explore.ipynb |
| 5 | Write the data-quality report from the script output | Claude drafts, you edit | reports/data_quality_report.md |
| 6 | Decide the on-time rule and write vw_on_time_monthly | You | sql/04_kpi_views.sql |
| 7 | Write the other three KPI views | Claude drafts, you test | sql/04_kpi_views.sql |
| 8 | Set up Power BI: load the star tables, set relationships, write DAX measures (On-time %, Late rate, Sales, Profit, Margin %) | You, Claude explains DAX | dashboard/supply_chain.pbix |

### Week 3: dashboard, forecast and write-up

| # | Task | Who | Output |
|---|---|---|---|
| 1 | Build the forecast: monthly quantity per category, hold out the last 6 months, compare naive and seasonal naive with one simple model (Holt-Winters in statsmodels) | Claude sets up, you run and read the results | notebooks/02_forecast.ipynb, src/forecast.py |
| 2 | Score with MAE and MAPE per category. Report it plainly if the model loses to the naive benchmark | You | reports/forecast_results.md |
| 3 | Finish the dashboard pages: Overview, Delivery performance, Sales and profit, Forecast | You | dashboard/ |
| 4 | Take screenshots, review the dashboard against the KPI views (numbers must match) | You and Claude | dashboard/screenshots/ |
| 5 | Write the README (problem, data, method, 3 findings, screenshot, limitations, how to run) and run the humanizer-plus audit | Claude drafts, you edit | README.md |
| 6 | Commit to the local git repo. Push to GitHub only after you say so | You | git history |
| 7 | Draft 2 to 3 CV bullet points from the final numbers | Claude | Passed to the job-application chat |

## Open decisions

1. Power BI Desktop only runs on Windows, and this Mac (Apple M1) has no Windows set-up yet. The star tables will be exported to CSV in data/processed/ so the dashboard can be built on any Windows machine.
2. Which months to keep for the forecast depends on what the monthly counts show in week 2.
3. The on-time rule is set after the consistency checks.
