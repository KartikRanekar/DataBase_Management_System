-- ================================================
-- FILE 05: String Functions, Numeric Functions,
--          Date Functions, Conversion Functions
--          & Aggregate Functions on Emp3
-- ================================================


-- ------------------------------------------------
-- DUAL TABLE QUERIES
-- ------------------------------------------------

SELECT * FROM dual;


-- ================================================
-- STRING FUNCTIONS
-- ================================================

-- INITCAP: Capitalizes first letter of each word
SELECT INITCAP('abcedfg') FROM dual;
SELECT INITCAP('database management system') FROM dual;

-- UPPER: Converts string to uppercase
SELECT UPPER('System is running SQL!') FROM dual;

-- LOWER: Converts string to lowercase
SELECT LOWER('ORACLE DATABASE') FROM dual;

-- LENGTH: Returns length of string
SELECT LENGTH('SQLplus') FROM dual;

-- SUBSTR: Extracts substring (start_pos, length)
SELECT SUBSTR('Nagpur', 3, 4) FROM dual;

-- INSTR: Returns position of first occurrence of character
SELECT INSTR('Maharashtra', 'a') FROM dual;

-- CONCAT: Joins two strings together
SELECT CONCAT('SQL', 'PLUS') FROM dual;
SELECT CONCAT('SQL', 'Database') FROM dual;

-- TRIM: Removes specified character from both sides
SELECT TRIM('*' FROM '*****abscgdjd***') FROM dual;

-- RTRIM: Removes specified character from right side
SELECT RTRIM('*****abcdefghijk****', '*') FROM dual;

-- LTRIM: Removes specified character from left side
SELECT LTRIM('*****abcdefghijk****', '*') FROM dual;


-- ================================================
-- NUMERIC FUNCTIONS
-- ================================================

-- ROUND: Rounds a number to given decimal places
SELECT ROUND(12345, 2) FROM dual;
SELECT ROUND(12345.67890, 2) FROM dual;

-- MOD: Returns remainder of division
SELECT MOD(9, 2) FROM dual;
SELECT MOD(9, 2) "mod" FROM dual;
SELECT MOD(2345, 2) FROM dual;
SELECT MOD(2345, 4) FROM dual;
SELECT MOD(2345232, 9) FROM dual;

-- EXP: Returns e raised to the power of n
SELECT EXP(9) FROM dual;

-- FLOOR: Returns largest integer less than or equal to n
SELECT FLOOR(320.345) FROM dual;

-- CEIL: Returns smallest integer greater than or equal to n
SELECT CEIL(320.345) FROM dual;
SELECT CEIL(1000.92735330) FROM dual;

-- SQRT: Returns square root of n
SELECT SQRT(1123454) FROM dual;

-- ABS: Returns absolute value of n
SELECT ABS(235362) FROM dual;
SELECT ABS(235362.28191) FROM dual;


-- ================================================
-- DATE FUNCTIONS
-- ================================================

-- SYSDATE: Returns current system date
SELECT SYSDATE FROM dual;

-- ADD_MONTHS: Adds specified months to a date
SELECT ADD_MONTHS(SYSDATE, 53) FROM dual;

-- NEXT_DAY: Returns date of next specified weekday
SELECT NEXT_DAY(SYSDATE, 'THURSDAY') FROM dual;
SELECT NEXT_DAY(SYSDATE, 'FRIDAY') FROM dual;
SELECT NEXT_DAY('12-FEB-2026', 2) FROM dual;
SELECT NEXT_DAY('12-FEB-30', 'FRIDAY') FROM dual;

-- MONTHS_BETWEEN: Returns number of months between two dates
SELECT MONTHS_BETWEEN('11-FEB-2026', '11-FEB-2045') FROM dual;
SELECT MONTHS_BETWEEN('11-FEB-2045', '11-FEB-2026') FROM dual;

-- LAST_DAY: Returns last day of the month
SELECT LAST_DAY(SYSDATE) FROM dual;
SELECT LAST_DAY('12-FEB-2043') FROM dual;


-- ================================================
-- CONVERSION FUNCTIONS
-- ================================================

-- TO_NUMBER: Converts string to number
SELECT TO_NUMBER('1234562') FROM dual;

-- TO_CHAR: Converts value to character string
SELECT TO_CHAR('DATASCIENCE') FROM dual;


-- ================================================
-- TABLE: Emp3
-- ================================================

CREATE TABLE Emp3 (
    e_id       VARCHAR2(5),
    name       VARCHAR2(100),
    dept_id    VARCHAR(5),
    dept_name  VARCHAR2(20),
    job        VARCHAR2(20),
    salary     NUMBER,
    D_O_J      DATE
);

