[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "dim_customer_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared dim_customer = let
  Source = Lakehouse.Contents([HierarchicalNavigation = null, EnableVorder = true, OutputMetadataRefresh = true]),
  #"Navigation 1" = Source{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[lakehouseId = "4a20bfb1-ae5e-4f1e-a1a9-98fc6feb2a70"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Id = "customers", ItemKind = "Table"]}[Data],
  #"Choose columns" = Table.SelectColumns(#"Navigation 3", {"CustomerID", "FirstName", "LastName", "Email", "Phone", "City", "Segment", "Country", "SignupDate"}),
  #"Added index" = Table.AddIndexColumn(#"Choose columns", "Index", 1, 1, Int64.Type),
  #"Renamed columns" = Table.RenameColumns(#"Added index", {{"Index", "CustomerKey"}}),
  #"Reordered columns" = Table.ReorderColumns(#"Renamed columns", {"CustomerKey", "CustomerID", "FirstName", "LastName", "Email", "Phone", "City", "Segment", "Country", "SignupDate"})
in
  #"Reordered columns";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "fact_sales_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared fact_sales = let
  Source = Lakehouse.Contents([HierarchicalNavigation = null, EnableVorder = true, OutputMetadataRefresh = true]),
  #"Navigation 1" = Source{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[lakehouseId = "4a20bfb1-ae5e-4f1e-a1a9-98fc6feb2a70"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Id = "orders", ItemKind = "Table"]}[Data],
  #"Merged queries" = Table.NestedJoin(#"Navigation 3", {"CustomerID"}, dim_customer, {"CustomerID"}, "dim_customer", JoinKind.LeftOuter),
  #"Expanded dim_customer" = Table.ExpandTableColumn(#"Merged queries", "dim_customer", {"CustomerKey"}, {"CustomerKey"}),
  #"Merged queries 1" = Table.NestedJoin(#"Expanded dim_customer", {"ProductID"}, dim_product, {"ProductID"}, "dim_product", JoinKind.LeftOuter),
  #"Expanded dim_product" = Table.ExpandTableColumn(#"Merged queries 1", "dim_product", {"ProductKey"}, {"ProductKey"}),
  #"Added custom" = Table.TransformColumnTypes(Table.AddColumn(#"Expanded dim_product", "SalesAmountNZD", each [Quantity] * [UnitPriceNZD]), {{"SalesAmountNZD", type number}}),
  #"Choose columns" = Table.SelectColumns(#"Added custom", {"OrderID", "OrderDate", "Quantity", "UnitPriceNZD", "Channel", "CustomerKey", "ProductKey", "SalesAmountNZD"}),
  #"Added custom 1" = Table.TransformColumnTypes(Table.AddColumn(#"Choose columns", "DateKey", each Date.Year([OrderDate])*10000 + Date.Month([OrderDate])*100 + Date.Day([OrderDate])), {{"DateKey", Int64.Type}})
in
  #"Added custom 1";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "dim_product_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared dim_product = let
  Source = Lakehouse.Contents([HierarchicalNavigation = null, EnableVorder = true, OutputMetadataRefresh = true]),
  #"Navigation 1" = Source{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[lakehouseId = "4a20bfb1-ae5e-4f1e-a1a9-98fc6feb2a70"]}[Data],
  #"Navigation 3" = #"Navigation 2"{[Id = "products", ItemKind = "Table"]}[Data],
  #"Added index" = Table.AddIndexColumn(#"Navigation 3", "Index", 1, 1, Int64.Type),
  #"Reordered columns" = Table.ReorderColumns(#"Added index", {"Index", "ProductID", "ProductName", "Category", "ListPriceNZD"}),
  #"Renamed columns" = Table.RenameColumns(#"Reordered columns", {{"Index", "ProductKey"}})
in
  #"Renamed columns";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "dim_date_DataDestination", IsNewTarget = true], Settings = [Kind = "Automatic", TypeSettings = [Kind = "Table"]]]}]
shared dim_date = let
  Start = #date(2023,1,1),
  End = #date(2026,12,31),
  Days = List.Dates(Start, Duration.Days(End - Start) + 1, #duration(1,0,0,0)),
  T = Table.FromList(Days, Splitter.SplitByNothing(), {"Date"}, null, ExtraValues.Error),
  Typed = Table.TransformColumnTypes(T, {{"Date", type date}}),
  Key = Table.AddColumn(Typed, "DateKey", each Date.Year([Date])*10000 + Date.Month([Date])*100 + Date.Day([Date]), Int64.Type),
  Year = Table.AddColumn(Key, "Year", each Date.Year([Date]), Int64.Type),
  Month = Table.AddColumn(Year, "MonthNumber", each Date.Month([Date]), Int64.Type),
  MonthName = Table.AddColumn(Month, "MonthName", each Date.MonthName([Date]), type text),
  Quarter = Table.AddColumn(MonthName, "Quarter", each "Q" & Text.From(Date.QuarterOfYear([Date])), type text)
in
  Quarter;
shared dim_customer_DataDestination = let
  Pattern = Fabric.Warehouse([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  Navigation_2 = Navigation_1{[warehouseId = "da1dd8b5-e44f-4ea0-9e7f-28403c23e6db"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "dbo"]}[Data],
  TableNavigation = Navigation_3{[Name = "dim_customer"]}?[Data]?
in
  TableNavigation;
shared dim_product_DataDestination = let
  Pattern = Fabric.Warehouse([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  Navigation_2 = Navigation_1{[warehouseId = "da1dd8b5-e44f-4ea0-9e7f-28403c23e6db"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "dbo"]}[Data],
  TableNavigation = Navigation_3{[Name = "dim_product"]}?[Data]?
in
  TableNavigation;
shared dim_date_DataDestination = let
  Pattern = Fabric.Warehouse([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "."]}[Data],
  Navigation_2 = Navigation_1{[displayName = "Gold"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "dbo"]}[Data],
  TableNavigation = Navigation_3{[Name = "dim_date"]}?[Data]?
in
  TableNavigation;
shared fact_sales_DataDestination = let
  Pattern = Fabric.Warehouse([HierarchicalNavigation = true, CreateNavigationProperties = false]),
  Navigation_1 = Pattern{[workspaceId = "8636cea8-a44f-41f3-8bd4-ea75975a4417"]}[Data],
  Navigation_2 = Navigation_1{[warehouseId = "da1dd8b5-e44f-4ea0-9e7f-28403c23e6db"]}[Data],
  Navigation_3 = Navigation_2{[Schema = "dbo"]}[Data],
  TableNavigation = Navigation_3{[Name = "fact_sales"]}?[Data]?
in
  TableNavigation;
