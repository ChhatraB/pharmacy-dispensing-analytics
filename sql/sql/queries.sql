-- =========================================================
-- Progressive Analyst Queries: Tasks 4–11
-- Dataset: Community Pharmacy & Dispensing Operations
-- =========================================================

-- ---------------------------------------------------------
-- Task 4: Pending & owed prescriptions (dispensed_dt IS NULL)
-- ---------------------------------------------------------
SELECT
    de.dispense_id,
    b.branch_name,
    de.patient_id,
    m.drug_name,
    de.prescribed_dt,
    de.channel
    -- Dialect examples for days waiting:
    -- PostgreSQL: (CURRENT_DATE - de.prescribed_dt) AS days_waiting
    -- SQL Server: DATEDIFF(day, de.prescribed_dt, GETDATE()) AS days_waiting
    -- MySQL:      DATEDIFF(CURDATE(), de.prescribed_dt) AS days_waiting
FROM dispensing_events de
LEFT JOIN branches b
    ON de.branch_id = b.branch_id
LEFT JOIN medicines m
    ON de.medicine_id = m.medicine_id
WHERE de.dispensed_dt IS NULL
ORDER BY de.prescribed_dt ASC;


-- ---------------------------------------------------------
-- Task 5: Reimbursement vs. gross cost (COALESCE on totals)
-- ---------------------------------------------------------
SELECT
    de.dispense_id,
    b.branch_name,
    m.drug_name,
    de.quantity,
    (de.quantity * m.unit_cost_gbp) AS gross_cost_gbp,
    de.reimbursement_gbp AS raw_reimbursement_gbp,
    COALESCE(de.reimbursement_gbp, 0.00) AS reimbursement_for_totals_gbp,
    COALESCE(de.reimbursement_gbp, 0.00) - (de.quantity * m.unit_cost_gbp) AS margin_gbp
FROM dispensing_events de
LEFT JOIN branches b
    ON de.branch_id = b.branch_id
LEFT JOIN medicines m
    ON de.medicine_id = m.medicine_id
ORDER BY de.dispense_id;


-- ---------------------------------------------------------
-- Task 6: Join-explosion guard (row-count check)
-- ---------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM dispensing_events) AS fact_rows_before_join,
    COUNT(*) AS rows_after_left_joins,
    COUNT(DISTINCT de.dispense_id) AS distinct_dispense_ids
FROM dispensing_events de
LEFT JOIN branches b
    ON de.branch_id = b.branch_id
LEFT JOIN patients p
    ON de.patient_id = p.patient_id
LEFT JOIN medicines m
    ON de.medicine_id = m.medicine_id;


-- ---------------------------------------------------------
-- Task 7: High-volume BNF chapters & channels (GROUP BY + HAVING)
-- ---------------------------------------------------------
SELECT
    m.bnf_chapter,
    de.channel,
    COUNT(*) AS line_items,
    SUM(de.quantity) AS total_units,
    ROUND(AVG(de.quantity), 2) AS avg_units_per_item
FROM dispensing_events de
LEFT JOIN medicines m
    ON de.medicine_id = m.medicine_id
GROUP BY
    m.bnf_chapter,
    de.channel
HAVING
    SUM(de.quantity) >= 50
    AND AVG(de.quantity) > 2
ORDER BY total_units DESC;


-- ---------------------------------------------------------
-- Task 8: Pivoted channel matrix per branch (CASE WHEN)
-- ---------------------------------------------------------
SELECT
    b.branch_id,
    b.branch_name,
    SUM(CASE WHEN de.channel = 'Walk-in'  THEN de.quantity ELSE 0 END) AS walk_in_qty,
    SUM(CASE WHEN de.channel = 'EPS'      THEN de.quantity ELSE 0 END) AS eps_qty,
    SUM(CASE WHEN de.channel = 'Delivery' THEN de.quantity ELSE 0 END) AS delivery_qty,
    SUM(de.quantity) AS total_qty
FROM branches b
LEFT JOIN dispensing_events de
    ON b.branch_id = de.branch_id
GROUP BY
    b.branch_id,
    b.branch_name
ORDER BY b.branch_id;


-- ---------------------------------------------------------
-- Task 9: Patients with zero deliveries (NOT EXISTS)
-- ---------------------------------------------------------
SELECT
    p.patient_id,
    p.age_band,
    p.exempt_status
FROM patients p
WHERE NOT EXISTS (
    SELECT 1
    FROM dispensing_events de
    WHERE de.patient_id = p.patient_id
      AND de.channel = 'Delivery'
)
ORDER BY p.patient_id;


-- ---------------------------------------------------------
-- Task 10: Top medicines per region (CTE + DENSE_RANK)
-- ---------------------------------------------------------
WITH regional_drug_vol AS (
    SELECT
        b.region,
        m.drug_name,
        SUM(de.quantity) AS total_qty,
        DENSE_RANK() OVER (
            PARTITION BY b.region
            ORDER BY SUM(de.quantity) DESC
        ) AS vol_rank
    FROM dispensing_events de
    LEFT JOIN branches b
        ON de.branch_id = b.branch_id
    LEFT JOIN medicines m
        ON de.medicine_id = m.medicine_id
    WHERE de.dispensed_dt IS NOT NULL
    GROUP BY
        b.region,
        m.drug_name
)
SELECT
    region,
    vol_rank,
    drug_name,
    total_qty
FROM regional_drug_vol
WHERE vol_rank <= 3
ORDER BY region, vol_rank, drug_name;


-- ---------------------------------------------------------
-- Task 11: Monthly reimbursement, LAG MoM % & running total
-- ---------------------------------------------------------
WITH monthly_reimb AS (
    SELECT
        DATE_TRUNC('month', de.dispensed_dt)::DATE AS month_start,
        SUM(COALESCE(de.reimbursement_gbp, 0.00)) AS monthly_reimbursement_gbp
    FROM dispensing_events de
    WHERE de.dispensed_dt IS NOT NULL
    GROUP BY DATE_TRUNC('month', de.dispensed_dt)::DATE
)
SELECT
    month_start,
    monthly_reimbursement_gbp,
    LAG(monthly_reimbursement_gbp) OVER (ORDER BY month_start) AS prev_month_gbp,
    ROUND(
        (
            (monthly_reimbursement_gbp - LAG(monthly_reimbursement_gbp) OVER (ORDER BY month_start))
            / NULLIF(LAG(monthly_reimbursement_gbp) OVER (ORDER BY month_start), 0)
        ) * 100,
        2
    ) AS mom_pct_change,
    SUM(monthly_reimbursement_gbp) OVER (
        PARTITION BY EXTRACT(YEAR FROM month_start)
        ORDER BY month_start
    ) AS ytd_reimbursement_gbp
FROM monthly_reimb
ORDER BY month_start;
