# Data Quality Log & Assumptions

This log records how edge cases in the synthetic dispensing dataset are handled across SQL, Excel/Power Query, and Power BI.

## Dataset Scope
- **Source:** 100% synthetic community pharmacy dispensing records (`sql/seed_sample.sql`). No real patient, NHS, or employer data is present.
- **Grain:** One row per `dispense_id` line item linked to `branches`, `patients`, and `medicines`.

## Handling Rules
- **Pending / uncollected items (`dispensed_dt IS NULL`):** Retained in `dispensing_events` so branch leads can track owed/pending workload; excluded from `dispensed_dt`-based time-series totals (Tasks 10–11) and surfaced separately in Task 4.
- **Missing reimbursement (`reimbursement_gbp IS NULL`):** Imputed with `0.00` via `COALESCE()` only for **cumulative cash/margin sums** (Task 5 & Task 11). Excluded from average claim calculations so missing claims do not artificially depress averages.
- **Zero or negative quantities:** Quarantined during Excel/Power Query validation checks before publishing KPI cards; investigate root cause (returns vs. data-entry errors).
- **Duplicate `dispense_id` keys:** Rejected or deduplicated keeping the latest verified record; documented in reconciliation notes before Power BI refresh.
- **Date intelligence:** Power BI uses a dedicated `dim_date` table linked to `dispensed_dt` (active `1:*` relationship); `prescribed_dt` remains inactive for turnaround analysis.
