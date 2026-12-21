// profile_data_quality
// Counts each type of data quality issue in stg_sales_typed.
// One row can have several issues, so the counts overlap (they don't add up to the total).
let
    // Load the data into memory once, so each count doesn't re-read the 25 CSV files
    Source = Table.Buffer(stg_sales_typed),
    Total  = Table.RowCount(Source),

    // Helper function: count rows matching a condition
    CountIf = (condition as function) as number =>
        Table.RowCount(Table.SelectRows(Source, condition)),

    Issues = {
        [Issue = "Cancelled invoice (Invoice starts with C)",
         Rows  = CountIf(each [Invoice] <> null and Text.StartsWith([Invoice], "C"))],
        [Issue = "Negative quantity",
         Rows  = CountIf(each [Quantity] < 0)],
        [Issue = "Price = 0",
         Rows  = CountIf(each [Price] = 0)],
        [Issue = "Negative price",
         Rows  = CountIf(each [Price] < 0)],
        [Issue = "Missing Customer ID",
         Rows  = CountIf(each [Customer ID] = null or Text.Trim([Customer ID]) = "")],
        [Issue = "Missing Description",
         Rows  = CountIf(each [Description] = null or Text.Trim([Description]) = "")],
        [Issue = "Description with leading/trailing spaces",
         Rows  = CountIf(each [Description] <> null and Text.Trim([Description]) <> [Description])],
        [Issue = "Non-product StockCode (doesn't start with a digit)",
         Rows  = CountIf(each [StockCode] <> null and not Text.Contains("0123456789", Text.Start([StockCode], 1)))],
        [Issue = "Exact duplicate rows (ignoring Source.Name)",
         Rows  = Total - Table.RowCount(Table.Distinct(Table.RemoveColumns(Source, {"Source.Name"})))]
    },

    Result = Table.FromRecords(Issues),
    #"Added Pct" = Table.AddColumn(Result, "Pct of total", each Number.Round([Rows] / Total * 100, 2), type number),
    #"Typed" = Table.TransformColumnTypes(#"Added Pct", {{"Issue", type text}, {"Rows", Int64.Type}})
in
    #"Typed"