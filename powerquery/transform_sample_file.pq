// transform_sample_file
// Template applied to EACH monthly CSV before they are combined in stg_sales_raw.
// - UTF-8, comma-delimited, QuoteStyle.Csv (commas and line breaks inside quotes stay in the field).
// - Column count read from the file (no hardcoded Columns=8).
// - Headers promoted per file, so the 25 header rows don't end up as data rows.
let
    Source = Csv.Document(Parameter1, [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    #"Promoted Headers" = Table.PromoteHeaders(Source, [PromoteAllScalars=true])
in
    #"Promoted Headers"