-- Insert Records into Emp3
INSERT INTO Emp3 (e_id, name, dept_id, dept_name, job, salary, D_O_J)
VALUES
    ('E001', 'Alice Johnson',  'D01', 'Research',  'Data Analyst',  72000, TO_DATE('15-JAN-2020', 'DD-MON-YYYY')),
    ('E002', 'Bob Smith',      'D02', 'Marketing',  'Manager',       85000, TO_DATE('10-MAR-2018', 'DD-MON-YYYY')),
    ('E003', 'Carol White',    'D03', 'Sales',      'Salesman',      48000, TO_DATE('22-JUN-2019', 'DD-MON-YYYY')),
    ('E004', 'David Brown',    'D01', 'Research',   'Data Analyst',  91000, TO_DATE('05-SEP-2017', 'DD-MON-YYYY')),
    ('E005', 'Eva Davis',      'D02', 'Marketing',  'Clerk',         43000, TO_DATE('18-NOV-2021', 'DD-MON-YYYY')),
    ('E006', 'Frank Miller',   'D03', 'Sales',      'Salesman',      52000, TO_DATE('30-APR-2016', 'DD-MON-YYYY')),
    ('E007', 'Grace Wilson',   'D01', 'Research',   'Analyst',       67000, TO_DATE('12-JUL-2022', 'DD-MON-YYYY')),
    ('E008', 'Henry Moore',    'D02', 'Marketing',  'Clerk',         39000, TO_DATE('25-FEB-2020', 'DD-MON-YYYY')),
    ('E009', 'Isla Taylor',    'D03', 'Sales',      'Manager',       95000, TO_DATE('08-OCT-2015', 'DD-MON-YYYY')),
    ('E010', 'Jack Anderson',  'D01', 'Research',   'Data Analyst',  78000, TO_DATE('14-DEC-2023', 'DD-MON-YYYY'));

SELECT * FROM Emp3;


-- ================================================
-- AGGREGATE FUNCTIONS
-- ================================================

-- COUNT queries
SELECT COUNT(salary) FROM Emp3;
SELECT DISTINCT COUNT(salary) FROM Emp3;
SELECT COUNT(e_id) FROM Emp3;
SELECT COUNT(DISTINCT salary) FROM Emp3;
SELECT COUNT(DISTINCT job) FROM Emp3;
SELECT COUNT(DISTINCT dept_name) FROM Emp3;
SELECT COUNT(DISTINCT D_O_J) FROM Emp3;

-- SUM, MIN, MAX, AVG
SELECT SUM(salary) FROM Emp3;
SELECT MIN(salary) FROM Emp3;
SELECT MAX(salary) FROM Emp3;
SELECT AVG(salary) FROM Emp3;

-- WHERE clause with aggregate functions
SELECT MAX(salary) FROM Emp3 WHERE dept_name = 'Research';
SELECT AVG(salary) FROM Emp3 WHERE job = 'Data Analyst';
SELECT MIN(salary) FROM Emp3 WHERE dept_name = 'Marketing';


-- ================================================
-- GROUP BY & HAVING CLAUSES
-- ================================================

-- MAX salary per department
SELECT MAX(salary), dept_id FROM Emp3 GROUP BY dept_id;

-- MIN salary per department
SELECT MIN(salary), dept_id FROM Emp3 GROUP BY dept_id;

-- AVG salary per department
SELECT AVG(salary), dept_id FROM Emp3 GROUP BY dept_id;

-- AVG salary for specific departments using HAVING
SELECT AVG(salary), dept_id FROM Emp3 GROUP BY dept_id HAVING dept_id = 'D01';
SELECT AVG(salary), dept_id FROM Emp3 GROUP BY dept_id HAVING dept_id = 'D03';

-- MAX salary for specific department using HAVING
SELECT MAX(salary), dept_id FROM Emp3 GROUP BY dept_id HAVING dept_id = 'D03';

-- MIN D_O_J grouped by dept_id
SELECT MIN(D_O_J), dept_id FROM Emp3 GROUP BY dept_id HAVING dept_id = 'D02';
SELECT MIN(D_O_J) FROM Emp3 GROUP BY dept_id;
SELECT dept_id, MIN(D_O_J) FROM Emp3 GROUP BY dept_id;

-- MIN salary grouped by dept_name using HAVING
SELECT MIN(salary) FROM Emp3 GROUP BY dept_name HAVING dept_name = 'Marketing';

-- MAX salary grouped by dept_name using HAVING
SELECT MAX(salary) FROM Emp3 GROUP BY dept_name HAVING dept_name = 'Research';

-- AVG salary grouped by job using HAVING
SELECT AVG(salary) FROM Emp3 GROUP BY job HAVING job = 'Data Analyst';
