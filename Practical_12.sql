-- ================================================
-- FILE 12: TRIGGERS FOR CALCULATING
--          GRADES FROM A TO F
-- ================================================

-- Grade Scale:
--   A  =>  marks >= 90    (Outstanding)
--   B  =>  marks >= 75    (Excellent)
--   C  =>  marks >= 60    (Good)
--   D  =>  marks >= 50    (Average)
--   E  =>  marks >= 35    (Pass)
--   F  =>  marks  < 35    (Fail)


-- ------------------------------------------------
-- TABLE 1: students
-- Main table on which triggers will fire
-- ------------------------------------------------
CREATE TABLE students (
    student_id    VARCHAR2(6)   PRIMARY KEY,
    student_name  VARCHAR2(100) NOT NULL,
    course        VARCHAR2(50)  NOT NULL,
    marks         NUMBER(5,2)   NOT NULL,
    grade         VARCHAR2(2),
    remarks       VARCHAR2(50),
    entered_on    DATE          DEFAULT SYSDATE,
    last_updated  DATE          DEFAULT SYSDATE,
    CONSTRAINT chk_marks CHECK (marks BETWEEN 0 AND 100)
);


-- ------------------------------------------------
-- TABLE 2: grade_audit_log
-- Logs every grade assignment and change
-- ------------------------------------------------
CREATE TABLE grade_audit_log (
    log_id        NUMBER         PRIMARY KEY,
    action        VARCHAR2(10)   NOT NULL,
    student_id    VARCHAR2(6),
    student_name  VARCHAR2(100),
    old_marks     NUMBER(5,2),
    new_marks     NUMBER(5,2),
    old_grade     VARCHAR2(2),
    new_grade     VARCHAR2(2),
    old_remarks   VARCHAR2(50),
    new_remarks   VARCHAR2(50),
    action_date   DATE           DEFAULT SYSDATE,
    action_by     VARCHAR2(50)   DEFAULT USER
);

-- Sequence for grade audit log IDs
CREATE SEQUENCE grade_audit_seq
START WITH 1
INCREMENT BY 1
NOCACHE;


-- ------------------------------------------------
-- TABLE 3: grade_summary
-- Tracks count of students per grade
-- ------------------------------------------------
CREATE TABLE grade_summary (
    grade         VARCHAR2(2)  PRIMARY KEY,
    grade_label   VARCHAR2(20) NOT NULL,
    student_count NUMBER       DEFAULT 0,
    last_updated  DATE         DEFAULT SYSDATE
);

-- Pre-load grade rows
INSERT INTO grade_summary (grade, grade_label) VALUES ('A', 'Outstanding');
INSERT INTO grade_summary (grade, grade_label) VALUES ('B', 'Excellent');
INSERT INTO grade_summary (grade, grade_label) VALUES ('C', 'Good');
INSERT INTO grade_summary (grade, grade_label) VALUES ('D', 'Average');
INSERT INTO grade_summary (grade, grade_label) VALUES ('E', 'Pass');
INSERT INTO grade_summary (grade, grade_label) VALUES ('F', 'Fail');


-- ================================================
-- TRIGGER 1: BEFORE INSERT
-- Fires before a student row is inserted
-- Auto-calculates and assigns grade based on marks
-- ================================================

CREATE OR REPLACE TRIGGER trg_before_insert_grade
BEFORE INSERT ON students
FOR EACH ROW
BEGIN
    -- Validate marks range
    IF :NEW.marks < 0 OR :NEW.marks > 100 THEN
        RAISE_APPLICATION_ERROR(-20001,
            'Marks must be between 0 and 100. Provided: ' || :NEW.marks);
    END IF;

    -- Auto-calculate grade based on marks
    IF :NEW.marks >= 90 THEN
        :NEW.grade   := 'A';
        :NEW.remarks := 'Outstanding';
    ELSIF :NEW.marks >= 75 THEN
        :NEW.grade   := 'B';
        :NEW.remarks := 'Excellent';
    ELSIF :NEW.marks >= 60 THEN
        :NEW.grade   := 'C';
        :NEW.remarks := 'Good';
    ELSIF :NEW.marks >= 50 THEN
        :NEW.grade   := 'D';
        :NEW.remarks := 'Average';
    ELSIF :NEW.marks >= 35 THEN
        :NEW.grade   := 'E';
        :NEW.remarks := 'Pass';
    ELSE
        :NEW.grade   := 'F';
        :NEW.remarks := 'Fail';
    END IF;

    -- Auto-set entered_on and last_updated
    :NEW.entered_on   := SYSDATE;
    :NEW.last_updated := SYSDATE;

    -- Format student name to title case
    :NEW.student_name := INITCAP(:NEW.student_name);

    DBMS_OUTPUT.PUT_LINE('[BEFORE INSERT] Student: ' || :NEW.student_name ||
                         ' | Marks: ' || :NEW.marks ||
                         ' | Grade Assigned: ' || :NEW.grade);
END;
/


-- ================================================
-- TRIGGER 2: AFTER INSERT
-- Fires after a student row is inserted
-- Logs the grade assignment and updates grade_summary
-- ================================================

CREATE OR REPLACE TRIGGER trg_after_insert_grade
AFTER INSERT ON students
FOR EACH ROW
BEGIN
    -- Log the insert action
    INSERT INTO grade_audit_log (
        log_id, action, student_id, student_name,
        new_marks, new_grade, new_remarks,
        action_date, action_by
    )
    VALUES (
        grade_audit_seq.NEXTVAL, 'INSERT',
        :NEW.student_id, :NEW.student_name,
        :NEW.marks, :NEW.grade, :NEW.remarks,
        SYSDATE, USER
    );

    -- Update grade summary count
    UPDATE grade_summary
    SET student_count = student_count + 1,
        last_updated  = SYSDATE
    WHERE grade = :NEW.grade;

    DBMS_OUTPUT.PUT_LINE('[AFTER INSERT]  Student: ' || :NEW.student_name ||
                         ' | Grade: ' || :NEW.grade ||
                         ' | Summary updated.');
