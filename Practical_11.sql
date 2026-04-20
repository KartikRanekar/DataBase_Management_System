-- ================================================
-- FILE 11: BEFORE & AFTER INSERT AND
--          DELETE TRIGGERS
-- ================================================


-- ------------------------------------------------
-- TABLE 1: employees
-- Main table on which triggers will fire
-- ------------------------------------------------
CREATE TABLE employees (
    emp_id        VARCHAR2(6)   PRIMARY KEY,
    emp_name      VARCHAR2(100) NOT NULL,
    department    VARCHAR2(50)  NOT NULL,
    salary        NUMBER(10,2)  NOT NULL,
    email         VARCHAR2(100) UNIQUE NOT NULL,
    hire_date     DATE          DEFAULT SYSDATE,
    is_active     VARCHAR2(1)   DEFAULT 'Y',
    CONSTRAINT chk_salary   CHECK (salary > 0),
    CONSTRAINT chk_active   CHECK (is_active IN ('Y', 'N'))
);


-- ------------------------------------------------
-- TABLE 2: employee_audit_log
-- Stores audit trail for INSERT and DELETE actions
-- ------------------------------------------------
CREATE TABLE employee_audit_log (
    log_id        NUMBER          PRIMARY KEY,
    action        VARCHAR2(10)    NOT NULL,
    trigger_type  VARCHAR2(10)    NOT NULL,
    emp_id        VARCHAR2(6),
    emp_name      VARCHAR2(100),
    department    VARCHAR2(50),
    salary        NUMBER(10,2),
    action_date   DATE            DEFAULT SYSDATE,
    action_by     VARCHAR2(50)    DEFAULT USER,
    remarks       VARCHAR2(255)
);

-- Sequence for audit log IDs
CREATE SEQUENCE audit_seq
START WITH 1
INCREMENT BY 1
NOCACHE;


-- ------------------------------------------------
-- TABLE 3: salary_stats
-- Tracks total and average salary per department
-- Updated automatically via triggers
-- ------------------------------------------------
CREATE TABLE salary_stats (
    department     VARCHAR2(50) PRIMARY KEY,
    total_salary   NUMBER(15,2) DEFAULT 0,
    avg_salary     NUMBER(10,2) DEFAULT 0,
    emp_count      NUMBER       DEFAULT 0,
    last_updated   DATE         DEFAULT SYSDATE
);

-- Pre-load department rows
INSERT INTO salary_stats (department) VALUES ('Engineering');
INSERT INTO salary_stats (department) VALUES ('Marketing');
INSERT INTO salary_stats (department) VALUES ('Finance');
INSERT INTO salary_stats (department) VALUES ('HR');
INSERT INTO salary_stats (department) VALUES ('Operations');


-- ================================================
-- TRIGGER 1: BEFORE INSERT
-- Fires before a new employee row is inserted
-- Validates salary range and formats emp_name
-- ================================================

CREATE OR REPLACE TRIGGER trg_before_insert_emp
BEFORE INSERT ON employees
FOR EACH ROW
DECLARE
    v_remarks VARCHAR2(255);
BEGIN
    -- Validation: Salary must be between 10000 and 500000
    IF :NEW.salary < 10000 OR :NEW.salary > 500000 THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Salary must be between 10,000 and 500,000. Provided: ' || :NEW.salary);
    END IF;

    -- Auto-format: Capitalize employee name
    :NEW.emp_name := INITCAP(:NEW.emp_name);

    -- Auto-set hire_date to SYSDATE if not provided
    IF :NEW.hire_date IS NULL THEN
        :NEW.hire_date := SYSDATE;
    END IF;

    -- Set is_active to 'Y' by default
    :NEW.is_active := 'Y';

    v_remarks := 'BEFORE INSERT fired. Salary validated. Name formatted to: ' || :NEW.emp_name;

    -- Log the BEFORE INSERT action
    INSERT INTO employee_audit_log (
        log_id, action, trigger_type, emp_id, emp_name,
        department, salary, action_date, action_by, remarks
    )
    VALUES (
        audit_seq.NEXTVAL, 'INSERT', 'BEFORE',
        :NEW.emp_id, :NEW.emp_name,
        :NEW.department, :NEW.salary,
        SYSDATE, USER, v_remarks
    );

    DBMS_OUTPUT.PUT_LINE('[BEFORE INSERT] Employee: ' || :NEW.emp_name ||
                         ' | Dept: ' || :NEW.department ||
                         ' | Salary: ' || :NEW.salary);
