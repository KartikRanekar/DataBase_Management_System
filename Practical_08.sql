-- ================================================
-- FILE 08: PL/SQL BLOCK FOR GRADES A TO F
-- ================================================


-- ------------------------------------------------
-- TABLE: student_grades
-- ------------------------------------------------
CREATE TABLE student_grades (
    student_id   VARCHAR2(6)  PRIMARY KEY,
    student_name VARCHAR2(100) NOT NULL,
    marks        NUMBER(5,2)  NOT NULL,
    grade        VARCHAR2(2),
    remarks      VARCHAR2(50)
);

-- Insert Records
INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S001', 'Aarav Sharma',    92.50);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S002', 'Priya Verma',     81.00);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S003', 'Rohit Mehta',     73.75);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S004', 'Sneha Patil',     65.00);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S005', 'Karan Joshi',     55.50);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S006', 'Neha Singh',      42.00);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S007', 'Vikas Gupta',     38.25);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S008', 'Anjali Rao',      88.00);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S009', 'Siddharth Kumar', 77.50);

INSERT INTO student_grades (student_id, student_name, marks)
VALUES ('S010', 'Pooja Nair',      29.00);

SELECT * FROM student_grades;


-- ================================================
-- PL/SQL BLOCK 1: Assign Grade for a Single Student
-- Using IF-ELSIF-ELSE
-- Grade Scale:
--   A  =>  marks >= 90        (Outstanding)
--   B  =>  marks >= 75        (Excellent)
--   C  =>  marks >= 60        (Good)
--   D  =>  marks >= 50        (Average)
--   E  =>  marks >= 35        (Pass)
--   F  =>  marks  < 35        (Fail)
-- ================================================

DECLARE
    v_student_id   student_grades.student_id%TYPE   := 'S001';
    v_marks        student_grades.marks%TYPE;
    v_grade        VARCHAR2(2);
    v_remarks      VARCHAR2(50);
BEGIN
    -- Fetch marks for the given student
    SELECT marks INTO v_marks
    FROM student_grades
    WHERE student_id = v_student_id;

    -- Determine grade using IF-ELSIF-ELSE
    IF v_marks >= 90 THEN
        v_grade   := 'A';
        v_remarks := 'Outstanding';
    ELSIF v_marks >= 75 THEN
        v_grade   := 'B';
        v_remarks := 'Excellent';
    ELSIF v_marks >= 60 THEN
        v_grade   := 'C';
        v_remarks := 'Good';
    ELSIF v_marks >= 50 THEN
        v_grade   := 'D';
        v_remarks := 'Average';
    ELSIF v_marks >= 35 THEN
        v_grade   := 'E';
        v_remarks := 'Pass';
    ELSE
        v_grade   := 'F';
        v_remarks := 'Fail';
    END IF;

    -- Update the grade and remarks in the table
    UPDATE student_grades
    SET grade   = v_grade,
        remarks = v_remarks
    WHERE student_id = v_student_id;

    -- Display result
    DBMS_OUTPUT.PUT_LINE('----------------------------------');
    DBMS_OUTPUT.PUT_LINE('Student ID : ' || v_student_id);
    DBMS_OUTPUT.PUT_LINE('Marks      : ' || v_marks);
    DBMS_OUTPUT.PUT_LINE('Grade      : ' || v_grade);
    DBMS_OUTPUT.PUT_LINE('Remarks    : ' || v_remarks);
    DBMS_OUTPUT.PUT_LINE('----------------------------------');

    COMMIT;
END;
/


-- ================================================
-- PL/SQL BLOCK 2: Assign Grades for ALL Students
-- Using a CURSOR to loop through every student
-- ================================================

DECLARE
    -- Cursor to fetch all students
    CURSOR c_students IS
        SELECT student_id, student_name, marks
        FROM student_grades;

    v_grade    VARCHAR2(2);
    v_remarks  VARCHAR2(50);

BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' STUDENT GRADE REPORT');
    DBMS_OUTPUT.PUT_LINE('========================================');

    -- Loop through each student record
    FOR rec IN c_students LOOP

        -- Assign grade based on marks
        IF rec.marks >= 90 THEN
            v_grade   := 'A';
            v_remarks := 'Outstanding';
        ELSIF rec.marks >= 75 THEN
            v_grade   := 'B';
            v_remarks := 'Excellent';
        ELSIF rec.marks >= 60 THEN
            v_grade   := 'C';
            v_remarks := 'Good';
        ELSIF rec.marks >= 50 THEN
            v_grade   := 'D';
            v_remarks := 'Average';
        ELSIF rec.marks >= 35 THEN
            v_grade   := 'E';
            v_remarks := 'Pass';
        ELSE
            v_grade   := 'F';
            v_remarks := 'Fail';
        END IF;

        -- Update grade and remarks for each student
        UPDATE student_grades
        SET grade   = v_grade,
            remarks = v_remarks
        WHERE student_id = rec.student_id;

        -- Print result for each student
        DBMS_OUTPUT.PUT_LINE('Student  : ' || rec.student_name);
        DBMS_OUTPUT.PUT_LINE('Marks    : ' || rec.marks);
        DBMS_OUTPUT.PUT_LINE('Grade    : ' || v_grade);
        DBMS_OUTPUT.PUT_LINE('Remarks  : ' || v_remarks);
        DBMS_OUTPUT.PUT_LINE('----------------------------------------');

    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('All grades assigned successfully.');
    DBMS_OUTPUT.PUT_LINE('========================================');
END;
/


-- ================================================
-- PL/SQL BLOCK 3: Grade Using CASE Statement
-- Assigns grade for a single student using CASE
-- ================================================

DECLARE
    v_student_id  student_grades.student_id%TYPE := 'S005';
    v_marks       student_grades.marks%TYPE;
    v_grade       VARCHAR2(2);
    v_remarks     VARCHAR2(50);
BEGIN
    SELECT marks INTO v_marks
    FROM student_grades
    WHERE student_id = v_student_id;

    -- CASE expression for grade assignment
    v_grade := CASE
        WHEN v_marks >= 90 THEN 'A'
        WHEN v_marks >= 75 THEN 'B'
        WHEN v_marks >= 60 THEN 'C'
        WHEN v_marks >= 50 THEN 'D'
        WHEN v_marks >= 35 THEN 'E'
        ELSE                     'F'
    END;

    v_remarks := CASE v_grade
        WHEN 'A' THEN 'Outstanding'
        WHEN 'B' THEN 'Excellent'
        WHEN 'C' THEN 'Good'
        WHEN 'D' THEN 'Average'
        WHEN 'E' THEN 'Pass'
        ELSE          'Fail'
    END;

    UPDATE student_grades
    SET grade   = v_grade,
        remarks = v_remarks
    WHERE student_id = v_student_id;

    DBMS_OUTPUT.PUT_LINE('----------------------------------');
    DBMS_OUTPUT.PUT_LINE('Student ID : ' || v_student_id);
    DBMS_OUTPUT.PUT_LINE('Marks      : ' || v_marks);
    DBMS_OUTPUT.PUT_LINE('Grade      : ' || v_grade);
    DBMS_OUTPUT.PUT_LINE('Remarks    : ' || v_remarks);
    DBMS_OUTPUT.PUT_LINE('----------------------------------');

    COMMIT;
END;
/


-- ================================================
-- VIEW FINAL GRADES TABLE
-- ================================================

SELECT student_id, student_name, marks, grade, remarks
FROM student_grades;
