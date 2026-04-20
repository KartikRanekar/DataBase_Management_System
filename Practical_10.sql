-- ================================================
-- FILE 10: PL/SQL STORED PROCEDURE FOR
--          FUND TRANSFER TRANSACTIONS
-- ================================================


-- ------------------------------------------------
-- TABLE 1: accounts
-- Stores bank account details and balance
-- ------------------------------------------------
CREATE TABLE accounts (
    account_id     VARCHAR2(10)  PRIMARY KEY,
    account_holder VARCHAR2(100) NOT NULL,
    account_type   VARCHAR2(20)  NOT NULL,
    balance        NUMBER(15,2)  NOT NULL,
    is_active      VARCHAR2(1)   DEFAULT 'Y',
    created_on     DATE          DEFAULT SYSDATE,
    CONSTRAINT chk_balance  CHECK (balance >= 0),
    CONSTRAINT chk_active   CHECK (is_active IN ('Y', 'N'))
);

-- Insert Records into accounts
INSERT INTO accounts (account_id, account_holder, account_type, balance, is_active)
VALUES ('ACC001', 'Alice Johnson',  'Savings',  85000.00, 'Y');

INSERT INTO accounts (account_id, account_holder, account_type, balance, is_active)
VALUES ('ACC002', 'Bob Smith',      'Current',  120000.00, 'Y');

INSERT INTO accounts (account_id, account_holder, account_type, balance, is_active)
VALUES ('ACC003', 'Carol White',    'Savings',  45000.00, 'Y');

INSERT INTO accounts (account_id, account_holder, account_type, balance, is_active)
VALUES ('ACC004', 'David Brown',    'Savings',  200000.00, 'Y');

INSERT INTO accounts (account_id, account_holder, account_type, balance, is_active)
VALUES ('ACC005', 'Eva Davis',      'Current',  15000.00, 'Y');

INSERT INTO accounts (account_id, account_holder, account_type, balance, is_active)
VALUES ('ACC006', 'Frank Miller',   'Savings',  5000.00,  'N');  -- Inactive account

SELECT * FROM accounts;


-- ------------------------------------------------
-- TABLE 2: transaction_log
-- Records every fund transfer attempt
-- ------------------------------------------------
CREATE TABLE transaction_log (
    txn_id         NUMBER          PRIMARY KEY,
    from_account   VARCHAR2(10)    NOT NULL,
    to_account     VARCHAR2(10)    NOT NULL,
    amount         NUMBER(15,2)    NOT NULL,
    txn_status     VARCHAR2(10)    NOT NULL,
    txn_message    VARCHAR2(255),
    txn_date       DATE            DEFAULT SYSDATE
);

-- Sequence to auto-generate transaction IDs
CREATE SEQUENCE txn_seq
START WITH 1001
INCREMENT BY 1
NOCACHE;


-- ================================================
-- STORED PROCEDURE: transfer_funds
-- Transfers amount from one account to another
-- Handles all validations and logs every attempt
-- ================================================

CREATE OR REPLACE PROCEDURE transfer_funds (
    p_from_account  IN  VARCHAR2,
    p_to_account    IN  VARCHAR2,
    p_amount        IN  NUMBER,
    p_status        OUT VARCHAR2,
    p_message       OUT VARCHAR2
)
IS
    v_from_balance   accounts.balance%TYPE;
    v_from_active    accounts.is_active%TYPE;
    v_to_active      accounts.is_active%TYPE;
    v_from_holder    accounts.account_holder%TYPE;
    v_to_holder      accounts.account_holder%TYPE;
    v_from_exists    NUMBER := 0;
    v_to_exists      NUMBER := 0;

