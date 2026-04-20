-- ================================================
-- FILE 06: NATURAL JOIN, INNER JOIN, CROSS JOIN,
--          LEFT JOIN & RIGHT JOIN
-- ================================================


-- ------------------------------------------------
-- TABLE 1: departments
-- ------------------------------------------------
CREATE TABLE departments (
    dept_id    VARCHAR2(5)  PRIMARY KEY,
    dept_name  VARCHAR2(50) NOT NULL,
    location   VARCHAR2(50)
);

-- Insert Records into departments
INSERT INTO departments (dept_id, dept_name, location)
VALUES
    ('D01', 'Engineering',  'Mumbai'),
    ('D02', 'Marketing',    'Delhi'),
    ('D03', 'Finance',      'Pune'),
    ('D04', 'HR',           'Chennai'),
    ('D05', 'Operations',   'Hyderabad');


-- ------------------------------------------------
-- TABLE 2: employees
-- ------------------------------------------------
CREATE TABLE employees (
    emp_id     VARCHAR2(5)   PRIMARY KEY,
    emp_name   VARCHAR2(100) NOT NULL,
    dept_id    VARCHAR2(5),
    job        VARCHAR2(50),
    salary     NUMBER,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- Insert Records into employees
INSERT INTO employees (emp_id, emp_name, dept_id, job, salary)
VALUES
    ('E001', 'Alice Johnson',  'D01', 'Engineer',       72000),
    ('E002', 'Bob Smith',      'D02', 'Marketing Lead', 65000),
    ('E003', 'Carol White',    'D03', 'Accountant',     58000),
    ('E004', 'David Brown',    'D01', 'Senior Engineer',85000),
    ('E005', 'Eva Davis',      'D04', 'HR Executive',   48000),
    ('E006', 'Frank Miller',   NULL,  'Consultant',     91000),
    ('E007', 'Grace Wilson',   NULL,  'Freelancer',     43000),
    ('E008', 'Henry Moore',    'D02', 'Sales Manager',  77000),
    ('E009', 'Isla Taylor',    'D03', 'Finance Analyst',62000),
    ('E010', 'Jack Anderson',  'D01', 'Engineer',       70000);


-- ------------------------------------------------
-- TABLE 3: projects
-- ------------------------------------------------
CREATE TABLE projects (
    project_id    VARCHAR2(5)   PRIMARY KEY,
    project_name  VARCHAR2(100) NOT NULL,
    dept_id       VARCHAR2(5),
    budget        NUMBER,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- Insert Records into projects
INSERT INTO projects (project_id, project_name, dept_id, budget)
VALUES
    ('P001', 'Cloud Migration',    'D01', 500000),
    ('P002', 'Brand Campaign',     'D02', 300000),
    ('P003', 'Budget Automation',  'D03', 200000),
    ('P004', 'Talent Acquisition', 'D04', 150000),
    ('P005', 'Process Reengineering', 'D05', 250000),
    ('P006', 'AI Integration',     'D01', 700000);


-- ================================================
-- 1. NATURAL JOIN
-- Automatically joins tables on columns with
-- the same name and compatible data types
-- ================================================

-- Natural Join between employees and departments
-- (joins on dept_id as it exists in both tables)
SELECT
    emp_id,
    emp_name,
    dept_id,
    dept_name,
    location,
    salary
FROM employees
NATURAL JOIN departments;

-- Natural Join between departments and projects
SELECT
    dept_id,
    dept_name,
    location,
    project_id,
    project_name,
    budget
FROM departments
NATURAL JOIN projects;


-- ================================================
-- 2. INNER JOIN
-- Returns only matching rows from both tables
-- ================================================

-- Inner Join: employees with their department details
SELECT
    e.emp_id,
    e.emp_name,
    e.job,
    e.salary,
    d.dept_name,
    d.location
FROM employees e
INNER JOIN departments d
ON e.dept_id = d.dept_id;

-- Inner Join: departments with their projects
SELECT
    d.dept_id,
    d.dept_name,
    p.project_id,
    p.project_name,
    p.budget
FROM departments d
INNER JOIN projects p
ON d.dept_id = p.dept_id;

-- Inner Join: employees, departments and projects (3-table join)
SELECT
    e.emp_id,
    e.emp_name,
    e.job,
    d.dept_name,
    p.project_name,
    p.budget
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
INNER JOIN projects p    ON d.dept_id = p.dept_id;


-- ================================================
-- 3. CROSS JOIN
-- Returns the Cartesian product of both tables
-- (every row of table1 combined with every row of table2)
-- ================================================

-- Cross Join: every employee combined with every department
SELECT
    e.emp_id,
    e.emp_name,
    d.dept_id,
    d.dept_name
FROM employees e
CROSS JOIN departments d;

-- Cross Join: departments with projects
SELECT
    d.dept_name,
    p.project_name,
    p.budget
FROM departments d
CROSS JOIN projects p;


-- ================================================
-- 4. LEFT JOIN (LEFT OUTER JOIN)
-- Returns all rows from the left table and
-- matching rows from the right table.
-- NULL is shown where there is no match.
-- ================================================

-- Left Join: all employees including those with no department
SELECT
    e.emp_id,
    e.emp_name,
    e.job,
    e.salary,
    d.dept_name,
    d.location
FROM employees e
LEFT JOIN departments d
ON e.dept_id = d.dept_id;

-- Left Join: all departments including those with no projects
SELECT
    d.dept_id,
    d.dept_name,
    d.location,
    p.project_id,
    p.project_name
FROM departments d
LEFT JOIN projects p
ON d.dept_id = p.dept_id;


-- ================================================
-- 5. RIGHT JOIN (RIGHT OUTER JOIN)
-- Returns all rows from the right table and
-- matching rows from the left table.
-- NULL is shown where there is no match.
-- ================================================

-- Right Join: all departments including those with no employees
SELECT
    e.emp_id,
    e.emp_name,
    e.salary,
    d.dept_id,
    d.dept_name,
    d.location
FROM employees e
RIGHT JOIN departments d
ON e.dept_id = d.dept_id;

-- Right Join: all projects including those with no matching department
SELECT
    d.dept_name,
    d.location,
    p.project_id,
    p.project_name,
    p.budget
FROM departments d
RIGHT JOIN projects p
ON d.dept_id = p.dept_id;
