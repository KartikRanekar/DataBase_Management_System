-- ================================================
-- FILE 09: PL/SQL BLOCK FOR
--          DECIMAL TO BINARY CONVERSION
-- ================================================


-- ------------------------------------------------
-- TABLE: decimal_binary_conversions
-- Stores decimal inputs and their binary outputs
-- ------------------------------------------------
CREATE TABLE decimal_binary_conversions (
    id             NUMBER        PRIMARY KEY,
    decimal_value  NUMBER        NOT NULL,
    binary_value   VARCHAR2(64)  NOT NULL,
    converted_on   DATE          DEFAULT SYSDATE
);


-- ================================================
-- PL/SQL BLOCK 1: Convert a Single Decimal to Binary
-- Using WHILE loop and repeated division by 2
-- ================================================

DECLARE
    v_decimal     NUMBER        := 45;       -- Input decimal number (change as needed)
    v_temp        NUMBER;
    v_remainder   NUMBER;
    v_binary      VARCHAR2(64)  := '';       -- Stores the binary result
    v_id          NUMBER        := 1;
BEGIN
    v_temp := v_decimal;

    -- Handle special case for 0
    IF v_temp = 0 THEN
        v_binary := '0';
    ELSE
        -- Repeatedly divide by 2 and collect remainders
        WHILE v_temp > 0 LOOP
            v_remainder := MOD(v_temp, 2);
            v_binary    := TO_CHAR(v_remainder) || v_binary;  -- Prepend remainder
            v_temp      := TRUNC(v_temp / 2);
        END LOOP;
    END IF;

    -- Insert result into table
    INSERT INTO decimal_binary_conversions (id, decimal_value, binary_value, converted_on)
    VALUES (v_id, v_decimal, v_binary, SYSDATE);

    -- Display result
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' DECIMAL TO BINARY CONVERSION');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE('Decimal Value : ' || v_decimal);
    DBMS_OUTPUT.PUT_LINE('Binary Value  : ' || v_binary);
    DBMS_OUTPUT.PUT_LINE('========================================');

    COMMIT;
END;
/


-- ================================================
-- PL/SQL BLOCK 2: Convert Multiple Decimal Numbers
-- Using a loop to convert a range of numbers (1-20)
-- ================================================

DECLARE
    v_decimal    NUMBER;
    v_temp       NUMBER;
    v_remainder  NUMBER;
    v_binary     VARCHAR2(64);
    v_id         NUMBER := 2;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' DECIMAL TO BINARY : RANGE 1 TO 20');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('Decimal', 12) || 'Binary');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------');

    FOR i IN 1..20 LOOP
        v_decimal := i;
        v_temp    := v_decimal;
        v_binary  := '';

        -- Conversion logic
        WHILE v_temp > 0 LOOP
            v_remainder := MOD(v_temp, 2);
            v_binary    := TO_CHAR(v_remainder) || v_binary;
            v_temp      := TRUNC(v_temp / 2);
        END LOOP;

        -- Insert each result
        INSERT INTO decimal_binary_conversions (id, decimal_value, binary_value, converted_on)
        VALUES (v_id, v_decimal, v_binary, SYSDATE);

        -- Print each result
        DBMS_OUTPUT.PUT_LINE(RPAD(v_decimal, 12) || v_binary);

        v_id := v_id + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('========================================');
    COMMIT;
END;
/


-- ================================================
-- PL/SQL BLOCK 3: Convert User-Defined List of
-- Decimal Numbers using an Array (VARRAY)
-- ================================================

DECLARE
    -- Define a VARRAY of decimal numbers to convert
    TYPE t_decimal_list IS VARRAY(10) OF NUMBER;
    v_list       t_decimal_list := t_decimal_list(0, 1, 8, 15, 64, 100, 128, 255, 512, 1024);

    v_temp       NUMBER;
    v_remainder  NUMBER;
    v_binary     VARCHAR2(64);
    v_id         NUMBER := 22;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' DECIMAL TO BINARY : CUSTOM LIST');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('Decimal', 12) || 'Binary');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------');

    FOR i IN 1..v_list.COUNT LOOP
        v_temp   := v_list(i);
        v_binary := '';

        -- Handle special case for 0
        IF v_temp = 0 THEN
            v_binary := '0';
        ELSE
            WHILE v_temp > 0 LOOP
                v_remainder := MOD(v_temp, 2);
                v_binary    := TO_CHAR(v_remainder) || v_binary;
                v_temp      := TRUNC(v_temp / 2);
            END LOOP;
        END IF;

        -- Insert result
        INSERT INTO decimal_binary_conversions (id, decimal_value, binary_value, converted_on)
        VALUES (v_id, v_list(i), v_binary, SYSDATE);

        -- Print result
        DBMS_OUTPUT.PUT_LINE(RPAD(v_list(i), 12) || v_binary);

        v_id := v_id + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('========================================');
    COMMIT;
END;
/


-- ================================================
-- PL/SQL BLOCK 4: Convert Decimal to Binary
-- Using a STORED PROCEDURE
-- ================================================

CREATE OR REPLACE PROCEDURE convert_dec_to_bin (
    p_decimal  IN  NUMBER,
    p_binary   OUT VARCHAR2
)
IS
    v_temp       NUMBER;
    v_remainder  NUMBER;
BEGIN
    v_temp   := p_decimal;
    p_binary := '';

    IF v_temp = 0 THEN
        p_binary := '0';
    ELSE
        WHILE v_temp > 0 LOOP
            v_remainder := MOD(v_temp, 2);
            p_binary    := TO_CHAR(v_remainder) || p_binary;
            v_temp      := TRUNC(v_temp / 2);
        END LOOP;
    END IF;
END convert_dec_to_bin;
/

-- Execute the stored procedure
DECLARE
    v_binary VARCHAR2(64);
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' USING STORED PROCEDURE');
    DBMS_OUTPUT.PUT_LINE('========================================');

    convert_dec_to_bin(19,  v_binary);
    DBMS_OUTPUT.PUT_LINE('Decimal: 19   => Binary: ' || v_binary);

    convert_dec_to_bin(56,  v_binary);
    DBMS_OUTPUT.PUT_LINE('Decimal: 56   => Binary: ' || v_binary);

    convert_dec_to_bin(255, v_binary);
    DBMS_OUTPUT.PUT_LINE('Decimal: 255  => Binary: ' || v_binary);

    convert_dec_to_bin(0,   v_binary);
    DBMS_OUTPUT.PUT_LINE('Decimal: 0    => Binary: ' || v_binary);

    DBMS_OUTPUT.PUT_LINE('========================================');
END;
/


-- ================================================
-- VIEW ALL CONVERSION RESULTS
-- ================================================

SELECT id, decimal_value, binary_value, converted_on
FROM decimal_binary_conversions;
