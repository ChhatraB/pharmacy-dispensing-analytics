# Community Pharmacy Operations Dashboard (Power BI)

An interactive Power BI dashboard analyzing community pharmacy dispensing operations, branch performance, monthly trends, and estimated dispensing costs.

## Dashboard Preview
![Community Pharmacy Operations Dashboard](powerbi/dashboard_preview.png)

### Page 1 — Dispensing Overview
![Dispensing Overview](powerbi/Dispensing%20Overview.png)

### Page 2 — Cost & Medicines Insight
![Cost & Medicines Insight](powerbi/Cost%20%26%20Medicines%20Insight.png)

## v2 Highlights
- **Time-Intelligence DAX:** Added `Prev Month Items` and `MoM % Change` measures to track month-over-month dispensing volume trends.
- **Multi-Page Executive Layout:**
  - **Page 1 — Dispensing Overview:** High-level KPIs, branch workload distribution, and monthly volume trends.
  - **Page 2 — Cost & Medicines Insights:** Root-cause analysis featuring the `Avg Cost per Item` KPI card, a **Top 5 Medicines by Cost** bar chart (Top N filter), and an interactive **Region** slicer with full cross-filtering.
- **PL-300 Alignment:** Built on a star schema (`branches`, `medicines`, `dim_date` → `dispensing_events`) using safe division (`DIVIDE`), filter-context modification (`CALCULATE`), and dynamic cross-filtering.
  
## Data Model (Star Schema)
The model connects three dimension tables to a central dispensing fact table using active one-to-many (`1:*`) relationships:
- **`branches`** → `dispensing_events`
- **`medicines`** → `dispensing_events`
- **`dim_date`** → `dispensing_events` (calendar table built in Power Query/DAX with chronological `Month_Year` sorting via `Month_Num`)

## Key DAX Measures
- **Total Dispensed Items:** `COUNTROWS(dispensing_events)`
- **Total Quantity:** `SUM(dispensing_events[quantity])`
- **Total Cost (£):** `SUMX(dispensing_events, dispensing_events[quantity] * RELATED(medicines[unit_cost_gbp]))`

## Repository Structure
- `pharmacy_ops.xlsx` — Source operational dataset (`branches`, `medicines`, `dispensing_events`)
- `powerbi/pharmacy_ops_dashboard.pbix` — Interactive Power BI Desktop report
- `powerbi/dashboard_preview.png` — Static report preview screenshot

> *Note: Built with sample/synthetic operational data for portfolio demonstration.*
