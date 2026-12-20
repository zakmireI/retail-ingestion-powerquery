# Decisions log

## 2026-12-20: Keep raw data out of Git
- **Decision:** `data/raw/` and `data/monthly/` are in `.gitignore`; only small samples go in `data/sample/`.
- **Why:** The full dataset is ~45 MB and GitHub limits files to 100 MB. The source is public, so the README links to it instead.


## 2026-12-21: Simulate monthly CSV exports
- **Decision:** Split the source into one UTF-8 CSV per month (`data/monthly/retail_YYYY-MM.csv`, 25 files), all values kept as text, duplicates kept.
- **Why:** Mimics how source systems deliver data in batches, and keeps all cleaning in the ingestion layer (Power Query), where it's visible and documented.
- **Finding:** 1,067,371 rows in total; 34,335 exact duplicate rows (~3%), likely partly from the overlap between the two source sheets in Dec 2010. To be handled in Power Query.