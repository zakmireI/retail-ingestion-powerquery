// stg_sales_typed
// Typed layer on top of stg_sales_raw. Explicit types, culture "en-US"
// (source uses "." as decimal separator and ISO dates), independent of the PC's locale.
// Checked: 0 conversion errors (chk_type_errors).
let
    Source = stg_sales_raw,
    #"Typed Columns" = Table.TransformColumnTypes(
        Source,
        {
            {"Source.Name", type text},
            {"Invoice",     type text},      // text: cancellations start with "C"
            {"StockCode",   type text},      // text: codes like "85123A"
            {"Description", type text},
            {"Quantity",    Int64.Type},     // whole number, can be negative
            {"InvoiceDate", type datetime},
            {"Price",       type number},    // decimal
            {"Customer ID", type text},      // an ID is a label, not a number to sum
            {"Country",     type text}
        },
        "en-US"
    )
in
    #"Typed Columns"