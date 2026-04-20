-- ================================================
-- FILE 03: Multiple Table Creation, Insertion,
--          UPDATE & DELETE Commands
-- ================================================


-- ------------------------------------------------
-- TABLE 1: departments
-- ------------------------------------------------
CREATE TABLE departments (
    dept_id     INT PRIMARY KEY,
    dept_name   VARCHAR(50) NOT NULL,
    location    VARCHAR(50),
    budget      DECIMAL(12, 2)
);

-- Insert Records into departments
INSERT INTO departments (dept_id, dept_name, location, budget)
VALUES
    (1, 'Engineering',  'Building A', 500000.00),
    (2, 'Marketing',    'Building B', 300000.00),
    (3, 'Finance',      'Building C', 400000.00),
    (4, 'HR',           'Building D', 200000.00),
    (5, 'Operations',   'Building E', 350000.00);


-- ------------------------------------------------
-- TABLE 2: employees
-- ------------------------------------------------
CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    dept_id     INT,
    salary      DECIMAL(10, 2),
    city        VARCHAR(50),
    is_active   BOOLEAN,
    FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

-- Insert Records into employees
INSERT INTO employees (emp_id, first_name, last_name, dept_id, salary, city, is_active)
VALUES
    (1,  'Alice',   'Johnson',  1, 72000.00, 'Mumbai',    TRUE),
    (2,  'Bob',     'Smith',    2, 55000.00, 'Delhi',     TRUE),
    (3,  'Carol',   'White',    3, 61000.00, 'Pune',      TRUE),
    (4,  'David',   'Brown',    1, 85000.00, 'Mumbai',    TRUE),
    (5,  'Eva',     'Davis',    4, 48000.00, 'Chennai',   FALSE),
    (6,  'Frank',   'Miller',   5, 53000.00, 'Hyderabad', TRUE),
    (7,  'Grace',   'Wilson',   2, 47000.00, 'Delhi',     TRUE),
    (8,  'Henry',   'Moore',    3, 69000.00, 'Pune',      FALSE),
    (9,  'Isla',    'Taylor',   1, 78000.00, 'Mumbai',    TRUE),
    (10, 'Jack',    'Anderson', 4, 52000.00, 'Chennai',   TRUE);


-- ------------------------------------------------
-- TABLE 3: products
-- ------------------------------------------------
CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(50),
    price         DECIMAL(10, 2),
    stock         INT
);

-- Insert Records into products
INSERT INTO products (product_id, product_name, category, price, stock)
VALUES
    (1,  'Laptop Pro',      'Electronics',  75000.00, 50),
    (2,  'Wireless Mouse',  'Accessories',   1500.00, 200),
    (3,  'Office Chair',    'Furniture',    12000.00, 30),
    (4,  'Notebook',        'Stationery',     200.00, 500),
    (5,  'Standing Desk',   'Furniture',    25000.00, 15),
    (6,  'USB Hub',         'Accessories',   2500.00, 150),
    (7,  'Monitor 24"',     'Electronics',  18000.00, 40),
    (8,  'Pen Set',         'Stationery',     350.00, 300);


-- ================================================
-- UPDATE COMMANDS
-- ================================================

-- Update 1: Increase salary by 10% for all Engineering employees
UPDATE employees
SET salary = salary * 1.10
WHERE dept_id = 1;

-- Update 2: Change city of employee with emp_id = 5
UPDATE employees
SET city = 'Bangalore',
    is_active = TRUE
WHERE emp_id = 5;

-- Update 3: Increase budget of HR department
UPDATE departments
SET budget = 250000.00
WHERE dept_name = 'HR';

-- Update 4: Reduce price of all Stationery products by 10%
UPDATE products
SET price = price * 0.90
WHERE category = 'Stationery';

-- Update 5: Update stock of Laptop Pro to 60
UPDATE products
SET stock = 60
WHERE product_name = 'Laptop Pro';


-- ================================================
-- DELETE COMMANDS
-- ================================================

-- Delete 1: Remove inactive employees
DELETE FROM employees
WHERE is_active = FALSE;

-- Delete 2: Remove employee with emp_id = 7
DELETE FROM employees
WHERE emp_id = 7;

-- Delete 3: Remove all products with stock less than 20
DELETE FROM products
WHERE stock < 20;

-- Delete 4: Remove all Stationery category products
DELETE FROM products
WHERE category = 'Stationery';