END;
/


-- ================================================
-- TRIGGER 2: AFTER INSERT
-- Fires after a new employee row is inserted
-- Updates salary_stats for the department
-- ================================================

CREATE OR REPLACE TRIGGER trg_after_insert_emp
AFTER INSERT ON employees
FOR EACH ROW
DECLARE
    v_remarks VARCHAR2(255);
BEGIN
    -- Update salary stats for the department
    UPDATE salary_stats
    SET total_salary = total_salary + :NEW.salary,
        emp_count    = emp_count + 1,
        avg_salary   = (total_salary + :NEW.salary) / (emp_count + 1),
        last_updated = SYSDATE
    WHERE department = :NEW.department;

    -- If department not found in stats, insert it
    IF SQL%ROWCOUNT = 0 THEN
        INSERT INTO salary_stats (department, total_salary, emp_count, avg_salary, last_updated)
        VALUES (:NEW.department, :NEW.salary, 1, :NEW.salary, SYSDATE);
    END IF;

    v_remarks := 'AFTER INSERT fired. Salary stats updated for dept: ' || :NEW.department;

    -- Log the AFTER INSERT action
    INSERT INTO employee_audit_log (
        log_id, action, trigger_type, emp_id, emp_name,
        department, salary, action_date, action_by, remarks
    )
    VALUES (
        audit_seq.NEXTVAL, 'INSERT', 'AFTER',
        :NEW.emp_id, :NEW.emp_name,
        :NEW.department, :NEW.salary,
        SYSDATE, USER, v_remarks
    );

    DBMS_OUTPUT.PUT_LINE('[AFTER INSERT]  Employee: ' || :NEW.emp_name ||
                         ' added. Dept stats updated for: ' || :NEW.department);
END;
/


-- ================================================
-- TRIGGER 3: BEFORE DELETE
-- Fires before an employee row is deleted
-- Prevents deletion of active employees
-- ================================================

CREATE OR REPLACE TRIGGER trg_before_delete_emp
BEFORE DELETE ON employees
FOR EACH ROW
DECLARE
    v_remarks VARCHAR2(255);
BEGIN
    -- Prevent deletion if employee is still active
    IF :OLD.is_active = 'Y' THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Cannot delete active employee: ' || :OLD.emp_name ||
            ' (ID: ' || :OLD.emp_id || '). Deactivate first.');
    END IF;

    v_remarks := 'BEFORE DELETE fired. Employee: ' || :OLD.emp_name ||
                 ' (ID: ' || :OLD.emp_id || ') is inactive. Deletion allowed.';

    -- Log the BEFORE DELETE action
    INSERT INTO employee_audit_log (
        log_id, action, trigger_type, emp_id, emp_name,
        department, salary, action_date, action_by, remarks
    )
    VALUES (
        audit_seq.NEXTVAL, 'DELETE', 'BEFORE',
        :OLD.emp_id, :OLD.emp_name,
        :OLD.department, :OLD.salary,
        SYSDATE, USER, v_remarks
    );

    DBMS_OUTPUT.PUT_LINE('[BEFORE DELETE] Deleting Employee: ' || :OLD.emp_name ||
                         ' | Dept: ' || :OLD.department ||
                         ' | Salary: ' || :OLD.salary);
END;
/


-- ================================================
-- TRIGGER 4: AFTER DELETE
-- Fires after an employee row is deleted
-- Updates salary_stats to reflect the removal
-- ================================================

CREATE OR REPLACE TRIGGER trg_after_delete_emp
AFTER DELETE ON employees
FOR EACH ROW
DECLARE
    v_remarks VARCHAR2(255);
