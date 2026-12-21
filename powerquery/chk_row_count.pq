// chk_row_count
// Data quality check: total rows ingested by stg_sales_raw.
// Expected: 1,067,371 (same as scripts/split_monthly.py output).
// If this number differs, rows were lost or added during ingestion.
let
    Source = stg_sales_raw,
    #"Counted Rows" = Table.RowCount(Source)
in
    #"Counted Rows"