// Sample File (helper)
// First CSV in pFolderPath, used as input for the per-file template.
let
    Source = Folder.Files(pFolderPath),
    #"Filtered CSV Files" = Table.SelectRows(Source, each Text.Lower([Extension]) = ".csv"),
    Navigation1 = #"Filtered CSV Files"{0}[Content]
in
    Navigation1