BEGIN
    -- Update salary stats for the department after deletion
    UPDATE salary_stats
    SET total_salary = total_salary - :OLD.salary,
        emp_count    = emp_count - 1,
        avg_salary   = CASE
                           WHEN (emp_count - 1) = 0 THEN 0
                           ELSE (total_salary - :OLD.salary) / (emp_count - 1)
                       END,
        last_updated = SYSDATE
    WHERE department = :OLD.department;

    v_remarks := 'AFTER DELETE fired. Salary stats updated for dept: ' || :OLD.department ||
                 '. Removed salary: ' || :OLD.salary;

    -- Log the AFTER DELETE action
    INSERT INTO employee_audit_log (
        log_id, action, trigger_type, emp_id, emp_name,
        department, salary, action_date, action_by, remarks
    )
    VALUES (
        audit_seq.NEXTVAL, 'DELETE', 'AFTER',
        :OLD.emp_id, :OLD.emp_name,
        :OLD.department, :OLD.salary,
        SYSDATE, USER, v_remarks
    );

    DBMS_OUTPUT.PUT_LINE('[AFTER DELETE]  Employee: ' || :OLD.emp_name ||
                         ' removed. Dept stats updated for: ' || :OLD.department);
END;
/


-- ================================================
-- TEST CASE 1: INSERT Employees (Triggers 1 & 2 fire)
-- ================================================

INSERT INTO employees (emp_id, emp_name, department, salary, email)
VALUES ('E001', 'alice johnson',  'Engineering', 72000, 'alice.johnson@corp.com');

INSERT INTO employees (emp_id, emp_name, department, salary, email)
VALUES ('E002', 'bob smith',      'Marketing',   65000, 'bob.smith@corp.com');

INSERT INTO employees (emp_id, emp_name, department, salary, email)
VALUES ('E003', 'carol white',    'Finance',     58000, 'carol.white@corp.com');

INSERT INTO employees (emp_id, emp_name, department, salary, email)
VALUES ('E004', 'david brown',    'Engineering', 85000, 'david.brown@corp.com');

INSERT INTO employees (emp_id, emp_name, department, salary, email)
VALUES ('E005', 'eva davis',      'HR',          48000, 'eva.davis@corp.com');

INSERT INTO employees (emp_id, emp_name, department, salary, email)
VALUES ('E006', 'frank miller',   'Operations',  91000, 'frank.miller@corp.com');

COMMIT;


-- ================================================
-- TEST CASE 2: INSERT with Invalid Salary
-- BEFORE INSERT trigger raises an error
-- ================================================

BEGIN
    INSERT INTO employees (emp_id, emp_name, department, salary, email)
    VALUES ('E007', 'Grace Wilson', 'Marketing', 500, 'grace.wilson@corp.com');
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END;
/


-- ================================================
-- TEST CASE 3: DELETE Active Employee
-- BEFORE DELETE trigger raises an error
-- ================================================

BEGIN
    DELETE FROM employees WHERE emp_id = 'E001';
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END;
/


-- ================================================
-- TEST CASE 4: Deactivate & Delete Employee
-- (Triggers 3 & 4 fire successfully)
-- ================================================

-- Step 1: Deactivate the employee first
UPDATE employees
SET is_active = 'N'
WHERE emp_id = 'E005';
COMMIT;

-- Step 2: Now delete (BEFORE & AFTER DELETE triggers fire)
DELETE FROM employees WHERE emp_id = 'E005';
COMMIT;


-- ================================================
-- VIEW RESULTS
-- ================================================

-- View remaining employees
SELECT emp_id, emp_name, department, salary, is_active, hire_date
FROM employees;

-- View full audit log
SELECT log_id, action, trigger_type, emp_id, emp_name,
       department, salary, action_date, action_by, remarks
FROM employee_audit_log;

-- View updated salary stats per department
SELECT department, total_salary, avg_salary, emp_count, last_updated
FROM salary_stats;
