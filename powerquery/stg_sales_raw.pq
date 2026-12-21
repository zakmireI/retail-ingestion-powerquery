// stg_sales_raw
// Staging query: combines all monthly CSV exports from pFolderPath into one table.
// - Only .csv files are read (stray files ignored).
// - All columns kept as text; types are set in stg_sales_typed.
// - Source.Name kept for lineage (which file each row came from).
// Reconciled: 1,067,371 rows = row count from scripts/split_monthly.py
let
    Source = Folder.Files(pFolderPath),
    #"Filtered Hidden Files1" = Table.SelectRows(Source, each [Attributes]?[Hidden]? <> true),
    #"Filtered CSV Files" = Table.SelectRows(#"Filtered Hidden Files1", each Text.Lower([Extension]) = ".csv"),
    #"Invoke Custom Function1" = Table.AddColumn(#"Filtered CSV Files", "Transform File", each #"Transform File"([Content])),
    #"Renamed Columns1" = Table.RenameColumns(#"Invoke Custom Function1", {"Name", "Source.Name"}),
    #"Removed Other Columns1" = Table.SelectColumns(#"Renamed Columns1", {"Source.Name", "Transform File"}),
    #"Expanded Transform File" = Table.ExpandTableColumn(#"Removed Other Columns1", "Transform File", {"Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"}, {"Invoice", "StockCode", "Description", "Quantity", "InvoiceDate", "Price", "Customer ID", "Country"})
in
    #"Expanded Transform File"