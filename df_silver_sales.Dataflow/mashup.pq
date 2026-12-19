[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "orders_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared orders = let
  Source = Lakehouse.Contents(null),
  Navigation = Source{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  #"Navigation 1" = Navigation{[lakehouseId = "56b8448b-159a-4952-9c31-b8778d1e695c"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Id = "orders", ItemKind = "Table"]}[Data],
  #"Changed column type" = Table.TransformColumnTypes(#"Navigation 2", {{"OrderID", Int64.Type}, {"OrderDate", type date}, {"CustomerID", Int64.Type}, {"ProductID", Int64.Type}, {"Quantity", Int64.Type}, {"UnitPriceNZD", type number}, {"Channel", type text}}),
  #"Removed duplicates" = Table.Distinct(#"Changed column type", {"OrderID"})
in
  #"Removed duplicates";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "products_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared products = let
  Source = Lakehouse.Contents(null),
  Navigation = Source{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  #"Navigation 1" = Navigation{[lakehouseId = "56b8448b-159a-4952-9c31-b8778d1e695c"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Id = "products", ItemKind = "Table"]}[Data],
  #"Changed column type" = Table.TransformColumnTypes(#"Navigation 2", {{"ProductID", Int64.Type}, {"ListPriceNZD", type number}}),
  #"Removed duplicates" = Table.Distinct(#"Changed column type", {"ProductID"})
in
  #"Removed duplicates";
shared orders_DataDestination = let
  Pattern = Lakehouse.Contents([HierarchicalNavigation = true, EnableVorder = true, OutputMetadataRefresh = true, CreateNavigationProperties = false, EnableFolding = false]),
  Navigation_1 = Pattern{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "4a20bfb1-ae5e-4f1e-a1a9-98fc6feb2a70"]}[Data],
  Navigation_3 = Navigation_2{[Id = "dbo", ItemKind = "Schema"]}[Data],
  TableNavigation = Navigation_3{[Id = "orders", ItemKind = "Table"]}?[Data]?
in
  TableNavigation;
shared products_DataDestination = let
  Pattern = Lakehouse.Contents([HierarchicalNavigation = true, EnableVorder = true, OutputMetadataRefresh = true, CreateNavigationProperties = false, EnableFolding = false]),
  Navigation_1 = Pattern{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "4a20bfb1-ae5e-4f1e-a1a9-98fc6feb2a70"]}[Data],
  Navigation_3 = Navigation_2{[Id = "dbo", ItemKind = "Schema"]}[Data],
  TableNavigation = Navigation_3{[Id = "products", ItemKind = "Table"]}?[Data]?
in
  TableNavigation;
