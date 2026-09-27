SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';

CREATE DATABASE IF NOT EXISTS da_portfolio_pro1;
USE da_portfolio_pro1;


-- ==============================================================================
-- STEP 1.1: BULK INGESTION INTO MYSQL
-- ==============================================================================

-- 1. Create Raw Tables (No secondary indexes yet for fast loading)
DROP TABLE IF EXISTS raw_application_train;
CREATE TABLE raw_application_train (
    SK_ID_CURR INT PRIMARY KEY,
    TARGET INT,
    NAME_CONTRACT_TYPE VARCHAR(50),
    CODE_GENDER VARCHAR(10),
    AMT_INCOME_TOTAL DOUBLE,
    AMT_CREDIT DOUBLE,
    DAYS_BIRTH INT,
    DAYS_EMPLOYED INT
);

DROP TABLE IF EXISTS raw_bureau;
CREATE TABLE raw_bureau (
    SK_ID_CURR INT,
    SK_ID_BUREAU INT PRIMARY KEY,
    CREDIT_ACTIVE VARCHAR(20),
    DAYS_CREDIT INT,
    CREDIT_DAY_OVERDUE INT,
    AMT_CREDIT_SUM DOUBLE,
    AMT_CREDIT_SUM_OVERDUE DOUBLE
);

DROP TABLE IF EXISTS raw_bureau_balance;
CREATE TABLE raw_bureau_balance (
    SK_ID_BUREAU INT,
    MONTHS_BALANCE INT,
    STATUS VARCHAR(5)
);

DROP TABLE IF EXISTS raw_previous_application;
CREATE TABLE raw_previous_application (
    SK_ID_PREV INT PRIMARY KEY,
    SK_ID_CURR INT,
    NAME_CONTRACT_STATUS VARCHAR(50),
    AMT_APPLICATION DOUBLE,
    AMT_CREDIT DOUBLE
);

DROP TABLE IF EXISTS raw_pos_cash_balance;
CREATE TABLE raw_pos_cash_balance (
    SK_ID_PREV INT,
    SK_ID_CURR INT,
    MONTHS_BALANCE INT,
    CNT_INSTALMENT DOUBLE,
    SK_DPD INT,
    SK_DPD_DEF INT,
    NAME_CONTRACT_STATUS VARCHAR(50)
);

DROP TABLE IF EXISTS raw_credit_card_balance;
CREATE TABLE raw_credit_card_balance (
    SK_ID_PREV INT,
    SK_ID_CURR INT,
    MONTHS_BALANCE INT,
    AMT_BALANCE DOUBLE,
    SK_DPD INT,
    SK_DPD_DEF INT,
    NAME_CONTRACT_STATUS VARCHAR(50)
);

DROP TABLE IF EXISTS raw_installments_payments;
CREATE TABLE raw_installments_payments (
    SK_ID_PREV INT,
    SK_ID_CURR INT,
    NUM_INSTALMENT_NUMBER INT,
    DAYS_INSTALMENT DOUBLE,
    DAYS_ENTRY_PAYMENT DOUBLE,
    AMT_INSTALMENT DOUBLE,
    AMT_PAYMENT DOUBLE
);

-- 2. Bulk Load Data (Includes \r\n fixes and explicit column mappings)
LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/application_train_sample.csv'
INTO TABLE raw_application_train
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/bureau_sample.csv'
INTO TABLE raw_bureau
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/bureau_balance_sample.csv'
INTO TABLE raw_bureau_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/previous_application_sample.csv'
INTO TABLE raw_previous_application
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, AMT_APPLICATION, AMT_CREDIT, NAME_CONTRACT_STATUS);

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/POS_CASH_balance_sample.csv'
INTO TABLE raw_pos_cash_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, CNT_INSTALMENT, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS);

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/credit_card_balance_sample.csv'
INTO TABLE raw_credit_card_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, AMT_BALANCE, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS);

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/installments_payments_sample.csv'
INTO TABLE raw_installments_payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS;

