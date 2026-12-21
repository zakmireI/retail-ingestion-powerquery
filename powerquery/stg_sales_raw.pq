// stg_sales_raw
// Staging query: combines all monthly CSV exports from data/monthly into one table.
// - Headers are promoted per file in "Transform Sample File" (avoids repeated header rows).
// - All columns kept as text; types are set later, explicitly.
// - Source.Name kept for lineage (which file each row came from).
// Reconciled: 1,067,371 rows = row count from scripts/split_monthly.py
let
    Source = Folder.Files("D:\dev\retail-ingestion-powerquery\data\monthly"),
    #"Filtered Hidden Files1" = Table.SelectRows(Source, each [Attributes]?[Hidden]? <> true),
    #"Invoke Custom Function1" = Table.AddColumn(#"Filtered Hidden Files1", "Transform File", each #"Transform File"([Content])),
    #"Renamed Columns1" = Table.RenameColumns(#"Invoke Custom Function1", {"Name", "Source.Name"}),
    #"Removed Other Columns1" = Table.SelectColumns(#"Renamed Columns1", {"Source.Name", "Transform File"}),
    #"Expanded Transform File" = Table.ExpandTableColumn(#"Removed Other Columns1", "Transform File", {"Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"}, {"Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"})
in
    #"Expanded Transform File"