# Decisions log

## 2026-12-20: Keep raw data out of Git
- **Decision:** `data/raw/` and `data/monthly/` are in `.gitignore`; only small samples go in `data/sample/`.
- **Why:** The full dataset is ~45 MB and GitHub limits files to 100 MB. The source is public, so the README links to it instead.


## 2026-12-21: Simulate monthly CSV exports
- **Decision:** Split the source into one UTF-8 CSV per month (`data/monthly/retail_YYYY-MM.csv`, 25 files), all values kept as text, duplicates kept.
- **Why:** Mimics how source systems deliver data in batches, and keeps all cleaning in the ingestion layer (Power Query), where it's visible and documented.
- **Finding:** 1,067,371 rows in total; 34,335 exact duplicate rows (~3%), likely partly from the overlap between the two source sheets in Dec 2010. To be handled in Power Query.


## 2026-12-21: Folder ingestion in Power Query
- **Decision:** Import `data/monthly` with *From Folder → Combine*, UTF-8 encoding, **no automatic type detection**.
- **Why:** Type guessing is based on the first rows only (e.g. `Invoice` looks numeric until cancellations like `C489449` appear). Types will be set explicitly later.

## 2026-12-21: Promote headers per file, not after combining
- **Decision:** "Use First Row as Headers" is applied in *Transform Sample File*, the per-file template.
- **Why:** Promoting after combining would leave 24 header rows mixed in with sales data.

## 2026-12-21: Staging query is connection-only, reconciled
- **Decision:** `stg_sales_raw` is loaded as *Only Create Connection*; `chk_row_count` verifies the total.
- **Why:** 1,067,371 rows exceed Excel's sheet limit (1,048,576). Reconciliation: 1,067,371 ingested = 1,067,371 in source.
- **Naming:** `stg_` = staging, `chk_` = data quality check.