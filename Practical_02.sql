-- ================================================
-- FILE 02: Table Creation, Insertion &
--          SELECT with WHERE, AND, NOT
-- ================================================

-- Create Table
CREATE TABLE students (
    student_id   INT PRIMARY KEY,
    first_name   VARCHAR(50) NOT NULL,
    last_name    VARCHAR(50) NOT NULL,
    age          INT,
    gender       VARCHAR(10),
    course       VARCHAR(50),
    marks        DECIMAL(5, 2),
    is_active    BOOLEAN
);

-- Insert Records
INSERT INTO students (student_id, first_name, last_name, age, gender, course, marks, is_active)
VALUES
    (1,  'Aarav',    'Sharma',  20, 'Male',   'Computer Science', 88.50, TRUE),
    (2,  'Priya',    'Verma',   22, 'Female', 'Mathematics',       72.00, TRUE),
    (3,  'Rohit',    'Mehta',   21, 'Male',   'Physics',           55.75, FALSE),
    (4,  'Sneha',    'Patil',   23, 'Female', 'Computer Science',  91.00, TRUE),
    (5,  'Karan',    'Joshi',   20, 'Male',   'Chemistry',         48.50, FALSE),
    (6,  'Neha',     'Singh',   22, 'Female', 'Mathematics',       83.25, TRUE),
    (7,  'Vikas',    'Gupta',   24, 'Male',   'Physics',           60.00, TRUE),
    (8,  'Anjali',   'Rao',     21, 'Female', 'Computer Science',  77.50, FALSE),
    (9,  'Siddharth','Kumar',   23, 'Male',   'Chemistry',         65.00, TRUE),
    (10, 'Pooja',    'Nair',    20, 'Female', 'Mathematics',       95.00, TRUE),
    (11, 'Arjun',    'Pillai',  22, 'Male',   'Computer Science',  42.00, FALSE),
    (12, 'Divya',    'Iyer',    21, 'Female', 'Physics',           78.00, TRUE);

-- ------------------------------------------------
-- Query 1: WHERE with AND
-- Retrieve active students in 'Computer Science'
-- who scored more than 75 marks
-- ------------------------------------------------
SELECT
    student_id,
    first_name,
    last_name,
    course,
    marks,
    is_active
FROM
    students
WHERE
    course = 'Computer Science'
    AND marks > 75.00
    AND is_active = TRUE;

-- ------------------------------------------------
-- Query 2: WHERE with NOT
-- Retrieve students who are NOT from 'Chemistry'
-- ------------------------------------------------
SELECT
    student_id,
    first_name,
    last_name,
    course,
    marks
FROM
    students
WHERE
    NOT course = 'Chemistry';

-- ------------------------------------------------
-- Query 3: WHERE with AND + NOT combined
-- Retrieve female students who are active
-- but NOT enrolled in 'Mathematics'
-- ------------------------------------------------
SELECT
    student_id,
    first_name,
    last_name,
    gender,
    course,
    marks,
    is_active
FROM
    students
WHERE
    gender = 'Female'
    AND is_active = TRUE
    AND NOT course = 'Mathematics';
