// int_sales_classified
// Intermediate layer: every row gets a Category (sale / return / rejected) and a Reason.
// Rules are applied in order; the first match wins.
let
    Source = stg_sales_typed,

    // 0. Remove exact duplicates FIRST, on the untouched values (34,335 expected)
    #"Removed Duplicates" = Table.Distinct(Source),

    // Clean text AFTER deduplication: trim spaces, empty Customer ID -> null
    #"Cleaned Text" = Table.TransformColumns(#"Removed Duplicates", {
        {"Description", each if _ = null then null else Text.Trim(_), type text},
        {"StockCode",   each if _ = null then null else Text.Trim(_), type text},
        {"Country",     each if _ = null then null else Text.Trim(_), type text},
        {"Customer ID", each if _ = null or Text.Trim(_) = "" then null else Text.Trim(_), type text}
    }),

    // Rules 1-8: first matching rule wins
    #"Added Reason" = Table.AddColumn(#"Cleaned Text", "Reason", each
        if [Quantity] = null or [Price] = null then "missing quantity or price"
        // Cancelled fees, postage and adjustments are not product returns
        else if [Invoice] <> null and Text.StartsWith([Invoice], "C")
             and ([StockCode] = null or [StockCode] = ""
                  or not Text.Contains("0123456789", Text.Start([StockCode], 1)))
             then "non-product cancellation"
        else if [Invoice] <> null and Text.StartsWith([Invoice], "C") then "cancellation"
        else if [Quantity] < 0 then "negative quantity (not a cancellation)"
        else if [Price] < 0 then "negative price"
        else if [Price] = 0 then "zero price"
        else if [StockCode] = null or [StockCode] = ""
             or not Text.Contains("0123456789", Text.Start([StockCode], 1))
             then "non-product stock code"
        else if [Description] = null or [Description] = "" then "missing description"
        else null,
        type text),

    // Category derived from Reason
    #"Added Category" = Table.AddColumn(#"Added Reason", "Category", each
        if [Reason] = null then "sale"
        else if [Reason] = "cancellation" then "return"
        else "rejected",
        type text)
in
    #"Added Category"