-- 3. Add Join Indexes (Optimal to do after bulk load)
ALTER TABLE raw_bureau ADD INDEX idx_bur_curr (SK_ID_CURR);
ALTER TABLE raw_bureau_balance ADD INDEX idx_bb_bur (SK_ID_BUREAU);
ALTER TABLE raw_previous_application ADD INDEX idx_prev_curr (SK_ID_CURR);
ALTER TABLE raw_pos_cash_balance ADD INDEX idx_pos_prev (SK_ID_PREV), ADD INDEX idx_pos_curr (SK_ID_CURR);
ALTER TABLE raw_credit_card_balance ADD INDEX idx_cc_prev (SK_ID_PREV), ADD INDEX idx_cc_curr (SK_ID_CURR);
ALTER TABLE raw_installments_payments ADD INDEX idx_inst_prev (SK_ID_PREV), ADD INDEX idx_inst_curr (SK_ID_CURR);


-- ==============================================================================
-- STEP 1.2: STAR SCHEMA DESIGN
-- ==============================================================================

-- 1. Dim_Client (One row per applicant)
DROP TABLE IF EXISTS dim_client;
CREATE TABLE dim_client AS
SELECT 
    SK_ID_CURR, TARGET, NAME_CONTRACT_TYPE, CODE_GENDER, AMT_INCOME_TOTAL, AMT_CREDIT, DAYS_BIRTH, DAYS_EMPLOYED
FROM raw_application_train;
ALTER TABLE dim_client ADD PRIMARY KEY (SK_ID_CURR);

-- 2. Dim_Previous_Loan (One row per historical loan)
DROP TABLE IF EXISTS dim_previous_loan;
CREATE TABLE dim_previous_loan AS
SELECT 
    SK_ID_PREV, SK_ID_CURR, NAME_CONTRACT_STATUS, AMT_APPLICATION, AMT_CREDIT
FROM raw_previous_application;
ALTER TABLE dim_previous_loan ADD PRIMARY KEY (SK_ID_PREV);
ALTER TABLE dim_previous_loan ADD INDEX idx_dim_prev_curr (SK_ID_CURR);

-- 3. Dim_Month_Relative (Our synthetic "Date" dimension spanning 96 months)
DROP TABLE IF EXISTS dim_month_relative;
CREATE TABLE dim_month_relative AS
WITH RECURSIVE MonthSeq AS (
    SELECT 0 AS MONTHS_BALANCE
    UNION ALL
    SELECT MONTHS_BALANCE - 1 FROM MonthSeq WHERE MONTHS_BALANCE > -96
)
SELECT MONTHS_BALANCE FROM MonthSeq;
ALTER TABLE dim_month_relative ADD PRIMARY KEY (MONTHS_BALANCE);

-- 4. Fact_Bureau_Credit (External credit monthly history)
DROP TABLE IF EXISTS fact_bureau_credit;
CREATE TABLE fact_bureau_credit AS
SELECT 
    b.SK_ID_CURR, bb.SK_ID_BUREAU, bb.MONTHS_BALANCE, bb.STATUS, b.CREDIT_ACTIVE
FROM raw_bureau_balance bb
JOIN raw_bureau b ON bb.SK_ID_BUREAU = b.SK_ID_BUREAU;
ALTER TABLE fact_bureau_credit ADD INDEX idx_fbc_curr (SK_ID_CURR);
ALTER TABLE fact_bureau_credit ADD INDEX idx_fbc_month (MONTHS_BALANCE);

-- 5. Fact_Loan_Snapshot (Internal Home Credit monthly DPD history)
DROP TABLE IF EXISTS fact_loan_snapshot;
CREATE TABLE fact_loan_snapshot AS
SELECT 
    SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS, 'POS_CASH' AS product_type
FROM raw_pos_cash_balance
UNION ALL
SELECT 
    SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS, 'CREDIT_CARD' AS product_type
FROM raw_credit_card_balance;
ALTER TABLE fact_loan_snapshot ADD INDEX idx_fls_prev (SK_ID_PREV);
ALTER TABLE fact_loan_snapshot ADD INDEX idx_fls_curr (SK_ID_CURR);
ALTER TABLE fact_loan_snapshot ADD INDEX idx_fls_month (MONTHS_BALANCE);

