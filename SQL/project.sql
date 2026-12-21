-- =========================================================
-- FINANCIAL LOAN PORTFOLIO & CREDIT RISK ANALYSIS
-- Database: financial_loan_analysis
-- Tool: MySQL 8.0+
--
-- Clean, reusable consolidated project SQL script.
--
-- IMPORTANT:
-- 1. The original source table is `financial_loan`.
-- 2. The working/analysis table is `loan_data`.
-- 3. Date columns in `loan_data` have already been restored.
--    This reusable script verifies them but does not update them.
-- 4. Good Loans = Fully Paid + Current.
--    Bad Loans = Charged Off.
-- 5. Charged-off percentages are descriptive rates, not proof
--    that any borrower characteristic caused default.
-- =========================================================


-- =========================================================
-- 1. DATABASE SETUP AND INITIAL INSPECTION
-- =========================================================

CREATE DATABASE IF NOT EXISTS financial_loan_analysis;
USE financial_loan_analysis;

SELECT COUNT(*) AS total_records
FROM loan_data;

SELECT *
FROM loan_data
LIMIT 10;

DESCRIBE loan_data;


-- =========================================================
-- 2. DATA QUALITY CHECKS
-- =========================================================

-- Check duplicate loan IDs
SELECT
    id,
    COUNT(*) AS duplicate_count
FROM loan_data
GROUP BY id
HAVING COUNT(*) > 1;

-- Check missing annual income
SELECT COUNT(*) AS missing_income
FROM loan_data
WHERE annual_income IS NULL;

-- Check zero annual income
SELECT COUNT(*) AS zero_income
FROM loan_data
WHERE annual_income = 0;

-- Check missing DTI
SELECT COUNT(*) AS missing_dti
FROM loan_data
WHERE dti IS NULL;

-- Check missing employment length
SELECT COUNT(*) AS missing_emp_length
FROM loan_data
WHERE emp_length IS NULL OR TRIM(emp_length) = '';

-- Check missing home ownership
SELECT COUNT(*) AS missing_home_ownership
FROM loan_data
WHERE home_ownership IS NULL OR TRIM(home_ownership) = '';

-- Check numeric column data types
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'financial_loan_analysis'
  AND TABLE_NAME = 'loan_data'
  AND COLUMN_NAME IN (
      'annual_income',
      'dti',
      'installment',
      'int_rate',
      'loan_amount',
      'total_acc',
      'total_payment'
  );

-- Confirm date column data types
SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'financial_loan_analysis'
  AND TABLE_NAME = 'loan_data'
  AND COLUMN_NAME IN (
      'issue_date',
      'last_payment_date',
      'next_payment_date',
      'last_credit_pull_date'
  );


-- Confirm all four date columns are populated before date-based analysis.
SELECT
    COUNT(*) AS total_records,
    SUM(issue_date IS NULL) AS missing_issue_dates,
    SUM(last_payment_date IS NULL) AS missing_last_payment_dates,
    SUM(next_payment_date IS NULL) AS missing_next_payment_dates,
    SUM(last_credit_pull_date IS NULL) AS missing_last_credit_pull_dates,
    MIN(issue_date) AS earliest_issue_date,
    MAX(issue_date) AS latest_issue_date
FROM loan_data;


-- =========================================================
-- 3. EXPLORATORY DATA ANALYSIS
-- =========================================================

-- Loan status distribution and percentage
SELECT
    loan_status,
    COUNT(*) AS total_loans,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM loan_data),
        2
    ) AS percentage
FROM loan_data
GROUP BY loan_status
ORDER BY percentage DESC;

-- Loan distribution by grade
SELECT
    grade,
    COUNT(*) AS total_loans
FROM loan_data
GROUP BY grade
ORDER BY grade;

-- Average interest rate by grade
SELECT
    grade,
    COUNT(*) AS total_loans,
    ROUND(AVG(int_rate) * 100, 2) AS avg_interest_rate
FROM loan_data
GROUP BY grade
ORDER BY grade;

-- Good loan and bad loan status counts
SELECT
    CASE
        WHEN loan_status IN ('Fully Paid', 'Current') THEN 'Good Loan'
        WHEN loan_status = 'Charged Off' THEN 'Bad Loan'
        ELSE 'Other'
    END AS loan_category,
    COUNT(*) AS total_loans
