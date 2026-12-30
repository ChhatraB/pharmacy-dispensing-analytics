# Community Pharmacy Operations Dashboard (Power BI)

An interactive Power BI dashboard analyzing community pharmacy dispensing operations, branch performance, monthly trends, and estimated dispensing costs.

## Dashboard Preview
![Community Pharmacy Operations Dashboard](Powerbi/dashboard_preview.png)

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
- `Powerbi/pharmacy_ops_dashboard.pbix` — Interactive Power BI Desktop report
- `Powerbi/dashboard_preview.png` — Static report preview screenshot

> *Note: Built with sample/synthetic operational data for portfolio demonstration.*
