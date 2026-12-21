// fct_sales_clean
// Final output: valid sales only (Category = "sale"), ready for modelling (Project 2).
// Loaded to the Data Model: 1,003,214 rows.
let
    Source = int_sales_classified,
    #"Sales Only" = Table.SelectRows(Source, each [Category] = "sale"),
    #"Removed Helper Columns" = Table.RemoveColumns(#"Sales Only", {"Reason", "Category"})
in
    #"Removed Helper Columns"