-- 6. Fact_Installment_Behavior (Individual payment events)
DROP TABLE IF EXISTS fact_installment_behavior;
CREATE TABLE fact_installment_behavior AS
SELECT 
    SK_ID_PREV, SK_ID_CURR, NUM_INSTALMENT_NUMBER, DAYS_INSTALMENT, DAYS_ENTRY_PAYMENT, AMT_INSTALMENT, AMT_PAYMENT,
    (DAYS_ENTRY_PAYMENT - DAYS_INSTALMENT) AS payment_delay_days
FROM raw_installments_payments;
ALTER TABLE fact_installment_behavior ADD INDEX idx_fib_prev (SK_ID_PREV);
ALTER TABLE fact_installment_behavior ADD INDEX idx_fib_curr (SK_ID_CURR);


-- ==============================================================================
-- STEP 1.3: FEATURE ENGINEERING & SBV MAPPING
-- ==============================================================================

-- 1. View: SBV Debt Classification & Monthly Status 
DROP VIEW IF EXISTS vw_loan_monthly_status;
CREATE VIEW vw_loan_monthly_status AS
SELECT 
    SK_ID_PREV,
    SK_ID_CURR,
    MONTHS_BALANCE,
    product_type,
    SK_DPD,
    -- Current SBV Debt Group
    CASE 
        WHEN SK_DPD < 10 THEN 'Nhom 1'
        WHEN SK_DPD BETWEEN 10 AND 90 THEN 'Nhom 2'
        WHEN SK_DPD BETWEEN 91 AND 180 THEN 'Nhom 3'
        WHEN SK_DPD BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN SK_DPD > 360 THEN 'Nhom 5'
        ELSE 'Unknown'
    END AS sbv_debt_group,
    -- Migration Logic: Previous month
    LAG(
        CASE 
            WHEN SK_DPD < 10 THEN 'Nhom 1'
            WHEN SK_DPD BETWEEN 10 AND 90 THEN 'Nhom 2'
            WHEN SK_DPD BETWEEN 91 AND 180 THEN 'Nhom 3'
            WHEN SK_DPD BETWEEN 181 AND 360 THEN 'Nhom 4'
            WHEN SK_DPD > 360 THEN 'Nhom 5'
            ELSE 'Unknown'
        END
    ) OVER (PARTITION BY SK_ID_PREV ORDER BY MONTHS_BALANCE ASC) AS previous_month_debt_group,
    -- True Rolling Window (Max DPD in trailing 6 months)
    MAX(SK_DPD) OVER (
        PARTITION BY SK_ID_PREV ORDER BY MONTHS_BALANCE ASC ROWS BETWEEN 5 PRECEDING AND CURRENT ROW
    ) AS rolling_6m_max_dpd
FROM fact_loan_snapshot;

