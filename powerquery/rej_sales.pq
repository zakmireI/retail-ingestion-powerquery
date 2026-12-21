// rej_sales
// Rejected rows with the reason they were excluded. Nothing is deleted silently:
// anyone can audit what was excluded and why. 10,718 rows.
let
    Source = int_sales_classified,
    #"Rejected Only" = Table.SelectRows(Source, each [Category] = "rejected"),
    #"Removed Category" = Table.RemoveColumns(#"Rejected Only", {"Category"}),
    // Put Reason first so it's the first thing a reviewer sees
    #"Reordered" = Table.ReorderColumns(#"Removed Category",
        {"Reason"} & List.RemoveItems(Table.ColumnNames(#"Removed Category"), {"Reason"}))
in
    #"Reordered"