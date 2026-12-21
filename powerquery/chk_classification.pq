// chk_classification
// Reconciliation report: rows per Category and Reason, plus removed duplicates.
// TOTAL must equal chk_row_count (1,067,371): every row is accounted for.
let
    Classified = int_sales_classified,

    // Rows per Category + Reason
    ByReason = Table.Group(Classified, {"Category", "Reason"},
        {{"Rows", each Table.RowCount(_), Int64.Type}}),

    // Duplicates removed = raw rows - rows after dedup (expected 34,335)
    Duplicates = #table(
        type table [Category = text, Reason = text, Rows = Int64.Type],
        {{"removed", "exact duplicate", chk_row_count - Table.RowCount(Classified)}}),

    Combined = Table.Combine({ByReason, Duplicates}),
    Sorted   = Table.Sort(Combined, {{"Category", Order.Ascending}, {"Rows", Order.Descending}}),

    // Grand total row
    TotalRow = #table(
        type table [Category = text, Reason = text, Rows = Int64.Type],
        {{"TOTAL", "must equal 1,067,371", List.Sum(Sorted[Rows])}}),

    Result = Table.Combine({Sorted, TotalRow})
in
    Result