[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
shared Query1 = let
    Source = #table(
        type table [RawCountry = text, CleanCountry = text],
        {
            {"NZ","NZ"}, {"N.Z.","NZ"}, {"NEW ZEALAND","NZ"},
            {"AU","AU"}, {"AUS","AU"}, {"AUSTRALIA","AU"},
            {"US","US"}, {"USA","US"}, {"UNITED STATES","US"},
            {"GB","GB"}, {"UK","GB"}, {"UNITED KINGDOM","GB"}
        }
    )
in
    Source;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "customers_messy_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared customers_messy = let
  Source = Lakehouse.Contents(null),
  Navigation = Source{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  #"Navigation 1" = Navigation{[lakehouseId = "56b8448b-159a-4952-9c31-b8778d1e695c"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Id = "customers_messy", ItemKind = "Table"]}[Data],
  #"Trimmed text" = Table.TransformColumns(#"Navigation 2", {{"FirstName", Text.Trim, type nullable text}, {"LastName", Text.Trim, type nullable text}, {"Email", Text.Trim, type nullable text}, {"Phone", Text.Trim, type nullable text}, {"City", Text.Trim, type nullable text}, {"Country", Text.Trim, type nullable text}, {"Segment", Text.Trim, type nullable text}}),
  #"Lowercased email" = Table.TransformColumns(#"Trimmed text", {{"Email", Text.Lower, type nullable text}}),
  #"Capitalized each word" = Table.TransformColumns(#"Lowercased email", {{"FirstName", Text.Proper, type nullable text}, {"LastName", Text.Proper, type nullable text}, {"Segment", Text.Proper, type nullable text}}),
  #"Uppercased country" = Table.TransformColumns(#"Capitalized each word", {{"Country", Text.Upper, type nullable text}}),
  #"Merged queries" = Table.NestedJoin(#"Uppercased country", {"Country"}, Query1, {"RawCountry"}, "Query1", JoinKind.LeftOuter),
  #"Expanded Query1" = Table.ExpandTableColumn(#"Merged queries", "Query1", {"CleanCountry"}, {"CleanCountry"}),
  #"Replaced null country" = Table.ReplaceValue(#"Expanded Query1", null, "Unknown", Replacer.ReplaceValue, {"CleanCountry"}),
  #"Removed old country" = Table.RemoveColumns(#"Replaced null country", {"Country"}),
  #"Renamed country" = Table.RenameColumns(#"Removed old country", {{"CleanCountry", "Country"}}),
  #"Removed duplicates" = Table.Distinct(#"Renamed country", {"CustomerID"}),
  #"Replaced value" = Table.ReplaceValue(#"Removed duplicates", "$", "", Replacer.ReplaceText, {"LifetimeValueNZD"}),
  #"Added custom" = Table.AddColumn(#"Replaced value", "SignupDate2", each try Date.FromText([SignupDate], [Culture="en-NZ"]) otherwise try Date.FromText([SignupDate], [Culture="en-US"]) otherwise null),
  #"Removed columns" = Table.RemoveColumns(#"Added custom", {"SignupDate"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"SignupDate2", "SignupDate"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"SignupDate", type date}, {"LifetimeValueNZD", type number}}),
  #"Replaced errors" = Table.ReplaceErrorValues(#"Changed column type", {{"LifetimeValueNZD", null}}),
  #"Added custom 1" = Table.AddColumn(#"Replaced errors", "LTV_Invalid", each if [LifetimeValueNZD] <> null and [LifetimeValueNZD] < 0 then true else false),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Added custom 1", {{"LTV_Invalid", type logical}})
in
  #"Changed column type 1";
shared customers_messy_DataDestination = let
  Pattern = Lakehouse.Contents([CreateNavigationProperties = false, EnableFolding = false, HierarchicalNavigation = true]),
  Navigation_1 = Pattern{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "4a20bfb1-ae5e-4f1e-a1a9-98fc6feb2a70"]}[Data],
  Navigation_3 = Navigation_2{[Id = "dbo", ItemKind = "Schema"]}[Data],
  TableNavigation = Navigation_3{[Id = "customers", ItemKind = "Table"]}?[Data]?
in
  TableNavigation;