-- 2. View: Client-Level Aggregated Risk Features 
DROP VIEW IF EXISTS vw_client_risk_features;
CREATE VIEW vw_client_risk_features AS
WITH InstallmentBehavior AS (
    SELECT 
        SK_ID_CURR,
        COUNT(NUM_INSTALMENT_NUMBER) AS total_installments,
        SUM(CASE WHEN payment_delay_days > 0 THEN 1 ELSE 0 END) AS total_late_payments,
        SUM(CASE WHEN payment_delay_days > 0 AND DAYS_INSTALMENT >= -365 THEN 1 ELSE 0 END) AS late_payments_last_12m,
        MAX(payment_delay_days) AS max_delay_days
    FROM fact_installment_behavior
    GROUP BY SK_ID_CURR
),
MaxDPD AS (
    SELECT SK_ID_CURR, MAX(SK_DPD) AS max_historical_dpd
    FROM fact_loan_snapshot
    GROUP BY SK_ID_CURR
),
CurrentDPD AS (
    -- Get the true terminal state of every loan, ignoring "Completed" (paid off) loans
    SELECT 
        f.SK_ID_CURR,
        MAX(f.SK_DPD) AS current_dpd
    FROM fact_loan_snapshot f
    INNER JOIN (
        SELECT SK_ID_PREV, MAX(MONTHS_BALANCE) AS latest_month
        FROM fact_loan_snapshot
        GROUP BY SK_ID_PREV
    ) latest ON f.SK_ID_PREV = latest.SK_ID_PREV AND f.MONTHS_BALANCE = latest.latest_month
    WHERE f.NAME_CONTRACT_STATUS != 'Completed'
    GROUP BY f.SK_ID_CURR
),
RollingMax AS (
    SELECT SK_ID_CURR, MAX(rolling_6m_max_dpd) AS max_rolling_6m_dpd
    FROM vw_loan_monthly_status
    GROUP BY SK_ID_CURR
)
SELECT 
    c.SK_ID_CURR, c.TARGET, c.AMT_INCOME_TOTAL, c.AMT_CREDIT, c.DAYS_EMPLOYED,
    ib.total_installments, ib.total_late_payments, ib.late_payments_last_12m, ib.max_delay_days,
    IFNULL(md.max_historical_dpd, 0) AS max_historical_dpd,
    IFNULL(rm.max_rolling_6m_dpd, 0) AS max_rolling_6m_dpd,
    
    CASE 
        WHEN IFNULL(md.max_historical_dpd, 0) < 10 THEN 'Nhom 1'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 10 AND 90 THEN 'Nhom 2'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 91 AND 180 THEN 'Nhom 3'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN IFNULL(md.max_historical_dpd, 0) > 360 THEN 'Nhom 5'
    END AS worst_historical_debt_group,

    CASE 
        WHEN IFNULL(cd.current_dpd, 0) < 10 THEN 'Nhom 1'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 10 AND 90 THEN 'Nhom 2'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 91 AND 180 THEN 'Nhom 3'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN IFNULL(cd.current_dpd, 0) > 360 THEN 'Nhom 5'
    END AS current_debt_group

FROM dim_client c
LEFT JOIN InstallmentBehavior ib ON c.SK_ID_CURR = ib.SK_ID_CURR
LEFT JOIN MaxDPD md ON c.SK_ID_CURR = md.SK_ID_CURR
LEFT JOIN CurrentDPD cd ON c.SK_ID_CURR = cd.SK_ID_CURR
LEFT JOIN RollingMax rm ON c.SK_ID_CURR = rm.SK_ID_CURR;


USE da_portfolio_pro1;

-- 1. Empty the misaligned tables
TRUNCATE TABLE raw_pos_cash_balance;
TRUNCATE TABLE raw_credit_card_balance;

-- 2. Load Data with CORRECTED Pandas physical column order
LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/POS_CASH_balance_sample.csv'
INTO TABLE raw_pos_cash_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, CNT_INSTALMENT, NAME_CONTRACT_STATUS, SK_DPD, SK_DPD_DEF);

-- SHOW WARNINGS LIMIT 5; -- (Optional: Run this line manually if it warns again, but it will be 0)

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/MVP_Sample/credit_card_balance_sample.csv'
INTO TABLE raw_credit_card_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, AMT_BALANCE, NAME_CONTRACT_STATUS, SK_DPD, SK_DPD_DEF);


-- 3. Rebuild Fact Table to pull the correctly aligned data
DROP TABLE IF EXISTS fact_loan_snapshot;
CREATE TABLE fact_loan_snapshot AS
SELECT 
    SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS, 'POS_CASH' AS product_type
FROM raw_pos_cash_balance
UNION ALL
SELECT 
    SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS, 'CREDIT_CARD' AS product_type
FROM raw_credit_card_balance;

ALTER TABLE fact_loan_snapshot ADD INDEX idx_fls_prev (SK_ID_PREV);
ALTER TABLE fact_loan_snapshot ADD INDEX idx_fls_curr (SK_ID_CURR);
ALTER TABLE fact_loan_snapshot ADD INDEX idx_fls_month (MONTHS_BALANCE);

USE da_portfolio_pro1;
SELECT NAME_CONTRACT_STATUS, COUNT(*) AS row_count
FROM fact_loan_snapshot
GROUP BY NAME_CONTRACT_STATUS
ORDER BY row_count DESC;


