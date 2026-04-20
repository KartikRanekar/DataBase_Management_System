-- ================================================
-- FILE 01: Basic Table Creation, Insertion & Select
-- ================================================

-- Create Table
CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    department  VARCHAR(50),
    salary      DECIMAL(10, 2),
    age         INT,
    hire_date   DATE
);

-- Insert Records
INSERT INTO employees (emp_id, first_name, last_name, department, salary, age, hire_date)
VALUES
    (1,  'Alice',   'Johnson',  'HR',          55000.00, 30, '2018-03-15'),
    (2,  'Bob',     'Smith',    'Engineering', 72000.00, 45, '2015-07-22'),
    (3,  'Carol',   'White',    'Marketing',   48000.00, 27, '2020-01-10'),
    (4,  'David',   'Brown',    'Engineering', 85000.00, 38, '2012-11-05'),
    (5,  'Eva',     'Davis',    'HR',          52000.00, 25, '2021-06-01'),
    (6,  'Frank',   'Miller',   'Finance',     61000.00, 33, '2017-09-18'),
    (7,  'Grace',   'Wilson',   'Marketing',   47000.00, 29, '2019-04-25'),
    (8,  'Henry',   'Moore',    'Finance',     69000.00, 50, '2010-02-14'),
    (9,  'Isla',    'Taylor',   'Engineering', 78000.00, 35, '2016-08-30'),
    (10, 'Jack',    'Anderson', 'HR',          53000.00, 22, '2022-03-07');

-- Select Query with '<' Condition
-- Retrieve all employees whose salary is less than 60,000
SELECT
    emp_id,
    first_name,
    last_name,
    department,
    salary,
    age
FROM
    employees
WHERE
    salary < 60000.00
ORDER BY
    salary ASC;
