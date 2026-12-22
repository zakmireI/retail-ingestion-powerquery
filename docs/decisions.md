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


## 2026-12-21: Folder path as a parameter
- **Decision:** The source folder is stored in the `pFolderPath` parameter, used by `stg_sales_raw` and `Sample File`.
- **Why:** No hardcoded machine-specific path; anyone can run the project by changing one value.

## 2026-12-21: Defensive file reading
- **Decision:** Read only `.csv` files; `QuoteStyle.Csv`; no hardcoded column count.
- **Why:** Stray files in the folder, line breaks inside quoted text, or a schema change must not silently break or truncate the load.


## 2026-12-21: Separate raw and typed layers, explicit locale
- **Decision:** `stg_sales_raw` stays all-text; `stg_sales_typed` sets explicit types with culture `en-US`. IDs and codes (`Invoice`, `StockCode`, `Customer ID`) stay text.
- **Why:** The source uses `.` decimals and ISO dates; a French Windows locale could misread them. Keeping raw text lets us trace any failed value back to the original.
- **Checks:** `chk_row_count` = 1,067,371; `chk_type_errors` = 0. Both re-run after every change (regression check).


## 2026-12-21: Data quality profile (before cleaning)
Measured on `stg_sales_typed` (1,067,371 rows) with `profile_data_quality`. Issues overlap.

| Issue | Rows | % |
|---|---:|---:|
| Missing Customer ID | 243,007 | 22.77 |
| Description with leading/trailing spaces | 213,035 | 19.96 |
| Exact duplicate rows | 34,335 | 3.22 |
| Negative quantity | 22,950 | 2.15 |
| Cancelled invoice (starts with C) | 19,494 | 1.83 |
| Price = 0 | 6,202 | 0.58 |
| Non-product StockCode | 6,093 | 0.57 |
| Missing Description | 4,382 | 0.41 |
| Negative price | 5 | 0.00 |

**Key observations**
- Duplicates (34,335) match the Python count exactly: two independent tools agree.
- Negative quantities exceed cancellations by 3,456: some negative rows are not cancellations (likely stock adjustments). To investigate in 1.6.
- Missing Customer ID is common (~23%): these are still real sales, so they are kept for revenue but must be excluded from customer-level metrics.


## 2026-12-21: Classify every row instead of deleting bad data
- **Decision:** `int_sales_classified` gives each row a `Category` (sale / return / rejected) and a `Reason`. Rules are applied in order; the first match wins:
  1. missing quantity or price → rejected
  2. Invoice starts with `C` → **return** (cancellation)
  3. negative quantity (not a cancellation) → rejected
  4. negative price → rejected
  5. zero price → rejected
  6. StockCode doesn't start with a digit → rejected (non-product code)
  7. missing description → rejected
  8. everything else → **sale**
- **Why:** Nothing is deleted silently. Every excluded row keeps its reason, so the result can be audited.

## 2026-12-21: Deduplicate before cleaning text
- **Decision:** Exact duplicates are removed first, then text is trimmed and empty Customer IDs become `null`.
- **Why:** Trimming first could create new duplicates (rows that differed only by spaces) and make the count incomparable with the profile and the Python script (34,335).

## 2026-12-21: Missing Customer ID is not a rejection reason
- **Decision:** Rows without a Customer ID stay in `fct_sales_clean` (ID set to `null`).
- **Why:** They are real sales (~23% of rows); dropping them would understate revenue. Customer-level metrics in Project 2 must filter them out.

## 2026-12-21: Non-product codes excluded from product sales
- **Decision:** Codes like `POST`, `DOT` (postage) and `M` (manual) are rejected as non-product.
- **Trade-off:** Postage is real income, but it's shipping, not product sales. Excluding it keeps product metrics accurate.

## 2026-12-21: Findings from the rejected rows
- Negative quantities that are not cancellations have descriptions like `lost`, `damages`, `short`, with price 0: these are **stock adjustments**, not customer returns. This confirms the hypothesis from the profile.

## 2026-12-21: Reconciliation
| Bucket | Rows |
|---|---:|
| sale (`fct_sales_clean`, Data Model) | 1,003,214 |
| return (`fct_returns`) | 17,914 |
| rejected (`rej_sales`) | 11,908 |
| removed duplicates | 34,335 |
| **Total** | **1,067,371** |

The duplicate count matches the profile and the Python script independently.

## Update (22 Dec 2026): cancelled fees are not returns
Problem: building the return rate in Project 2 showed that the largest
"returns" were Amazon fees, bank charges and manual adjustments.
Cause: the cancellation rule ran before the product code check.
Fix: a new rule rejects cancelled non-product rows (1,190) with the
reason "non-product cancellation".
Result: returns went from 19,104 to 17,914, rejected from 10,718 to
11,908. Sales and the total (1,067,371) are unchanged.