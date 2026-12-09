-- =====================================================
-- File: 03_loans_clean_view.sql
-- Step 4: Create the clean view (raw table loans is not changed)
-- =====================================================
USE lending_club;

CREATE OR REPLACE VIEW loans_clean AS
SELECT
    loan_amnt,
    -- 4.6 Clean labels
    TRIM(term) AS term,
    CAST(SUBSTRING_INDEX(TRIM(term), ' ', 1) AS UNSIGNED) AS term_months,
    int_rate,
    grade,
    sub_grade,
    purpose,
    loan_status,
    -- 4.1 Default flag
    CASE WHEN loan_status IN ('Charged Off', 'Default') THEN 1 ELSE 0 END AS is_default,
    annual_inc,
    -- 4.4 Income band
    CASE WHEN annual_inc < 40000  THEN '1. Under 40K'
         WHEN annual_inc < 60000  THEN '2. 40K-60K'
         WHEN annual_inc < 80000  THEN '3. 60K-80K'
         WHEN annual_inc < 100000 THEN '4. 80K-100K'
         WHEN annual_inc < 150000 THEN '5. 100K-150K'
         ELSE '6. 150K+' END AS income_band,
    CASE WHEN home_ownership IN ('ANY', 'NONE') THEN 'OTHER'
         ELSE home_ownership END AS home_ownership,
    -- 4.6 and 4.7 Employment length
    COALESCE(emp_length, 'Unknown') AS emp_length,
    CASE WHEN emp_length IS NULL THEN NULL
         WHEN emp_length = '< 1 year' THEN 0
         WHEN emp_length = '10+ years' THEN 10
         ELSE CAST(SUBSTRING_INDEX(emp_length, ' ', 1) AS UNSIGNED) END AS emp_length_years,
    dti,
    -- 4.5 DTI band
    CASE WHEN dti < 10 THEN '1. Under 10'
         WHEN dti < 20 THEN '2. 10-20'
         WHEN dti < 30 THEN '3. 20-30'
         ELSE '4. 30+' END AS dti_band,
    addr_state,
    -- 4.2 and 4.3 Real date and year
    STR_TO_DATE(CONCAT('01-', issue_d), '%d-%b-%Y') AS issue_date,
    YEAR(STR_TO_DATE(CONCAT('01-', issue_d), '%d-%b-%Y')) AS issue_year,
    installment,
    verification_status
FROM loans
-- 4.8 Exclusion rules (this also removes blank dti)
WHERE annual_inc > 0
  AND dti BETWEEN 0 AND 100;
  
  
SELECT COUNT(*) AS total_rows,
       SUM(is_default) AS defaults,
       ROUND(100 * AVG(is_default), 1) AS default_pct,
       MIN(issue_date) AS first_date,
       MAX(issue_date) AS last_date,
       SUM(issue_date IS NULL) AS bad_dates
FROM loans_clean;