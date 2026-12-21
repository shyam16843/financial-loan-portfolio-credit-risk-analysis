# Financial Loan Portfolio & Credit Risk Analysis

## 1. Project Overview

The Financial Loan Portfolio & Credit Risk Analysis project focuses on analysing loan portfolio performance, understanding borrower risk patterns, and evaluating lending outcomes using SQL and Tableau.

The project uses MySQL for data exploration, data quality checks, analytical queries, and the creation of reusable SQL views. The results from these views are exported as CSV files and used in Tableau to develop interactive dashboards.

The analysis provides insights into loan distribution, funded amounts, received payments, loan status, credit risk, and geographic performance.

## 2. Business Objectives

The primary objectives of this project are:

- Analyse overall loan portfolio performance.
- Evaluate good loan and bad loan distribution.
- Identify credit risk patterns across loan grades and purposes.
- Analyse loan performance based on borrower characteristics.
- Understand loan distribution and performance across states.
- Track monthly loan application and funding trends.
- Compare Month-to-Date (MTD) and Previous Month-to-Date (PMTD) performance.
- Develop interactive Tableau dashboards to communicate key findings.

## 3. Dataset Description

The project uses financial loan data containing information about loan applications, borrowers, funded amounts, repayment amounts, interest rates, and loan statuses.

Dataset files:

- `financial_loan.csv`
- `financial_loan_data_excel.xlsx`

The dataset is analysed using MySQL, and the resulting analytical summaries are exported into CSV files for Tableau visualisation.

## 4. Tools & Technologies

| Category | Tools |
|---|---|
| Database | MySQL 8.0+ |
| Data Analysis | SQL |
| Data Visualisation | Tableau |
| Data Storage & Exchange | CSV, Excel |
| Development Environment | MySQL Workbench, Tableau |

## 5. SQL Analysis

MySQL was used to perform data quality checks, exploratory data analysis, and financial loan portfolio analysis.

### Data Quality Checks

- Duplicate loan ID verification.
- Missing and zero-value checks for important borrower attributes.
- Data type verification.
- Date column validation.
- Identification of missing values.

### Exploratory Data Analysis

- Loan status distribution.
- Loan grade distribution.
- Average interest rate across loan grades.
- Good loan and bad loan analysis.
- Loan application and portfolio performance analysis.

### SQL Concepts Used

- SELECT, WHERE, GROUP BY, HAVING and ORDER BY.
- Aggregate functions: COUNT, SUM and AVG.
- Conditional logic using CASE.
- Subqueries and Common Table Expressions (CTEs).
- Conditional aggregation.
- CREATE DATABASE and CREATE OR REPLACE VIEW.
- Date functions and date-based comparisons.
- NULL handling using COALESCE and NULLIF.
- Data formatting and percentage calculations.

### Analytical SQL Views

A total of 15 reusable SQL views were created.

| No. | SQL View | Analysis |
|---|---|---|
| 1 | `loan_portfolio_summary` | Overall loan portfolio KPIs |
| 2 | `loan_risk_by_grade` | Credit risk across loan grades |
| 3 | `loan_risk_by_purpose` | Risk across loan purposes |
| 4 | `loan_risk_by_grade_purpose` | Risk by grade and purpose |
| 5 | `loan_risk_by_term` | Risk across loan terms |
| 6 | `loan_risk_by_amount` | Risk across loan amount ranges |
| 7 | `loan_monthly_trend` | Monthly loan trends |
| 8 | `loan_state_summary` | State-wise loan performance |
| 9 | `loan_status_summary` | Loan status distribution |
| 10 | `loan_risk_by_dti` | Risk across DTI ranges |
| 11 | `loan_risk_by_income` | Risk across annual income ranges |
| 12 | `loan_risk_by_emp_length` | Risk across employment length |
| 13 | `loan_risk_by_home_ownership` | Risk by home ownership |
| 14 | `loan_mtd_pmtd_summary` | MTD and PMTD KPI comparison |
| 15 | `loan_status_mtd_summary` | MTD and PMTD loan status comparison |

## 6. Tableau Dashboard Overview

Four interactive dashboards were developed using the CSV files exported from the SQL analytical views.

### Dashboard 1: Loan Portfolio Overview

Provides an overview of the overall financial loan portfolio through key performance indicators and loan distribution analysis.

Key areas:
- Total loan applications.
- Total funded amount.
- Total amount received.
- Average loan amount.
- Average interest rate.
- Average debt-to-income ratio.
- Good loan and bad loan distribution.
- Monthly loan application trends.

### Dashboard 2: Loan Risk Analysis

Examines loan performance and credit risk across different borrower and loan characteristics.

