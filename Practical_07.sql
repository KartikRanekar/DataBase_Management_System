-- ================================================
-- FILE 07: UNIQUE, NOT NULL Constraints
--          & SYSDATE Usage
-- ================================================


-- ------------------------------------------------
-- TABLE 1: students
-- Demonstrates NOT NULL and UNIQUE constraints
-- ------------------------------------------------
CREATE TABLE students (
    student_id    VARCHAR2(6)   PRIMARY KEY,
    roll_no       NUMBER(10)    UNIQUE,               -- No two students can have same roll number
    first_name    VARCHAR2(50)  NOT NULL,              -- Cannot be empty
    last_name     VARCHAR2(50)  NOT NULL,              -- Cannot be empty
    email         VARCHAR2(100) UNIQUE NOT NULL,       -- Must be unique and non-empty
    phone         VARCHAR2(15)  UNIQUE,                -- Phone must be unique
    course        VARCHAR2(50)  NOT NULL,              -- Cannot be empty
    enroll_date   DATE          DEFAULT SYSDATE,       -- Defaults to today's date
    last_updated  DATE          DEFAULT SYSDATE        -- Tracks last update time
);

-- Insert Records into students
INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S001', 101, 'Aarav',    'Sharma',  'aarav.sharma@email.com',    '9876543210', 'Computer Science', SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S002', 102, 'Priya',    'Verma',   'priya.verma@email.com',     '9823456781', 'Mathematics',      SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S003', 103, 'Rohit',    'Mehta',   'rohit.mehta@email.com',     '9845671230', 'Physics',          SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S004', 104, 'Sneha',    'Patil',   'sneha.patil@email.com',     '9812345678', 'Computer Science', SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S005', 105, 'Karan',    'Joshi',   'karan.joshi@email.com',     '9867452310', 'Chemistry',        SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S006', 106, 'Neha',     'Singh',   'neha.singh@email.com',      '9890123456', 'Mathematics',      SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S007', 107, 'Vikas',    'Gupta',   'vikas.gupta@email.com',     '9834561230', 'Physics',          SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S008', 108, 'Anjali',   'Rao',     'anjali.rao@email.com',      '9856781234', 'Computer Science', SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S009', 109, 'Siddharth','Kumar',   'siddharth.kumar@email.com', '9801234567', 'Chemistry',        SYSDATE);

INSERT INTO students (student_id, roll_no, first_name, last_name, email, phone, course, enroll_date)
VALUES ('S010', 110, 'Pooja',    'Nair',    'pooja.nair@email.com',      '9878901234', 'Mathematics',      SYSDATE);


-- ------------------------------------------------
-- TABLE 2: employees
-- Demonstrates NOT NULL, UNIQUE and SYSDATE
-- ------------------------------------------------
CREATE TABLE employees (
    emp_id        VARCHAR2(6)   PRIMARY KEY,
    emp_code      VARCHAR2(10)  UNIQUE NOT NULL,       -- Unique employee code, mandatory
    first_name    VARCHAR2(50)  NOT NULL,              -- Cannot be empty
    last_name     VARCHAR2(50)  NOT NULL,              -- Cannot be empty
    email         VARCHAR2(100) UNIQUE NOT NULL,       -- Unique and mandatory
    phone         VARCHAR2(15)  UNIQUE NOT NULL,       -- Unique and mandatory
    department    VARCHAR2(50)  NOT NULL,              -- Cannot be empty
    salary        NUMBER        NOT NULL,              -- Cannot be empty
    hire_date     DATE          DEFAULT SYSDATE,       -- Defaults to today's date
    last_login    DATE          DEFAULT SYSDATE        -- Updated on each login
);

-- Insert Records into employees
INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E001', 'EMP1001', 'Alice',   'Johnson', 'alice.johnson@corp.com',  '9011234567', 'Engineering', 72000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E002', 'EMP1002', 'Bob',     'Smith',   'bob.smith@corp.com',      '9022345678', 'Marketing',   65000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E003', 'EMP1003', 'Carol',   'White',   'carol.white@corp.com',    '9033456789', 'Finance',     58000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E004', 'EMP1004', 'David',   'Brown',   'david.brown@corp.com',    '9044567890', 'Engineering', 85000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E005', 'EMP1005', 'Eva',     'Davis',   'eva.davis@corp.com',      '9055678901', 'HR',          48000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E006', 'EMP1006', 'Frank',   'Miller',  'frank.miller@corp.com',   '9066789012', 'Operations',  91000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E007', 'EMP1007', 'Grace',   'Wilson',  'grace.wilson@corp.com',   '9077890123', 'Marketing',   43000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E008', 'EMP1008', 'Henry',   'Moore',   'henry.moore@corp.com',    '9088901234', 'Finance',     77000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E009', 'EMP1009', 'Isla',    'Taylor',  'isla.taylor@corp.com',    '9099012345', 'Engineering', 62000, SYSDATE);

INSERT INTO employees (emp_id, emp_code, first_name, last_name, email, phone, department, salary, hire_date)
VALUES ('E010', 'EMP1010', 'Jack',    'Anderson','jack.anderson@corp.com',  '9010123456', 'HR',          70000, SYSDATE);


-- ================================================
-- SELECT QUERIES
-- ================================================

-- Query 1: View all students with their enroll date
SELECT student_id, roll_no, first_name, last_name, course, enroll_date
FROM students;

-- Query 2: View all employees with hire date
SELECT emp_id, emp_code, first_name, last_name, department, salary, hire_date
FROM employees;

-- Query 3: Students enrolled today using SYSDATE
SELECT student_id, first_name, last_name, course, enroll_date
FROM students
WHERE enroll_date = SYSDATE;

-- Query 4: Employees hired today using SYSDATE
SELECT emp_id, emp_code, first_name, last_name, department, hire_date
FROM employees
WHERE hire_date = SYSDATE;

-- Query 5: Display current system date
SELECT SYSDATE FROM dual;

-- Query 6: Show how many days since each employee was hired
SELECT emp_id, first_name, last_name,
       hire_date,
       ROUND(SYSDATE - hire_date) AS days_since_hired
FROM employees;

-- Query 7: Show how many days until 1 year from hire date
SELECT emp_id, first_name, last_name,
       hire_date,
       ADD_MONTHS(hire_date, 12) AS one_year_anniversary
FROM employees;

-- Query 8: Students whose email is NOT NULL (all, since constraint enforces it)
SELECT student_id, first_name, last_name, email
FROM students
WHERE email IS NOT NULL;

-- Query 9: Employees with UNIQUE emp_code (verify no duplicates)
SELECT emp_code, COUNT(emp_code) AS code_count
FROM employees
GROUP BY emp_code
HAVING COUNT(emp_code) = 1;

-- Query 10: View last updated/login time vs SYSDATE
SELECT emp_id, first_name, last_name,
       last_login,
       SYSDATE AS current_time
FROM employees;


-- ================================================
-- UPDATE USING SYSDATE
-- ================================================

-- Update last_login to current date and time for a specific employee
UPDATE employees
SET last_login = SYSDATE
WHERE emp_id = 'E003';

-- Update last_updated for all students to current date
UPDATE students
SET last_updated = SYSDATE;
