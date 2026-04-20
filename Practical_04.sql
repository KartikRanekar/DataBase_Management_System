-- ================================================
-- FILE 04: LIKE, BETWEEN, IN, Subqueries,
--          SUBSTR & Mixed Condition Queries
-- ================================================


-- ------------------------------------------------
-- TABLE 1: department1
-- ------------------------------------------------
CREATE TABLE department1 (
    deptno     INT PRIMARY KEY,
    dept_name  VARCHAR(50) NOT NULL,
    location   VARCHAR(50)
);

-- Insert Records into department1
INSERT INTO department1 (deptno, dept_name, location)
VALUES
    (10, 'Accounting', 'New York'),
    (20, 'Research',   'Dallas'),
    (30, 'Sales',      'Chicago'),
    (40, 'Operations', 'Boston'),
    (50, 'HR',         'Houston');


-- ------------------------------------------------
-- TABLE 2: emp
-- ------------------------------------------------
CREATE TABLE emp (
    emp_no      INT PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    job         VARCHAR(50),
    salary      DECIMAL(10, 2),
    deptno      INT,
    FOREIGN KEY (deptno) REFERENCES department1(deptno)
);

-- Insert Records into emp
INSERT INTO emp (emp_no, first_name, last_name, job, salary, deptno)
VALUES
    (1,  'Alice',   'Johnson',  'Clerk',    3200.00, 10),
    (2,  'Bob',     'Smith',    'Manager',  7500.00, 20),
    (3,  'Aaron',   'White',    'Analyst',  5500.00, 20),
    (4,  'David',   'Brown',    'Salesman', 4200.00, 30),
    (5,  'Eva',     'Davis',    'Clerk',    2800.00, 10),
    (6,  'Frank',   'Miller',   'Manager',  8000.00, 30),
    (7,  'Grace',   'Wilson',   'Salesman', 3800.00, 30),
    (8,  'Henry',   'Moore',    'Analyst',  6000.00, 20),
    (9,  'Amelia',  'Taylor',   'Clerk',    3500.00, 10),
    (10, 'James',   'Anderson', 'Clerk',    3000.00, 10),
    (11, 'Scott',   'Thomas',   'Analyst',  4500.00, 20),
    (12, 'Aoran',   'Clark',    'Salesman', 3900.00, 30),
    (13, 'Leo',     'Harris',   'Manager',  7200.00, 40),
    (14, 'Mona',    'Lewis',    'Clerk',    5200.00, 40),
    (15, 'Nina',    'Walker',   'Analyst',  4800.00, 20);


-- ================================================
-- SELECT QUERIES
-- ================================================

-- Query 1: Employees whose first name starts with 'A'
SELECT first_name
FROM emp
WHERE first_name LIKE 'A%';

-- Query 2: Employees whose first name contains 'a'
SELECT first_name
FROM emp
WHERE first_name LIKE '%a%';

-- Query 3: Employees with salary between 3800 and 6000
SELECT *
FROM emp
WHERE salary BETWEEN 3800 AND 6000;

-- Query 4: Employees whose first name starts with 'A'
--          and has at least 3 characters
SELECT first_name, last_name
FROM emp
WHERE first_name LIKE 'A%'
AND LENGTH(first_name) >= 3;

-- Query 5: Departments located in Dallas, New York or Chicago
SELECT *
FROM department1
WHERE location IN ('Dallas', 'New York', 'Chicago');

-- Query 6: Employees with specific jobs and salary above 3000
SELECT first_name, last_name, job, salary
FROM emp
WHERE job IN ('Clerk', 'Salesman', 'Analyst')
AND salary > 3000;

-- Query 7: Employees who are NOT Managers
SELECT first_name, last_name
FROM emp
WHERE job <> 'Manager';

-- Query 8: Clerks earning more than James or Scott
SELECT first_name, last_name, salary
FROM emp
WHERE job = 'Clerk'
AND (
    salary > (SELECT salary FROM emp WHERE first_name = 'James')
    OR salary > (SELECT salary FROM emp WHERE first_name = 'Scott')
);

-- Query 9: Clerk with the highest salary
SELECT emp_no, first_name, last_name
FROM emp
WHERE job = 'Clerk'
AND salary = (SELECT MAX(salary) FROM emp WHERE job = 'Clerk');

-- Query 10: Employee with the highest salary in each department
SELECT first_name, last_name, deptno, salary
FROM emp e1
WHERE salary = (
    SELECT MAX(salary)
    FROM emp e2
    WHERE e2.deptno = e1.deptno
);

-- Query 11: Employees where the 3rd character of first name is 'o'
SELECT first_name, last_name
FROM emp
WHERE SUBSTR(first_name, 3, 1) = 'o';

-- Query 12: Employees with salary between 3000 and 60000
SELECT *
FROM emp
WHERE salary BETWEEN 3000 AND 60000;

-- Query 13: Employees whose first name starts with 'A'
--           and has at least 3 characters (alternate)
SELECT first_name, last_name
FROM emp
WHERE first_name LIKE 'A%'
AND LENGTH(first_name) >= 3;

-- Query 14: Departments in Dallas, New York or Chicago (alternate)
SELECT *
FROM department1
WHERE location IN ('Dallas', 'New York', 'Chicago');

-- Query 15: Employees with specific jobs and salary above 3000 (alternate)
SELECT first_name, last_name, job, salary
FROM emp
WHERE job IN ('Clerk', 'Salesman', 'Analyst')
AND salary > 3000;