BEGIN
    -- -----------------------------------------------
    -- VALIDATION 1: Check transfer amount is positive
    -- -----------------------------------------------
    IF p_amount <= 0 THEN
        p_status  := 'FAILED';
        p_message := 'Transfer amount must be greater than zero.';

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        RETURN;
    END IF;

    -- -----------------------------------------------
    -- VALIDATION 2: Check sender and receiver are different
    -- -----------------------------------------------
    IF p_from_account = p_to_account THEN
        p_status  := 'FAILED';
        p_message := 'Sender and receiver account cannot be the same.';

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        RETURN;
    END IF;

    -- -----------------------------------------------
    -- VALIDATION 3: Check if sender account exists
    -- -----------------------------------------------
    SELECT COUNT(*) INTO v_from_exists
    FROM accounts
    WHERE account_id = p_from_account;

    IF v_from_exists = 0 THEN
        p_status  := 'FAILED';
        p_message := 'Sender account ' || p_from_account || ' does not exist.';

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        RETURN;
    END IF;

    -- -----------------------------------------------
    -- VALIDATION 4: Check if receiver account exists
    -- -----------------------------------------------
    SELECT COUNT(*) INTO v_to_exists
    FROM accounts
    WHERE account_id = p_to_account;

    IF v_to_exists = 0 THEN
        p_status  := 'FAILED';
        p_message := 'Receiver account ' || p_to_account || ' does not exist.';

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        RETURN;
    END IF;

    -- Fetch sender details
    SELECT balance, is_active, account_holder
    INTO v_from_balance, v_from_active, v_from_holder
    FROM accounts
    WHERE account_id = p_from_account;

    -- Fetch receiver details
    SELECT is_active, account_holder
    INTO v_to_active, v_to_holder
    FROM accounts
    WHERE account_id = p_to_account;

    -- -----------------------------------------------
    -- VALIDATION 5: Check if sender account is active
    -- -----------------------------------------------
    IF v_from_active = 'N' THEN
        p_status  := 'FAILED';
        p_message := 'Sender account ' || p_from_account || ' is inactive.';

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        RETURN;
    END IF;

    -- -----------------------------------------------
    -- VALIDATION 6: Check if receiver account is active
    -- -----------------------------------------------
    IF v_to_active = 'N' THEN
        p_status  := 'FAILED';
        p_message := 'Receiver account ' || p_to_account || ' is inactive.';

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        RETURN;
    END IF;

    -- -----------------------------------------------
    -- VALIDATION 7: Check if sender has sufficient balance
    -- -----------------------------------------------
    IF v_from_balance < p_amount THEN
        p_status  := 'FAILED';
        p_message := 'Insufficient balance in account ' || p_from_account ||
                     '. Available: ' || v_from_balance || ', Required: ' || p_amount;

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        RETURN;
    END IF;

    -- -----------------------------------------------
    -- TRANSFER: Debit sender and Credit receiver
    -- -----------------------------------------------
    UPDATE accounts
    SET balance = balance - p_amount
    WHERE account_id = p_from_account;

    UPDATE accounts
    SET balance = balance + p_amount
    WHERE account_id = p_to_account;

    -- Set success status
    p_status  := 'SUCCESS';
    p_message := 'Transfer of ' || p_amount || ' from ' || v_from_holder ||
                 ' (' || p_from_account || ') to ' || v_to_holder ||
                 ' (' || p_to_account || ') completed successfully.';

    -- Log the successful transaction
    INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
    VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TRANSACTION ' || p_status);
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(p_message);
    DBMS_OUTPUT.PUT_LINE('========================================');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        p_status  := 'ERROR';
        p_message := 'Unexpected error: ' || SQLERRM;

        INSERT INTO transaction_log (txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date)
        VALUES (txn_seq.NEXTVAL, p_from_account, p_to_account, p_amount, p_status, p_message, SYSDATE);

        COMMIT;
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || p_message);
END transfer_funds;
/


-- ================================================
-- EXECUTE PROCEDURE: Test Cases
-- ================================================

DECLARE
    v_status  VARCHAR2(10);
    v_message VARCHAR2(255);
BEGIN
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('########################################');
    DBMS_OUTPUT.PUT_LINE('  TEST CASE 1: Valid Transfer');
    DBMS_OUTPUT.PUT_LINE('########################################');
    transfer_funds('ACC001', 'ACC003', 20000, v_status, v_message);
    DBMS_OUTPUT.PUT_LINE('Status  : ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Message : ' || v_message);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('########################################');
    DBMS_OUTPUT.PUT_LINE('  TEST CASE 2: Insufficient Balance');
    DBMS_OUTPUT.PUT_LINE('########################################');
    transfer_funds('ACC005', 'ACC001', 50000, v_status, v_message);
    DBMS_OUTPUT.PUT_LINE('Status  : ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Message : ' || v_message);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('########################################');
    DBMS_OUTPUT.PUT_LINE('  TEST CASE 3: Inactive Account');
    DBMS_OUTPUT.PUT_LINE('########################################');
    transfer_funds('ACC006', 'ACC002', 1000, v_status, v_message);
    DBMS_OUTPUT.PUT_LINE('Status  : ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Message : ' || v_message);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('########################################');
    DBMS_OUTPUT.PUT_LINE('  TEST CASE 4: Same Account Transfer');
    DBMS_OUTPUT.PUT_LINE('########################################');
    transfer_funds('ACC002', 'ACC002', 5000, v_status, v_message);
    DBMS_OUTPUT.PUT_LINE('Status  : ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Message : ' || v_message);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('########################################');
    DBMS_OUTPUT.PUT_LINE('  TEST CASE 5: Invalid Amount');
    DBMS_OUTPUT.PUT_LINE('########################################');
    transfer_funds('ACC001', 'ACC004', -500, v_status, v_message);
    DBMS_OUTPUT.PUT_LINE('Status  : ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Message : ' || v_message);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('########################################');
    DBMS_OUTPUT.PUT_LINE('  TEST CASE 6: Account Does Not Exist');
    DBMS_OUTPUT.PUT_LINE('########################################');
    transfer_funds('ACC001', 'ACC999', 1000, v_status, v_message);
    DBMS_OUTPUT.PUT_LINE('Status  : ' || v_status);
    DBMS_OUTPUT.PUT_LINE('Message : ' || v_message);
END;
/


-- ================================================
-- VIEW UPDATED BALANCES
-- ================================================

SELECT account_id, account_holder, account_type, balance, is_active
FROM accounts;


-- ================================================
-- VIEW FULL TRANSACTION LOG
-- ================================================

SELECT txn_id, from_account, to_account, amount, txn_status, txn_message, txn_date
FROM transaction_log;
