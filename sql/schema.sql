CREATE TABLE branches (
    branch_id      INT PRIMARY KEY,
    branch_name    VARCHAR(100) NOT NULL,
    region         VARCHAR(50) NOT NULL,
    postcode_area  VARCHAR(10) NOT NULL
);

CREATE TABLE patients (
    patient_id     INT PRIMARY KEY,
    age_band       VARCHAR(20) NOT NULL,   -- e.g. '18-34', '35-54', '55-74', '75+'
    exempt_status  VARCHAR(20) NOT NULL,   -- 'Exempt', 'Paid', 'Unknown'
    registered_dt  DATE NOT NULL
);

CREATE TABLE medicines (
    medicine_id    INT PRIMARY KEY,
    drug_name      VARCHAR(120) NOT NULL,
    bnf_chapter    VARCHAR(80) NOT NULL,
    formulation    VARCHAR(40) NOT NULL,   -- 'Tablet', 'Inhaler', 'Capsule', 'Liquid'
    unit_cost_gbp  DECIMAL(10,2) NOT NULL
);

CREATE TABLE dispensing_events (
    dispense_id      INT PRIMARY KEY,
    branch_id        INT NOT NULL REFERENCES branches(branch_id),
    patient_id       INT NOT NULL REFERENCES patients(patient_id),
    medicine_id      INT NOT NULL REFERENCES medicines(medicine_id),
    prescribed_dt    DATE NOT NULL,
    dispensed_dt     DATE NULL,              -- NULL = uncollected / owed / pending
    quantity         INT NOT NULL,
    reimbursement_gbp DECIMAL(10,2) NULL,
    channel          VARCHAR(20) NOT NULL    -- 'Walk-in', 'EPS', 'Delivery'
);