-- FULL SCALE RUNNING (EARLIER: 15% SAMPLE)
USE da_portfolio_pro1;

-- 1. Drop secondary indexes on large tables BEFORE loading (rebuild after — much faster at this scale)
ALTER TABLE raw_pos_cash_balance DROP INDEX idx_pos_prev, DROP INDEX idx_pos_curr;
ALTER TABLE raw_credit_card_balance DROP INDEX idx_cc_prev, DROP INDEX idx_cc_curr;
ALTER TABLE raw_installments_payments DROP INDEX idx_inst_prev, DROP INDEX idx_inst_curr;
ALTER TABLE fact_loan_snapshot DROP INDEX idx_fls_prev, DROP INDEX idx_fls_curr, DROP INDEX idx_fls_month;
ALTER TABLE fact_installment_behavior DROP INDEX idx_fib_prev, DROP INDEX idx_fib_curr;

-- 2. Empty the tables
TRUNCATE TABLE raw_application_train;
TRUNCATE TABLE raw_previous_application;
TRUNCATE TABLE raw_pos_cash_balance;
TRUNCATE TABLE raw_credit_card_balance;
TRUNCATE TABLE raw_installments_payments;
TRUNCATE TABLE dim_client;
TRUNCATE TABLE dim_previous_loan;
TRUNCATE TABLE fact_loan_snapshot;
TRUNCATE TABLE fact_installment_behavior;

-- 3. Load 100% Data (paths point to your Full_Scale folder — already correct per your Step A output)
LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/Full_Scale/application_train.csv'
INTO TABLE raw_application_train
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_CURR, TARGET, NAME_CONTRACT_TYPE, CODE_GENDER, AMT_INCOME_TOTAL, AMT_CREDIT, DAYS_BIRTH, DAYS_EMPLOYED);

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/Full_Scale/previous_application.csv'
INTO TABLE raw_previous_application
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, AMT_APPLICATION, AMT_CREDIT, NAME_CONTRACT_STATUS);

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/Full_Scale/POS_CASH_balance.csv'
INTO TABLE raw_pos_cash_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, CNT_INSTALMENT, NAME_CONTRACT_STATUS, SK_DPD, SK_DPD_DEF);

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/Full_Scale/credit_card_balance.csv'
INTO TABLE raw_credit_card_balance
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, AMT_BALANCE, NAME_CONTRACT_STATUS, SK_DPD, SK_DPD_DEF);

LOAD DATA LOCAL INFILE 'D:/_Python/Year4_Semester1/_Portfolio/Project 1/data_home_credit_default_risk/Full_Scale/installments_payments.csv'
INTO TABLE raw_installments_payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n' IGNORE 1 ROWS
(SK_ID_PREV, SK_ID_CURR, NUM_INSTALMENT_NUMBER, DAYS_INSTALMENT, DAYS_ENTRY_PAYMENT, AMT_INSTALMENT, AMT_PAYMENT);

-- 4. Diagnostic Check 1 — STOP HERE if these values look wrong (should read 'Active', 'Completed', etc.)
SELECT NAME_CONTRACT_STATUS, COUNT(*) AS row_count FROM raw_pos_cash_balance GROUP BY NAME_CONTRACT_STATUS ORDER BY row_count DESC;

-- 5. Re-insert Data into Star Schema Facts & Dimensions
INSERT INTO dim_client SELECT * FROM raw_application_train;
INSERT INTO dim_previous_loan SELECT * FROM raw_previous_application;

INSERT INTO fact_loan_snapshot
SELECT SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS, 'POS_CASH' AS product_type FROM raw_pos_cash_balance
UNION ALL
SELECT SK_ID_PREV, SK_ID_CURR, MONTHS_BALANCE, SK_DPD, SK_DPD_DEF, NAME_CONTRACT_STATUS, 'CREDIT_CARD' AS product_type FROM raw_credit_card_balance;

INSERT INTO fact_installment_behavior
SELECT SK_ID_PREV, SK_ID_CURR, NUM_INSTALMENT_NUMBER, DAYS_INSTALMENT, DAYS_ENTRY_PAYMENT, AMT_INSTALMENT, AMT_PAYMENT, (DAYS_ENTRY_PAYMENT - DAYS_INSTALMENT) AS payment_delay_days 
FROM raw_installments_payments;

