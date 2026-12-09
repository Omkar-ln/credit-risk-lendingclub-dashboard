-- =====================================================
-- File: 02_data_quality.sql
-- Project: LendingClub credit risk
-- Step 3: Data quality checks (run on table loans)
-- =====================================================
USE lending_club;

-- 3.1 Row count and blanks per column
SELECT 
    COUNT(*) AS total_rows,
    SUM(emp_length IS NULL) AS null_emp_length,
    SUM(dti IS NULL) AS null_dti,
    SUM(annual_inc IS NULL) AS null_income
FROM
    loans;

-- 3.2 Duplicate rows (all 15 columns identical)
SELECT 
    COUNT(*) AS duplicate_groups,
    COALESCE(SUM(cnt - 1), 0) AS extra_rows
FROM
    (SELECT 
        COUNT(*) AS cnt
    FROM
        loans
    GROUP BY loan_amnt , term , int_rate , grade , sub_grade , purpose , loan_status , annual_inc , home_ownership , emp_length , dti , addr_state , issue_d , installment , verification_status
    HAVING COUNT(*) > 1) t;

-- 3.3a Outliers: min and max of numeric columns
SELECT 
    MIN(annual_inc) AS min_inc,
    MAX(annual_inc) AS max_inc,
    MIN(dti) AS min_dti,
    MAX(dti) AS max_dti,
    MIN(loan_amnt) AS min_loan,
    MAX(loan_amnt) AS max_loan,
    MIN(int_rate) AS min_rate,
    MAX(int_rate) AS max_rate
FROM
    loans;

-- 3.3b Outliers: income (zero, over 500K, over 1M)
SELECT 
    SUM(annual_inc = 0) AS zero_income,
    SUM(annual_inc > 500000) AS over_500k,
    SUM(annual_inc > 1000000) AS over_1m
FROM
    loans;

-- 3.3c Outliers: dti (negative, above 100)
SELECT 
    SUM(dti < 0) AS negative_dti,
    SUM(dti > 100) AS dti_over_100,
    MIN(dti) AS min_dti,
    MAX(dti) AS max_dti
FROM
    loans;

-- 3.4a Category check: loan_status
SELECT 
    loan_status, COUNT(*) AS n
FROM
    loans
GROUP BY loan_status;

-- 3.4b Category check: grade with default rate
SELECT 
    grade,
    COUNT(*) AS n,
    ROUND(100 * SUM(loan_status IN ('Charged Off' , 'Default')) / COUNT(*),
            1) AS default_pct
FROM
    loans
GROUP BY grade
ORDER BY grade;

-- 3.4c Category check: home_ownership (ANY, NONE, OTHER are tiny)
SELECT 
    home_ownership, COUNT(*) AS n
FROM
    loans
GROUP BY home_ownership;

-- 3.4d Category check: term (leading space)
SELECT 
    term, COUNT(*) AS n, LENGTH(term) AS len
FROM
    loans
GROUP BY term;

-- 3.4e Category check: emp_length (text labels, blanks)
SELECT 
    emp_length, COUNT(*) AS n
FROM
    loans
GROUP BY emp_length;

-- 3.4f Category check: purpose
SELECT 
    purpose, COUNT(*) AS n
FROM
    loans
GROUP BY purpose
ORDER BY n DESC;

-- 3.4g Category check: verification_status
SELECT 
    verification_status, COUNT(*) AS n
FROM
    loans
GROUP BY verification_status;