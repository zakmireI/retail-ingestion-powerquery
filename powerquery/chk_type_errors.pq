// chk_type_errors
// Data quality check: number of rows where at least one value failed type conversion.
// Expected: 0. If > 0, inspect them with Table.SelectRowsWithErrors(stg_sales_typed).
let
    Source = stg_sales_typed,
    #"Rows With Errors" = Table.SelectRowsWithErrors(Source),
    #"Error Count" = Table.RowCount(#"Rows With Errors")
in
    #"Error Count"