-- 6. Rebuild indexes now that data is loaded (single fast sweep instead of incremental)
ALTER TABLE raw_pos_cash_balance ADD INDEX idx_pos_prev (SK_ID_PREV), ADD INDEX idx_pos_curr (SK_ID_CURR);
ALTER TABLE raw_credit_card_balance ADD INDEX idx_cc_prev (SK_ID_PREV), ADD INDEX idx_cc_curr (SK_ID_CURR);
ALTER TABLE raw_installments_payments ADD INDEX idx_inst_prev (SK_ID_PREV), ADD INDEX idx_inst_curr (SK_ID_CURR);
ALTER TABLE fact_loan_snapshot ADD INDEX idx_fls_prev (SK_ID_PREV), ADD INDEX idx_fls_curr (SK_ID_CURR), ADD INDEX idx_fls_month (MONTHS_BALANCE);
ALTER TABLE fact_installment_behavior ADD INDEX idx_fib_prev (SK_ID_PREV), ADD INDEX idx_fib_curr (SK_ID_CURR);

-- 7. Diagnostic Check 2 — final confirmation before moving to Step B.5
SELECT NAME_CONTRACT_STATUS, COUNT(*) AS row_count FROM fact_loan_snapshot GROUP BY NAME_CONTRACT_STATUS ORDER BY row_count DESC;
SELECT COUNT(*) AS total_clients FROM dim_client;

USE da_portfolio_pro1;

-- 1. Allocate 256MB RAM for sorting window functions in this session
SET SESSION sort_buffer_size = 256 * 1024 * 1024;
SET SESSION read_buffer_size = 64 * 1024 * 1024;

-- 2. Drop any partially-created table from the previous timed-out attempt
DROP TABLE IF EXISTS vw_loan_monthly_status_export;

-- 3. Run the materialization with memory boost & unlimited timeout
CREATE TABLE vw_loan_monthly_status_export AS 
SELECT * FROM vw_loan_monthly_status;

-- 4. Verify completion
SELECT COUNT(*) AS total_rows FROM vw_loan_monthly_status_export;

SHOW VARIABLES LIKE 'secure_file_priv';

-- 1. Export the large monthly file (13.8M rows ~ 15-25 seconds)
SELECT * 
FROM vw_loan_monthly_status_export
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 9.1/Uploads/vw_loan_monthly_status.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n';

-- `vw_client_risk_features` still references the original vw_loan_monthly_status VIEW, not new materialized table
-- inside its RollingMax CTE

USE da_portfolio_pro1;