END;
/


-- ================================================
-- TRIGGER 3: BEFORE UPDATE
-- Fires before marks are updated
-- Recalculates grade based on new marks
-- ================================================

CREATE OR REPLACE TRIGGER trg_before_update_grade
BEFORE UPDATE OF marks ON students
FOR EACH ROW
BEGIN
    -- Validate new marks
    IF :NEW.marks < 0 OR :NEW.marks > 100 THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Updated marks must be between 0 and 100. Provided: ' || :NEW.marks);
    END IF;

    -- Recalculate grade for updated marks
    IF :NEW.marks >= 90 THEN
        :NEW.grade   := 'A';
        :NEW.remarks := 'Outstanding';
    ELSIF :NEW.marks >= 75 THEN
        :NEW.grade   := 'B';
        :NEW.remarks := 'Excellent';
    ELSIF :NEW.marks >= 60 THEN
        :NEW.grade   := 'C';
        :NEW.remarks := 'Good';
    ELSIF :NEW.marks >= 50 THEN
        :NEW.grade   := 'D';
        :NEW.remarks := 'Average';
    ELSIF :NEW.marks >= 35 THEN
        :NEW.grade   := 'E';
        :NEW.remarks := 'Pass';
    ELSE
        :NEW.grade   := 'F';
        :NEW.remarks := 'Fail';
    END IF;

    -- Update the last_updated timestamp
    :NEW.last_updated := SYSDATE;

    DBMS_OUTPUT.PUT_LINE('[BEFORE UPDATE] Student: ' || :NEW.student_name ||
                         ' | Old Marks: ' || :OLD.marks ||
                         ' | New Marks: ' || :NEW.marks ||
                         ' | New Grade: ' || :NEW.grade);
END;
/


-- ================================================
-- TRIGGER 4: AFTER UPDATE
-- Fires after marks are updated
-- Logs the grade change and refreshes grade_summary
-- ================================================

CREATE OR REPLACE TRIGGER trg_after_update_grade
AFTER UPDATE OF marks ON students
FOR EACH ROW
BEGIN
    -- Log the update with old and new values
    INSERT INTO grade_audit_log (
        log_id, action, student_id, student_name,
        old_marks, new_marks,
        old_grade, new_grade,
        old_remarks, new_remarks,
        action_date, action_by
    )
    VALUES (
        grade_audit_seq.NEXTVAL, 'UPDATE',
        :NEW.student_id, :NEW.student_name,
        :OLD.marks, :NEW.marks,
        :OLD.grade, :NEW.grade,
        :OLD.remarks, :NEW.remarks,
        SYSDATE, USER
    );

    -- Decrement old grade count and increment new grade count
    UPDATE grade_summary
    SET student_count = student_count - 1,
        last_updated  = SYSDATE
    WHERE grade = :OLD.grade;

    UPDATE grade_summary
    SET student_count = student_count + 1,
        last_updated  = SYSDATE
    WHERE grade = :NEW.grade;

    DBMS_OUTPUT.PUT_LINE('[AFTER UPDATE]  Student: ' || :NEW.student_name ||
                         ' | Grade changed from ' || :OLD.grade ||
                         ' to ' || :NEW.grade);
END;
/


-- ================================================
-- TEST CASE 1: INSERT Students
-- BEFORE & AFTER INSERT triggers fire
-- Grades auto-assigned based on marks
-- ================================================

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S001', 'aarav sharma',    'Computer Science', 92.50);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S002', 'priya verma',     'Mathematics',      81.00);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S003', 'rohit mehta',     'Physics',          73.75);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S004', 'sneha patil',     'Computer Science', 65.00);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S005', 'karan joshi',     'Chemistry',        55.50);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S006', 'neha singh',      'Mathematics',      42.00);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S007', 'vikas gupta',     'Physics',          38.25);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S008', 'anjali rao',      'Computer Science', 88.00);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S009', 'siddharth kumar', 'Chemistry',        29.00);

INSERT INTO students (student_id, student_name, course, marks)
VALUES ('S010', 'pooja nair',      'Mathematics',      95.00);

COMMIT;


-- ================================================
-- TEST CASE 2: INSERT with Invalid Marks
-- BEFORE INSERT trigger raises error
-- ================================================

BEGIN
    INSERT INTO students (student_id, student_name, course, marks)
    VALUES ('S011', 'Test Student', 'Science', 110);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END;
/


-- ================================================
-- TEST CASE 3: UPDATE Marks
-- BEFORE & AFTER UPDATE triggers fire
-- Grade automatically recalculated
-- ================================================

-- S003 was Grade C (73.75), update to get Grade B
UPDATE students SET marks = 78.00 WHERE student_id = 'S003';

-- S009 was Grade F (29.00), update to pass
UPDATE students SET marks = 40.00 WHERE student_id = 'S009';

-- S006 was Grade E (42.00), update to fail
UPDATE students SET marks = 30.00 WHERE student_id = 'S006';

COMMIT;


-- ================================================
-- VIEW RESULTS
-- ================================================

-- View all students with auto-assigned grades
SELECT student_id, student_name, course, marks, grade, remarks, last_updated
FROM students;

-- View full grade audit log
SELECT log_id, action, student_id, student_name,
       old_marks, new_marks, old_grade, new_grade,
       old_remarks, new_remarks, action_date
FROM grade_audit_log;

-- View grade summary (count per grade)
SELECT grade, grade_label, student_count, last_updated
FROM grade_summary;
