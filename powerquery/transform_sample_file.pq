// transform_sample_file
// Template applied to EACH monthly CSV before they are combined in stg_sales_raw.
// - Reads the file as UTF-8 (Encoding=65001), comma-delimited.
// - Keeps all 8 columns as text: no automatic type guessing.
// - Promotes the first row to headers per file, so the 25 header rows
//   don't end up as data rows in the combined table.
// TODO (milestone 1.4): QuoteStyle.Csv + don't hardcode Columns=8.
let
    Source = Csv.Document(Parameter1,[Delimiter=",", Columns=8, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Change Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}, {"Column5", type text}, {"Column6", type text}, {"Column7", type text}, {"Column8", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Change Type", [PromoteAllScalars=true])
in
    #"Promoted Headers"