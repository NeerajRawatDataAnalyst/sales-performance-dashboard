// =====================================================================
// Sales Performance Dashboard — Power Query (M)
// Create a text parameter  DataFolder  = "C:\...\sales-performance-dashboard\data\"
// =====================================================================

// ---------- fnLoadCsv (helper function) ----------
(fileName as text) as table =>
let
    Source   = Csv.Document ( File.Contents ( DataFolder & fileName ),
                 [Delimiter = ",", Encoding = 65001, QuoteStyle = QuoteStyle.Csv] ),
    Promoted = Table.PromoteHeaders ( Source, [PromoteAllScalars = true] )
in
    Promoted

// ---------- FactSales ----------
let
    Source  = fnLoadCsv ( "FactSales.csv" ),
    Typed   = Table.TransformColumnTypes ( Source, {
                {"OrderID", type text}, {"OrderLine", Int64.Type},
                {"OrderDate", type date}, {"ShipDate", type date},
                {"CustomerKey", Int64.Type}, {"ProductKey", Int64.Type}, {"SalesRepKey", Int64.Type},
                {"Channel", type text}, {"Quantity", Int64.Type},
                {"UnitPrice", Currency.Type}, {"DiscountPct", Percentage.Type},
                {"SalesAmount", Currency.Type}, {"TotalCost", Currency.Type}, {"Returned", type text} }, "en-US" ),
    Cleaned = Table.TransformColumns ( Typed, {{"Channel", Text.Trim, type text}, {"Returned", Text.Proper, type text}} ),
    AddGP   = Table.AddColumn ( Cleaned, "LineGrossProfit", each [SalesAmount] - [TotalCost], Currency.Type ),
    AddShip = Table.AddColumn ( AddGP, "DaysToShip", each Duration.Days ( [ShipDate] - [OrderDate] ), Int64.Type ),
    NoNulls = Table.SelectRows ( AddShip, each [OrderDate] <> null and [SalesAmount] <> null )
in
    NoNulls

// ---------- DimProduct ----------
let
    Source = fnLoadCsv ( "DimProduct.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"ProductKey", Int64.Type}, {"ProductSKU", type text}, {"ProductName", type text},
               {"Category", type text}, {"Subcategory", type text},
               {"UnitPrice", Currency.Type}, {"UnitCost", Currency.Type}, {"LaunchDate", type date} }, "en-US" ),
    AddMargin = Table.AddColumn ( Typed, "ListMarginPct", each ( [UnitPrice] - [UnitCost] ) / [UnitPrice], Percentage.Type ),
    PriceBand = Table.AddColumn ( AddMargin, "PriceBand", each
                  if [UnitPrice] < 50 then "Under $50"
                  else if [UnitPrice] < 250 then "$50–249"
                  else if [UnitPrice] < 750 then "$250–749" else "$750+", type text )
in
    PriceBand

// ---------- DimCustomer ----------
let
    Source = fnLoadCsv ( "DimCustomer.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"CustomerKey", Int64.Type}, {"CustomerID", type text}, {"CustomerName", type text},
               {"Segment", type text}, {"City", type text}, {"Region", type text},
               {"Country", type text}, {"FirstPurchaseDate", type date} }, "en-US" )
in
    Typed

// ---------- DimRegion (derived, conformed dimension for RLS + targets) ----------
let
    Source   = Table.Distinct ( Table.SelectColumns ( DimCustomer, {"Region"} ) ),
    Sorted   = Table.Sort ( Source, {{"Region", Order.Ascending}} ),
    AddIndex = Table.AddIndexColumn ( Sorted, "RegionKey", 1, 1, Int64.Type )
in
    AddIndex

// ---------- DimSalesRep ----------
let
    Source = fnLoadCsv ( "DimSalesRep.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"SalesRepKey", Int64.Type}, {"SalesRepName", type text},
               {"Region", type text}, {"HireDate", type date} }, "en-US" )
in
    Typed

// ---------- FactSalesTarget ----------
let
    Source = fnLoadCsv ( "FactSalesTarget.csv" ),
    Typed  = Table.TransformColumnTypes ( Source, {
               {"MonthStart", type date}, {"Region", type text}, {"SalesTarget", Currency.Type} }, "en-US" )
in
    Typed