DROP VIEW IF EXISTS vw_client_risk_features;
CREATE VIEW vw_client_risk_features AS
WITH InstallmentBehavior AS (
    SELECT 
        SK_ID_CURR,
        COUNT(NUM_INSTALMENT_NUMBER) AS total_installments,
        SUM(CASE WHEN payment_delay_days > 0 THEN 1 ELSE 0 END) AS total_late_payments,
        SUM(CASE WHEN payment_delay_days > 0 AND DAYS_INSTALMENT >= -365 THEN 1 ELSE 0 END) AS late_payments_last_12m,
        MAX(payment_delay_days) AS max_delay_days
    FROM fact_installment_behavior
    GROUP BY SK_ID_CURR
),
MaxDPD AS (
    SELECT SK_ID_CURR, MAX(SK_DPD) AS max_historical_dpd
    FROM fact_loan_snapshot
    GROUP BY SK_ID_CURR
),
CurrentDPD AS (
    SELECT 
        f.SK_ID_CURR,
        MAX(f.SK_DPD) AS current_dpd
    FROM fact_loan_snapshot f
    INNER JOIN (
        SELECT SK_ID_PREV, MAX(MONTHS_BALANCE) AS latest_month
        FROM fact_loan_snapshot
        GROUP BY SK_ID_PREV
    ) latest ON f.SK_ID_PREV = latest.SK_ID_PREV AND f.MONTHS_BALANCE = latest.latest_month
    WHERE f.NAME_CONTRACT_STATUS != 'Completed'
    GROUP BY f.SK_ID_CURR
),
RollingMax AS (
    -- FIXED: reads from the materialized table, not the live view
    SELECT SK_ID_CURR, MAX(rolling_6m_max_dpd) AS max_rolling_6m_dpd
    FROM vw_loan_monthly_status_export
    GROUP BY SK_ID_CURR
)
SELECT 
    c.SK_ID_CURR, c.TARGET, c.AMT_INCOME_TOTAL, c.AMT_CREDIT, c.DAYS_EMPLOYED,
    ib.total_installments, ib.total_late_payments, ib.late_payments_last_12m, ib.max_delay_days,
    IFNULL(md.max_historical_dpd, 0) AS max_historical_dpd,
    IFNULL(rm.max_rolling_6m_dpd, 0) AS max_rolling_6m_dpd,
    CASE 
        WHEN IFNULL(md.max_historical_dpd, 0) < 10 THEN 'Nhom 1'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 10 AND 90 THEN 'Nhom 2'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 91 AND 180 THEN 'Nhom 3'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN IFNULL(md.max_historical_dpd, 0) > 360 THEN 'Nhom 5'
    END AS worst_historical_debt_group,
    CASE 
        WHEN IFNULL(cd.current_dpd, 0) < 10 THEN 'Nhom 1'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 10 AND 90 THEN 'Nhom 2'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 91 AND 180 THEN 'Nhom 3'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN IFNULL(cd.current_dpd, 0) > 360 THEN 'Nhom 5'
    END AS current_debt_group
FROM dim_client c
LEFT JOIN InstallmentBehavior ib ON c.SK_ID_CURR = ib.SK_ID_CURR
LEFT JOIN MaxDPD md ON c.SK_ID_CURR = md.SK_ID_CURR
LEFT JOIN CurrentDPD cd ON c.SK_ID_CURR = cd.SK_ID_CURR
LEFT JOIN RollingMax rm ON c.SK_ID_CURR = rm.SK_ID_CURR;

SELECT * 
FROM vw_client_risk_features
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 9.1/Uploads/vw_client_risk_features.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n';

-- `vw_client_risk_features view` still has three massive CTEs doing aggregations (SUM, MAX, COUNT) across 13.8 million rows 
-- calculate 4 aggregations one by one, save them as physical tables with Primary Keys (indexes), and then join them 

USE da_portfolio_pro1;

-- 0. Session memory tuning (safe to keep, cheap insurance)
SET SESSION tmp_table_size = 512 * 1024 * 1024;
SET SESSION max_heap_table_size = 512 * 1024 * 1024;
SET SESSION sort_buffer_size = 256 * 1024 * 1024;

-- ---------------------------------------------------------
-- PART A: Break down the massive aggregations into Indexed Tables
-- ---------------------------------------------------------

-- 1. Aggregate Installment Behavior
DROP TABLE IF EXISTS agg_installment_behavior;
CREATE TABLE agg_installment_behavior AS
SELECT 
    SK_ID_CURR,
    COUNT(NUM_INSTALMENT_NUMBER) AS total_installments,
    SUM(CASE WHEN payment_delay_days > 0 THEN 1 ELSE 0 END) AS total_late_payments,
    SUM(CASE WHEN payment_delay_days > 0 AND DAYS_INSTALMENT >= -365 THEN 1 ELSE 0 END) AS late_payments_last_12m,
    MAX(payment_delay_days) AS max_delay_days
FROM fact_installment_behavior
GROUP BY SK_ID_CURR;
ALTER TABLE agg_installment_behavior ADD PRIMARY KEY (SK_ID_CURR);

-- 2. Aggregate Max Historical DPD
DROP TABLE IF EXISTS agg_max_dpd;
CREATE TABLE agg_max_dpd AS
SELECT SK_ID_CURR, MAX(SK_DPD) AS max_historical_dpd
FROM fact_loan_snapshot
GROUP BY SK_ID_CURR;
ALTER TABLE agg_max_dpd ADD PRIMARY KEY (SK_ID_CURR);

