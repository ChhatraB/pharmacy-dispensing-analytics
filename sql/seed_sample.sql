-- =========================================================
-- Synthetic Seed Data: Community Pharmacy & Dispensing Ops
-- Safe for public GitHub repositories (100% fictitious)
-- =========================================================

INSERT INTO branches (branch_id, branch_name, region, postcode_area) VALUES
(1, 'Basingstoke Central', 'South East', 'RG21'),
(2, 'Winchester High St',  'South East', 'SO23'),
(3, 'Reading West',        'South East', 'RG30'),
(4, 'Southampton Port',    'South Coast', 'SO14');

INSERT INTO patients (patient_id, age_band, exempt_status, registered_dt) VALUES
(101, '55-74', 'Exempt',  '2024-01-15'),
(102, '75+',   'Exempt',  '2023-06-20'),
(103, '35-54', 'Paid',    '2025-02-10'),
(104, '18-34', 'Paid',    '2025-05-03'),
(105, '55-74', 'Unknown', '2024-11-12'),
(106, '75+',   'Exempt',  '2023-09-01');

INSERT INTO medicines (medicine_id, drug_name, bnf_chapter, formulation, unit_cost_gbp) VALUES
(201, 'Atorvastatin 20mg',   'Cardiovascular System', 'Tablet',  1.20),
(202, 'Amlodipine 5mg',      'Cardiovascular System', 'Tablet',  0.95),
(203, 'Salbutamol Inhaler',  'Respiratory System',    'Inhaler', 3.40),
(204, 'Omeprazole 20mg',     'Gastro-Intestinal',     'Capsule', 1.10),
(205, 'Metformin 500mg',     'Endocrine System',      'Tablet',  0.85),
(206, 'Amoxicillin 500mg',   'Infections',            'Capsule', 2.15);

INSERT INTO dispensing_events (
    dispense_id, branch_id, patient_id, medicine_id,
    prescribed_dt, dispensed_dt, quantity, reimbursement_gbp, channel
) VALUES
-- January 2026
(1001, 1, 101, 201, '2026-01-03', '2026-01-03', 28,  38.50, 'EPS'),
(1002, 1, 102, 202, '2026-01-05', '2026-01-06', 28,  31.20, 'Delivery'),
(1003, 2, 103, 203, '2026-01-08', '2026-01-08',  2,  12.00, 'Walk-in'),
(1004, 3, 104, 206, '2026-01-12', '2026-01-12', 21,  48.90, 'Walk-in'),
(1005, 4, 105, 204, '2026-01-18', '2026-01-19', 28,  34.00, 'EPS'),

-- February 2026
(1006, 1, 101, 201, '2026-02-03', '2026-02-04', 28,  38.50, 'EPS'),
(1007, 1, 106, 205, '2026-02-07', '2026-02-08', 56,  52.40, 'Delivery'),
(1008, 2, 103, 203, '2026-02-11', '2026-02-11',  2,  12.00, 'EPS'),
(1009, 3, 102, 202, '2026-02-15', '2026-02-16', 28,  31.20, 'Delivery'),
(1010, 4, 104, 206, '2026-02-20', NULL,         21,  NULL,  'Walk-in'), -- Pending / uncollected (tests NULL)

-- March 2026
(1011, 1, 101, 205, '2026-03-02', '2026-03-02', 56,  52.40, 'EPS'),
(1012, 2, 105, 204, '2026-03-06', '2026-03-07', 28,  NULL,  'EPS'),      -- Dispensed, reimbursement pending (tests COALESCE)
(1013, 3, 103, 201, '2026-03-10', '2026-03-10', 28,  38.50, 'Walk-in'),
(1014, 4, 106, 203, '2026-03-14', NULL,          1,  NULL,  'Delivery'), -- Pending delivery (tests NULL + Delivery)
(1015, 2, 101, 202, '2026-03-18', '2026-03-19', 28,  31.20, 'EPS');
