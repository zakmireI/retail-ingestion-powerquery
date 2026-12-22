# Retail Ingestion with Power Query

Ingesting 25 messy monthly CSV exports (1M+ rows) into a clean, audited sales table with Excel Power Query. Every row is accounted for: valid sales, returns and rejected rows, each with a documented reason.

> Project 1 of 3 in my data engineering portfolio: **raw messy data → modelled data → automated pipeline**.

## Problem
A UK online retailer exports its transactions as one file per month. The exports contain cancellations, stock adjustments, zero-price rows, non-product codes (postage, fees), duplicates and missing customer IDs. Analysts need one clean sales table they can trust, and an audit trail of everything that was excluded.

## Architecture

```mermaid
flowchart LR
    A["online_retail_II.xlsx<br/>UCI · 1,067,371 rows"] -->|split_monthly.py| B["25 monthly CSVs<br/>data/monthly"]
    B -->|Folder import| C["stg_sales_raw<br/>all text + Source.Name"]
    C --> D["stg_sales_typed<br/>explicit types, en-US"]
    D --> E["int_sales_classified<br/>dedupe · trim · Category + Reason"]
    E --> F["fct_sales_clean<br/>1,003,214 rows · Data Model"]
    E --> G["fct_returns<br/>17,914 rows"]
    E --> H["rej_sales<br/>11,908 rows + reason"]
    C -.-> K1["chk_row_count"]
    D -.-> K2["chk_type_errors"]
    E -.-> K3["chk_classification"]
```

Layers follow a common naming convention: `stg_` staging, `int_` intermediate, `fct_` fact, `rej_` rejected, `chk_` data quality check.

## Data
- **Source:** [Online Retail II, UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii): transactions of a UK online retailer, Dec 2009 – Dec 2011.
- The full dataset is **not** committed (size). `scripts/split_monthly.py` splits it into monthly CSVs to simulate real system exports. A 200-row sample is in `data/sample/`.

## Data quality profile (before cleaning)
![Data quality profile](images/data_quality_profile.png)

The biggest issues: 23% of rows have no Customer ID, 20% have untrimmed descriptions, and 34,335 rows are exact duplicates.

## Results: every row accounted for
![Reconciliation](images/reconciliation.png)

| Bucket | Rows |
|---|---:|
| Valid sales (`fct_sales_clean`) | 1,003,214 |
| Returns (`fct_returns`) | 17,914 |
| Rejected with reason (`rej_sales`) | 11,908 |
| Duplicates removed | 34,335 |
| **Total** | **1,067,371** |

The duplicate count matches across three independent methods (Python, profiling query, classification).

## Key decisions
Full log with reasoning: [`docs/decisions.md`](docs/decisions.md).
- **Classify, don't delete:** each row gets a category and a reason, so exclusions can be audited.
- **No automatic type detection:** types are set explicitly with the `en-US` culture, so a French Windows locale can't misread `6.95` or ISO dates. Codes and IDs stay text.
- **Headers promoted per file**, so 24 repeated header rows don't leak into the data.
- **Parameterised folder path** and **`.csv`-only filter**: the query runs on any machine and ignores stray files.
- **Missing Customer ID kept** in sales (real revenue), to be excluded only from customer-level metrics.
- **Finding:** negative quantities that aren't cancellations are stock adjustments (`lost`, `damages`, `short`), not customer returns.
- **Finding:** 1,190 cancelled rows were fees, postage or manual adjustments, not products. They are rejected with their own reason, so the return rate isn't inflated.

## Repository structure
```
├── data/sample/          200-row sample (full data not committed)
├── docs/decisions.md     decisions log
├── images/               screenshots
├── powerquery/           all Power Query M code as text (.pq)
├── scripts/              split_monthly.py
├── retail_ingestion.xlsx Excel workbook with the queries
└── requirements.txt
```

## How to run
1. Clone the repo and download `online_retail_II.xlsx` from the UCI link above into `data/raw/`.
2. Create the monthly files:
   ```bash
   python -m venv .venv
   .venv\Scripts\activate        # Windows
   pip install -r requirements.txt
   python scripts/split_monthly.py
   ```
3. Open `retail_ingestion.xlsx` → **Data → Get Data → Launch Power Query Editor** → set the `pFolderPath` parameter to your `data/monthly` folder.
4. **Data → Refresh All.** `chk_classification` should show a total of 1,067,371.

## Tech
Excel Power Query (M) · Power Pivot Data Model · Python (pandas) · Git & GitHub

## Next steps
- **Automated alerts:** fail visibly when a check breaks (row count mismatch, type errors > 0) instead of relying on a manual look.
- **Schema validation:** detect new, missing or renamed columns in incoming files before they reach staging.
- **Incremental loads:** process only new monthly files instead of re-reading all 25 on every refresh.
- **Move to a database:** at this volume Power Query refreshes take minutes; SQL (e.g. DuckDB) would handle it faster and more transparently.