-- 3. Aggregate Current DPD (two-step)
DROP TABLE IF EXISTS agg_latest_month;
CREATE TABLE agg_latest_month AS
SELECT SK_ID_PREV, MAX(MONTHS_BALANCE) AS latest_month
FROM fact_loan_snapshot
GROUP BY SK_ID_PREV;
ALTER TABLE agg_latest_month ADD PRIMARY KEY (SK_ID_PREV);

DROP TABLE IF EXISTS agg_current_dpd;
CREATE TABLE agg_current_dpd AS
SELECT f.SK_ID_CURR, MAX(f.SK_DPD) AS current_dpd
FROM fact_loan_snapshot f
INNER JOIN agg_latest_month latest 
    ON f.SK_ID_PREV = latest.SK_ID_PREV AND f.MONTHS_BALANCE = latest.latest_month
WHERE f.NAME_CONTRACT_STATUS != 'Completed'
GROUP BY f.SK_ID_CURR;
ALTER TABLE agg_current_dpd ADD PRIMARY KEY (SK_ID_CURR);

-- 4. Aggregate Rolling 6M Max (reads from your already-materialized table)
DROP TABLE IF EXISTS agg_rolling_max;
CREATE TABLE agg_rolling_max AS
SELECT SK_ID_CURR, MAX(rolling_6m_max_dpd) AS max_rolling_6m_dpd
FROM vw_loan_monthly_status_export
GROUP BY SK_ID_CURR;
ALTER TABLE agg_rolling_max ADD PRIMARY KEY (SK_ID_CURR);

-- ---------------------------------------------------------
-- PART B: Build the Final Physical Table & Export
-- ---------------------------------------------------------

-- 5. Fast Indexed Join
DROP TABLE IF EXISTS vw_client_risk_features_export;
CREATE TABLE vw_client_risk_features_export AS
SELECT 
    c.SK_ID_CURR, c.TARGET, c.AMT_INCOME_TOTAL, c.AMT_CREDIT, c.DAYS_EMPLOYED,
    ib.total_installments, ib.total_late_payments, ib.late_payments_last_12m, ib.max_delay_days,
    IFNULL(md.max_historical_dpd, 0) AS max_historical_dpd,
    IFNULL(rm.max_rolling_6m_dpd, 0) AS max_rolling_6m_dpd,
    CASE 
        WHEN IFNULL(md.max_historical_dpd, 0) < 10 THEN 'Nhom 1'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 10 AND 90 THEN 'Nhom 2'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 91 AND 180 THEN 'Nhom 3'
        WHEN IFNULL(md.max_historical_dpd, 0) BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN IFNULL(md.max_historical_dpd, 0) > 360 THEN 'Nhom 5'
    END AS worst_historical_debt_group,
    CASE 
        WHEN IFNULL(cd.current_dpd, 0) < 10 THEN 'Nhom 1'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 10 AND 90 THEN 'Nhom 2'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 91 AND 180 THEN 'Nhom 3'
        WHEN IFNULL(cd.current_dpd, 0) BETWEEN 181 AND 360 THEN 'Nhom 4'
        WHEN IFNULL(cd.current_dpd, 0) > 360 THEN 'Nhom 5'
    END AS current_debt_group
FROM dim_client c
LEFT JOIN agg_installment_behavior ib ON c.SK_ID_CURR = ib.SK_ID_CURR
LEFT JOIN agg_max_dpd md ON c.SK_ID_CURR = md.SK_ID_CURR
LEFT JOIN agg_current_dpd cd ON c.SK_ID_CURR = cd.SK_ID_CURR
LEFT JOIN agg_rolling_max rm ON c.SK_ID_CURR = rm.SK_ID_CURR;

-- 5.5 Checkpoint — should read exactly 307511 (matches dim_client)
SELECT COUNT(*) AS total_rows FROM vw_client_risk_features_export;

-- 6. Export 
SELECT * 
FROM vw_client_risk_features_export
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 9.1/Uploads/vw_client_risk_features.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n';

SHOW PROCESSLIST;