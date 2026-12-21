// fct_returns
// Final output: cancellations (Invoice starting with "C"), kept separately from sales.
// Needed for the return-rate measure in Project 2. 19,104 rows.
let
    Source = int_sales_classified,
    #"Returns Only" = Table.SelectRows(Source, each [Category] = "return"),
    #"Removed Helper Columns" = Table.RemoveColumns(#"Returns Only", {"Reason", "Category"})
in
    #"Removed Helper Columns"
    