Key areas:
- Loan risk by grade.
- Loan purpose analysis.
- Loan term analysis.
- Risk by loan amount.
- Risk by DTI range.
- Risk by annual income.
- Risk by employment length.
- Risk by home ownership.

### Dashboard 3: Geographic & Loan Performance

Focuses on the geographic distribution of loans and their financial performance.

Key areas:
- State-wise loan distribution.
- Funded amount across states.
- Geographic loan performance.
- Charged-off loan rates by state.
- Funded amount versus amount received.
- Loan status analysis.

### Dashboard 4: MTD vs PMTD Analysis

Compares Month-to-Date and Previous Month-to-Date performance to understand changes in loan applications and financial indicators.

Key areas:
- Loan application comparison.
- Total funded amount comparison.
- Total amount received comparison.
- Average interest rate comparison.
- Average DTI comparison.
- Loan status comparison.

## 7. Key Business Insights

The analysis is designed to evaluate:

- Overall loan portfolio performance and lending activity.
- The distribution of good loans and charged-off loans.
- Credit risk patterns across loan grades, purposes and terms.
- Relationships between borrower characteristics and loan outcomes.
- Geographic differences in loan funding and charged-off rates.
- Changes in loan applications and financial performance across reporting periods.

The final business conclusions should be interpreted using the actual results from the SQL views and Tableau dashboards. Charged-off rates are descriptive indicators and do not establish that a particular borrower characteristic caused a loan default.

## 8. Dashboard Screenshots

### 1. Loan Portfolio Overview

![Loan Portfolio Overview](Dashboard_Screenshots/01_Loan_Portfolio_Overview.png)

### 2. Loan Risk Analysis

![Loan Risk Analysis](Dashboard_Screenshots/02_Loan_Risk_Analysis.png)

### 3. Geographic & Loan Performance

![Geographic and Loan Performance](Dashboard_Screenshots/03_Geographic_Loan_Performance.png)

### 4. MTD vs PMTD Analysis

![MTD vs PMTD Analysis](Dashboard_Screenshots/04_MTD_vs_PMTD_Analysis.png)

## 9. Project Structure

```text
financial-loan-portfolio-credit-risk-analysis/
│
├── Dataset/
│   ├── financial_loan.csv
│   └── financial_loan_data_excel.xlsx
│
├── SQL/
│   └── project.sql
│
├── Tableau/
│   └── Financial Loan Portfolio and Credit Risk Analysis.twbx
│
├── Summary_Data/
│   ├── loan_monthly_summary.csv
│   ├── loan_mtd_pmtd_summary.csv
│   ├── loan_portfolio_summary.csv
│   ├── loan_risk_by_amount.csv
│   ├── loan_risk_by_dti.csv
│   ├── loan_risk_by_emp_length.csv
│   ├── loan_risk_by_grade.csv
│   ├── loan_risk_by_grade_purpose.csv
│   ├── loan_risk_by_home_ownership.csv
│   ├── loan_risk_by_income.csv
│   ├── loan_risk_by_purpose.csv
│   ├── loan_risk_by_term.csv
│   ├── loan_state_summary.csv
│   ├── loan_status_mtd_summary.csv
│   └── loan_status_summary.csv
│
├── Dashboard_Screenshots/
│   ├── 01_Loan_Portfolio_Overview.png
│   ├── 02_Loan_Risk_Analysis.png
│   ├── 03_Geographic_Loan_Performance.png
│   └── 04_MTD_vs_PMTD_Analysis.png
│
└── README.md
```

## 10. How to Explore the Project

### Step 1: Dataset Setup

- Download the dataset files from the `Dataset` folder.
- Import the financial loan dataset into MySQL.
- Ensure the analysis table is available as `loan_data`.

### Step 2: SQL Analysis

- Open `SQL/project.sql` in MySQL Workbench.
- Select the `financial_loan_analysis` database.
- Execute the script after preparing the required `loan_data` table.
- Review the data quality checks and exploratory queries.
- Execute the analytical SQL views.
- Export the view results into the corresponding CSV files.

### Step 3: Tableau Dashboards

- Open the packaged Tableau workbook from the `Tableau` folder.
- If prompted, verify the data connections and file paths.
- Use the CSV files in `Summary_Data` if the data sources need to be reconnected.
- Explore the four interactive dashboards.

## 11. Author

**Ghanashyam T V**

- LinkedIn: https://linkedin.com/in/ghanashyam-tv
- GitHub: https://github.com/shyam16843

---

This project demonstrates practical experience in SQL-based data analysis, financial data exploration, credit risk analysis, KPI development, and interactive dashboard creation using Tableau.
