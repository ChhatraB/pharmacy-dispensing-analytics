# pharmacy-dispensing-analytics
# Community Pharmacy & Dispensing Operations Analytics

An end-to-end data analyst portfolio project built with **SQL**, **Advanced Excel (Power Query)**, and **Power BI (DAX)** using a synthetic community pharmacy dispensing dataset.

> **Privacy note:** All records in this repository are 100% synthetic. No real patient, NHS, or employer data is included.

---

## Business Problem
Community pharmacy branches need clear visibility into:
- Pending, uncollected, or owed prescriptions (`dispensed_dt IS NULL`)
- Gross drug cost vs. reimbursement margins by branch and BNF chapter
- Channel mix (`Walk-in`, `EPS`, `Delivery`) and patient delivery adoption
- Month-over-month (MoM) and year-over-year (YoY) dispensing momentum

---

## Data Model (Star Schema)
- **Fact table:** `dispensing_events` (one row per dispensed or pending item)
- **Dimension tables:** `branches`, `patients`, `medicines`, and `dim_date` (Power BI Calendar table)
- **Relationships:** `1:*` single-direction from dimensions to `dispensing_events`

---

## Key Analytical Decisions & Trade-offs

### 1. `LEFT JOIN` vs. `INNER JOIN`
- **Choice:** Defaulted to `LEFT JOIN` when joining `dispensing_events` to dimension tables (`branches`, `patients`, `medicines`) and when auditing unmatched records.
- **Why:** An `INNER JOIN` silently drops rows with missing foreign keys or unmatched patients, which can hide operational issues (e.g., pending prescriptions or unmapped codes) and understate totals. Row counts are checked before and after every join to prevent accidental fan-out.

### 2. `COALESCE` vs. Filtering Out `NULL`s (`WHERE ... IS NOT NULL`)
- **Choice:** Used `COALESCE(reimbursement_gbp, 0)` only when calculating **total** cash/margin sums where a missing claim should be treated as £0 received so far. Kept `NULL`s un-imputed when calculating **averages** (e.g., average reimbursement per claimed item) and isolated `dispensed_dt IS NULL` into its own pending/owed queue.
- **Why:** Replacing `NULL` with `0` inside `AVG()` drags the average down artificially; filtering `NULL`s out of total counts hides pending workload from managers.

---

## Repository Structure
```text
pharmacy-dispensing-analytics/
├── README.md
├── sql/
│   ├── schema.sql          # Table definitions & constraints
│   ├── seed_sample.sql     # Synthetic starter data
│   └── queries.sql         # Progressive analyst queries (Tasks 4–11)
├── excel/
│   └── pharmacy_ops.xlsx   # Data hygiene, XLOOKUP/SUMIFS reconciliation, PivotTable
├── powerbi/
│   ├── pharmacy_ops.pbix   # Star-schema model, DAX measures, drill-through page
│   └── screenshots/        # Overview, Trends, and Drill-through PNGs
└── docs/
    └── data_quality_log.md # Quarantine rules & assumptions