FROM loan_data
GROUP BY loan_category;


-- =========================================================
-- 4. CREATE / UPDATE FINAL SQL VIEWS
-- Total: 15 views (including grade-by-purpose for grade filtering)
-- =========================================================


-- ---------------------------------------------------------
-- 4.1 Overall Loan Portfolio Summary
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_portfolio_summary AS
SELECT
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    ROUND(AVG(loan_amount), 2) AS avg_loan_amount,
    ROUND(AVG(int_rate) * 100, 2) AS avg_interest_rate,
    ROUND(AVG(dti) * 100, 2) AS avg_dti,

    SUM(CASE WHEN loan_status = 'Fully Paid' THEN 1 ELSE 0 END)
        AS fully_paid_loans,

    ROUND(
        SUM(CASE WHEN loan_status = 'Fully Paid' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS fully_paid_percentage,

    SUM(CASE WHEN loan_status = 'Current' THEN 1 ELSE 0 END)
        AS current_loans,

    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,

    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_percentage,

    SUM(CASE
        WHEN loan_status IN ('Fully Paid', 'Current') THEN 1
        ELSE 0
    END) AS good_loan_applications,

    ROUND(
        SUM(CASE
            WHEN loan_status IN ('Fully Paid', 'Current') THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS good_loan_percentage,

    SUM(CASE
        WHEN loan_status IN ('Fully Paid', 'Current') THEN loan_amount
        ELSE 0
    END) AS good_loan_funded_amount,

    SUM(CASE
        WHEN loan_status IN ('Fully Paid', 'Current') THEN total_payment
        ELSE 0
    END) AS good_loan_amount_received,

    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS bad_loan_applications,

    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS bad_loan_percentage,

    SUM(CASE
        WHEN loan_status = 'Charged Off' THEN loan_amount
        ELSE 0
    END) AS bad_loan_funded_amount,

    SUM(CASE
        WHEN loan_status = 'Charged Off' THEN total_payment
        ELSE 0
    END) AS bad_loan_amount_received

FROM loan_data;


-- ---------------------------------------------------------
-- 4.2 Credit Risk by Loan Grade
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_grade AS
SELECT
    grade,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_rate
FROM loan_data
GROUP BY grade;


-- ---------------------------------------------------------
-- 4.3 Credit Risk by Loan Purpose
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_purpose AS
SELECT
    purpose,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_rate
FROM loan_data
GROUP BY purpose;


-- ---------------------------------------------------------
-- 4.3A Loan Purpose Performance by Grade
-- Use this view when the Tableau worksheet needs to filter
-- loan purpose metrics by grade (A-G).
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_grade_purpose AS
SELECT
    grade,
    purpose,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_rate
FROM loan_data
GROUP BY grade, purpose;


-- ---------------------------------------------------------
-- 4.4 Credit Risk by Loan Term
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_term AS
SELECT
    term,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_rate
FROM loan_data
GROUP BY term;


-- ---------------------------------------------------------
-- 4.5 Credit Risk by Loan Amount Group
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_amount AS
SELECT
    CASE
        WHEN loan_amount < 5000 THEN 'Below 5K'
        WHEN loan_amount < 10000 THEN '5K-10K'
        WHEN loan_amount < 15000 THEN '10K-15K'
        WHEN loan_amount < 20000 THEN '15K-20K'
        ELSE '20K+'
    END AS loan_amount_group,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_rate
FROM loan_data
GROUP BY loan_amount_group;


-- ---------------------------------------------------------
-- 4.6 Monthly Loan Trend
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_monthly_trend AS
SELECT
    DATE_FORMAT(issue_date, '%Y-%m') AS issue_month,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received
FROM loan_data
WHERE issue_date IS NOT NULL
GROUP BY DATE_FORMAT(issue_date, '%Y-%m');


-- ---------------------------------------------------------
-- 4.7 State-wise Loan Performance and Credit Risk
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_state_summary AS
SELECT
    address_state AS state,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_percentage
FROM loan_data
GROUP BY address_state;


-- ---------------------------------------------------------
-- 4.8 Financial Summary by Loan Status
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_status_summary AS
SELECT
    loan_status,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    ROUND(AVG(int_rate) * 100, 2) AS avg_interest_rate,
    ROUND(AVG(dti) * 100, 2) AS avg_dti
FROM loan_data
GROUP BY loan_status;


-- ---------------------------------------------------------
-- 4.9 Credit Risk by Debt-to-Income Group
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_dti AS
SELECT
    CASE
        WHEN dti IS NULL THEN 'Unknown'
        WHEN dti < 0.10 THEN 'Below 10%'
        WHEN dti < 0.20 THEN '10% - 20%'
        WHEN dti < 0.30 THEN '20% - 30%'
        ELSE '30%+'
    END AS dti_group,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_percentage
FROM loan_data
GROUP BY dti_group;


-- ---------------------------------------------------------
-- 4.10 Credit Risk by Annual Income
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_income AS
SELECT
    CASE
        WHEN annual_income IS NULL THEN 'Unknown'
        WHEN annual_income < 30000 THEN 'Below 30K'
        WHEN annual_income < 60000 THEN '30K - 60K'
        WHEN annual_income < 100000 THEN '60K - 100K'
        ELSE '100K+'
    END AS income_group,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_percentage
FROM loan_data
GROUP BY income_group;


-- ---------------------------------------------------------
-- 4.11 Credit Risk by Employee Length
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_emp_length AS
SELECT
    COALESCE(NULLIF(TRIM(emp_length), ''), 'Unknown') AS employee_length,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_percentage
FROM loan_data
GROUP BY employee_length;


-- ---------------------------------------------------------
-- 4.12 Loan Performance by Home Ownership
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_risk_by_home_ownership AS
SELECT
    COALESCE(NULLIF(TRIM(home_ownership), ''), 'Unknown') AS home_ownership,
    COUNT(*) AS total_loans,
    SUM(loan_amount) AS total_funded_amount,
    SUM(total_payment) AS total_amount_received,
    SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        AS charged_off_loans,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS charged_off_percentage
FROM loan_data
GROUP BY COALESCE(NULLIF(TRIM(home_ownership), ''), 'Unknown');


-- ---------------------------------------------------------
-- 4.13 MTD vs PMTD Portfolio Summary
-- Latest issue date in the data is the report date.
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_mtd_pmtd_summary AS
WITH reporting_date AS (
    SELECT MAX(issue_date) AS report_date
    FROM loan_data
),
periods AS (
    SELECT
        report_date,
        DATE_SUB(
            report_date,
            INTERVAL (DAYOFMONTH(report_date) - 1) DAY
        ) AS mtd_start,
        DATE_SUB(
            DATE_SUB(report_date, INTERVAL 1 MONTH),
            INTERVAL (
                DAYOFMONTH(DATE_SUB(report_date, INTERVAL 1 MONTH)) - 1
            ) DAY
        ) AS pmtd_start,
        DATE_SUB(report_date, INTERVAL 1 MONTH) AS pmtd_end
    FROM reporting_date
)
SELECT
    p.report_date,

    COUNT(CASE
        WHEN l.issue_date BETWEEN p.mtd_start AND p.report_date
        THEN l.id
    END) AS mtd_loan_applications,

    COUNT(CASE
        WHEN l.issue_date BETWEEN p.pmtd_start AND p.pmtd_end
        THEN l.id
    END) AS pmtd_loan_applications,

    SUM(CASE
        WHEN l.issue_date BETWEEN p.mtd_start AND p.report_date
        THEN l.loan_amount ELSE 0
    END) AS mtd_funded_amount,

    SUM(CASE
        WHEN l.issue_date BETWEEN p.pmtd_start AND p.pmtd_end
        THEN l.loan_amount ELSE 0
    END) AS pmtd_funded_amount,

    SUM(CASE
        WHEN l.issue_date BETWEEN p.mtd_start AND p.report_date
        THEN l.total_payment ELSE 0
    END) AS mtd_amount_received,

    SUM(CASE
        WHEN l.issue_date BETWEEN p.pmtd_start AND p.pmtd_end
        THEN l.total_payment ELSE 0
    END) AS pmtd_amount_received,

    ROUND(AVG(CASE
        WHEN l.issue_date BETWEEN p.mtd_start AND p.report_date
        THEN l.int_rate
    END) * 100, 2) AS mtd_avg_interest_rate,

    ROUND(AVG(CASE
        WHEN l.issue_date BETWEEN p.pmtd_start AND p.pmtd_end
        THEN l.int_rate
    END) * 100, 2) AS pmtd_avg_interest_rate,

    ROUND(AVG(CASE
        WHEN l.issue_date BETWEEN p.mtd_start AND p.report_date
        THEN l.dti
    END) * 100, 2) AS mtd_avg_dti,

    ROUND(AVG(CASE
        WHEN l.issue_date BETWEEN p.pmtd_start AND p.pmtd_end
        THEN l.dti
    END) * 100, 2) AS pmtd_avg_dti

FROM loan_data AS l
CROSS JOIN periods AS p
GROUP BY p.report_date;


-- ---------------------------------------------------------
-- 4.14 MTD Loan Status Summary
-- ---------------------------------------------------------

CREATE OR REPLACE VIEW loan_status_mtd_summary AS
WITH reporting_date AS (
    SELECT MAX(issue_date) AS report_date
    FROM loan_data
),
periods AS (
    SELECT
        report_date,
        DATE_SUB(
            report_date,
            INTERVAL (DAYOFMONTH(report_date) - 1) DAY
        ) AS mtd_start
    FROM reporting_date
)
SELECT
    l.loan_status,
    COUNT(*) AS mtd_total_loans,
    SUM(l.loan_amount) AS mtd_funded_amount,
    SUM(l.total_payment) AS mtd_amount_received
FROM loan_data AS l
CROSS JOIN periods AS p
WHERE l.issue_date BETWEEN p.mtd_start AND p.report_date
GROUP BY l.loan_status;


-- =========================================================
-- 5. FINAL VERIFICATION
-- =========================================================

-- List all 15 analytical views
SHOW FULL TABLES
WHERE Table_type = 'VIEW';

-- Overall portfolio KPIs
SELECT *
FROM loan_portfolio_summary;

-- Monthly loan trend
SELECT *
FROM loan_monthly_trend
ORDER BY issue_month;

-- State-wise performance
SELECT *
FROM loan_state_summary
ORDER BY total_funded_amount DESC;

-- Loan status summary
SELECT *
FROM loan_status_summary;

-- Credit risk by grade
SELECT *
FROM loan_risk_by_grade
ORDER BY charged_off_rate DESC;

-- Credit risk and financial performance by purpose
SELECT *
FROM loan_risk_by_purpose
ORDER BY charged_off_rate DESC;

-- Loan purpose performance by grade (supports grade filtering)
SELECT *
FROM loan_risk_by_grade_purpose
ORDER BY grade, total_funded_amount DESC;

-- Credit risk and financial performance by term
SELECT *
FROM loan_risk_by_term
ORDER BY charged_off_rate DESC;

-- Credit risk by loan amount
SELECT *
FROM loan_risk_by_amount;

-- Credit risk by DTI
SELECT *
FROM loan_risk_by_dti;

-- Credit risk by income
SELECT *
FROM loan_risk_by_income;

-- Credit risk by employee length
SELECT *
FROM loan_risk_by_emp_length;

-- Loan performance by home ownership
SELECT *
FROM loan_risk_by_home_ownership;

-- MTD vs PMTD comparison
SELECT *
FROM loan_mtd_pmtd_summary;

-- MTD loan status summary
SELECT *
FROM loan_status_mtd_summary;


-- =========================================================
-- 6. OPTIONAL RECONCILIATION CHECKS
-- =========================================================

-- Confirm total loans = Good Loans + Bad Loans
SELECT
    total_loans,
    good_loan_applications,
    bad_loan_applications,
    good_loan_applications + bad_loan_applications
        AS good_plus_bad_applications
FROM loan_portfolio_summary;

-- Confirm loan status counts
SELECT
    loan_status,
    COUNT(*) AS total_loans
FROM loan_data
GROUP BY loan_status;
