DROP DATABASE IF EXISTS lending_club;
CREATE DATABASE lending_club;
USE lending_club;

CREATE TABLE loans (
    loan_amnt            INT,
    term                 VARCHAR(15),
    int_rate             DECIMAL(5,2),
    grade                CHAR(1),
    sub_grade            CHAR(2),
    purpose              VARCHAR(30),
    loan_status          VARCHAR(20),
    annual_inc           DECIMAL(12,2),
    home_ownership       VARCHAR(10),
    emp_length           VARCHAR(15),
    dti                  DECIMAL(7,2),
    addr_state           CHAR(2),
    issue_d              VARCHAR(10),
    installment          DECIMAL(8,2),
    verification_status  VARCHAR(20)
);
 

SELECT COUNT(*) AS rows_now FROM loans;

SHOW VARIABLES LIKE 'local_infile';


LOAD DATA LOCAL INFILE 'C:/Users/omkar/Documents/lending_raw/lending_club_sample.csv'
INTO TABLE loans
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(loan_amnt, term, int_rate, grade, sub_grade, purpose, loan_status,
 annual_inc, home_ownership, @emp_len, @dti, addr_state, issue_d,
 installment, verification_status)
SET emp_length = NULLIF(TRIM(@emp_len), ''),
    dti        = NULLIF(TRIM(@dti), '');
    
SELECT COUNT(*) AS total_rows,
       SUM(emp_length IS NULL) AS null_emp_length,
       SUM(dti IS NULL) AS null_dti
FROM loans;