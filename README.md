# 📊 Sales Performance Dashboard — Power BI

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-Time%20Intelligence-118DFF?style=flat)
![Power Query](https://img.shields.io/badge/Power%20Query-M-12239E?style=flat)
![Data Model](https://img.shields.io/badge/Model-Star%20Schema-E66C37?style=flat)

An end-to-end sales analytics solution covering **16,500+ order lines across 3 years**. It tracks revenue, profitability, target attainment, product mix and sales-rep performance for a B2B/B2C distributor operating in four Indian regions.

---

## 🧾 Project Summary

| | |
|---|---|
| **Project Name** | Sales Performance Dashboard |
| **Tools / Technologies** | Power BI Desktop, Power BI Service, DAX, Power Query (M), Star-Schema Data Modelling, CSV / Excel, Git |
| **Role** | BI Architect · Semantic Modelling & Power BI Development |
| **Domain** | Sales & Distribution |
| **Data** | 5 tables · 16,557 sales lines · 400 customers · 44 products · 12 sales reps · Jan 2024 – Nov 2026 |

### Description
Leadership needed a single, trusted view of sales performance in place of monthly Excel packs. This report gives an **executive overview** (revenue, gross margin, orders, AOV and target attainment, with year-over-year comparison) and a **drill-through detail page** (products, sales-rep leaderboard, regional seasonality and customer activity). All figures are **net of returns**, and monthly regional targets are compared with actuals at the right grain.

---

## 📸 Report Snapshots

### Page 1 — Executive Overview
![Executive Overview](images/1-overview.png)

### Page 2 — Products, Reps & Customers
![Products, Reps & Customers](images/2-products-customers.png)

---

## 🛠️ Responsibilities

- Gathered reporting requirements from sales leadership and turned them into a KPI catalogue: Revenue, Gross Profit, GM %, Orders, AOV, Target Attainment, Return Rate.
- Designed a **star schema**: `FactSales` and `FactSalesTarget` surrounded by conformed dimensions (`DimDate`, `DimProduct`, `DimCustomer`, `DimRegion`, `DimSalesRep`).
- Built **Power Query** transformations for typing, cleansing, derived columns (line gross profit, net flag) and a parameterised data-source folder.
- Wrote **30+ DAX measures**, including time intelligence (YTD, PY, YoY %, rolling 3-month), dynamic ranking, weighted discount and conditional-formatting colour measures.
- Handled **mixed-grain data**: daily transactions against monthly regional targets, through shared Date and Region dimensions (no many-to-many relationships).
- Designed the report UX: KPI cards with variance indicators, sync slicers (Year, Region, Channel, Category, Segment), a drill-through from category to product, and tooltips.
- Applied **row-level security (RLS)** by region so each regional manager sees only their own data.
- Validated every KPI against source totals and documented measure definitions for business users.

---

## 🗂️ Data Model

```mermaid
erDiagram
    DimDate ||--o{ FactSales : "OrderDate"
    DimDate ||--o{ FactSalesTarget : "MonthStart"
    DimProduct ||--o{ FactSales : "ProductKey"
    DimCustomer ||--o{ FactSales : "CustomerKey"
    DimSalesRep ||--o{ FactSales : "SalesRepKey"
    DimRegion ||--o{ DimCustomer : "Region"
    DimRegion ||--o{ FactSalesTarget : "Region"
```

- Single-direction, one-to-many relationships only.
- `DimDate` is marked as a date table, which enables time intelligence.
- Targets are stored at **Month × Region** grain and roll up correctly through `DimDate[Month Start]` and `DimRegion`.

---

## 🧮 Key DAX Measures

```DAX
Total Revenue = CALCULATE ( SUM ( FactSales[SalesAmount] ), FactSales[Returned] = "No" )

Gross Margin % = DIVIDE ( [Gross Profit], [Total Revenue] )

Revenue PY = CALCULATE ( [Total Revenue], SAMEPERIODLASTYEAR ( DimDate[Date] ) )

Revenue YoY % = DIVIDE ( [Total Revenue] - [Revenue PY], [Revenue PY] )

Target Attainment % = DIVIDE ( [Total Revenue], [Sales Target] )

Attainment Colour =
SWITCH ( TRUE (),
    [Target Attainment %] >= 1,   "#1AAB40",
    [Target Attainment %] >= 0.9, "#D9B300",
    "#D64550" )
```

The full measure library is in [`dax/measures.dax`](dax/measures.dax). The M queries are in [`power-query/queries.pq`](power-query/queries.pq).

---

## 💡 Key Insights

| # | Insight | Business Action |
|---|---|---|
| 1 | 2026 YTD revenue reached **$4.83M, up 15.2% YoY**, but finished at only **90.3% of target**. | Targets assumed ~15% growth from a higher base; re-phase H2 targets and focus on under-attaining reps. |
| 2 | **Electronics brings in 58% of revenue but has the lowest margin (21.5%)**. Office Supplies earns **51.4%**. | Cross-sell high-margin supplies with laptop and monitor orders to lift blended GM %. |
| 3 | **West is the largest region** and **East trails** at about 16% of revenue. | Review East channel coverage and distributor partnerships. |
| 4 | Revenue peaks in **Q4 (Nov–Dec)** every year. | Plan inventory and promotions ahead of Q4; spread targets by seasonality, not evenly. |
| 5 | Only **2 of 12 reps** beat their target share. Attainment ranges from **106% to 75%**, a gap of about 31 points. | Use the leaderboard in pipeline reviews and coaching. |

---

## 🧗 Challenges & How I Solved Them

| Challenge | Solution |
|---|---|
| **Mixed granularity:** targets are monthly by region; sales are daily by customer. | Related both facts to shared `DimDate` and `DimRegion` dimensions, avoiding a fragile many-to-many link between the facts. |
| **Returns inflated revenue** in the source extract. | Built a single base measure that excludes returned lines. Every other KPI builds on it, so the logic lives in one place. |
| **Unfair YoY in a partial year:** 11 months of 2026 against 12 months of 2025. | Used `SAMEPERIODLASTYEAR` on a marked date table, so the comparison is always like-for-like YTD. |
| **Too many visuals slowed the page.** | Reduced to 6 KPI cards plus 5 visuals per page, moved detail to drill-through, and avoided bidirectional filters. |
| **Region managers must not see other regions.** | Added RLS roles on `DimRegion` and tested with *View as role*. |

---

## 🎯 Key Takeaways

- **The model comes first:** a clean star schema made every DAX measure simpler and faster.
- **One base measure, many derived ones** keeps business logic consistent and auditable.
- **Compare like with like:** time intelligence on a proper date table avoids misleading growth numbers.
- **Design for decisions:** each visual answers a specific question from the stakeholders.
- **Validate everything:** reconciling KPIs to source totals builds trust in the report.

---

## 🧰 Tech Used

| Category | Tools |
|---|---|
| BI & Visualisation | Power BI Desktop, Power BI Service |
| Data Preparation | Power Query (M), CSV / Excel |
| Modelling & Calculation | Star schema, DAX (time intelligence, ranking, conditional formatting) |
| Security | Row-Level Security (RLS) |
| Version Control | Git & GitHub |

---

## 📁 Repository Structure

```
sales-performance-dashboard/
├── data/                  # Source CSVs (fact + dimension tables)
├── dax/measures.dax       # Full DAX measure library
├── power-query/queries.pq # Power Query (M) scripts
├── images/                # Report page snapshots
└── README.md
```

## ▶️ How to Use
1. Clone the repository.
2. In Power BI Desktop, set the `DataFolder` parameter to the local `data/` path. The queries are in `power-query/queries.pq`.
3. Create the measures from `dax/measures.dax` and refresh.

> **Note:** The dataset is synthetic and was generated for portfolio purposes. It contains no real company or customer data.

---
<sub>Part of the <a href="https://github.com/NeerajRawatDataAnalyst">Neeraj Rawat — Data & AI Architecture portfolio</a> (BI & Semantic Modelling track).</sub>
