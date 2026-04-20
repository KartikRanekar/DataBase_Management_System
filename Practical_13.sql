-- ================================================
-- FILE 13: STORED PROCEDURE TO ADJUST
--          AIRFARE BASED ON ROUTE DISTANCE
-- ================================================


-- ------------------------------------------------
-- TABLE: AIRLINE_ROUTES
-- Stores airline route details with distance & fare
-- ------------------------------------------------
CREATE TABLE AIRLINE_ROUTES (
    route_id      NUMBER(5)     PRIMARY KEY,
    origin        VARCHAR2(50)  NOT NULL,
    destination   VARCHAR2(50)  NOT NULL,
    distance      NUMBER(7,2)   NOT NULL,
    fare          NUMBER(10,2),
    airline       VARCHAR2(50),
    created_on    DATE          DEFAULT SYSDATE
);

-- Insert Records into AIRLINE_ROUTES
INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (101, 'Mumbai',    'Pune',       150.00,  1500.00,  'IndiGo');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (102, 'Delhi',     'Jaipur',     280.00,  2200.00,  'Air India');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (103, 'Chennai',   'Bangalore',  350.00,  3100.00,  'SpiceJet');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (104, 'Hyderabad', 'Nagpur',     490.00,  4000.00,  'IndiGo');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (105, 'Mumbai',    'Delhi',      1400.00, 8500.00,  'Air India');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (106, 'Kolkata',   'Chennai',    1670.00, 9200.00,  'Vistara');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (107, 'Delhi',     'Hyderabad',  750.00,  5500.00,  'SpiceJet');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (108, 'Bangalore', 'Kolkata',    1900.00, 11000.00, 'IndiGo');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (109, 'Nagpur',    'Delhi',      900.00,  6800.00,  'Air India');

INSERT INTO AIRLINE_ROUTES (route_id, origin, destination, distance, fare, airline)
VALUES (110, 'Pune',      'Chennai',    1150.00, 7500.00,  'SpiceJet');

SELECT * FROM AIRLINE_ROUTES;


-- ================================================
-- STORED PROCEDURE: adjust_airfare
-- Adjusts fare of a route based on its distance:
--   distance  < 500          => fare set to 190.98
--   distance BETWEEN 501-1000 => fare set to 876.00
--   distance  > 1000         => fare not updated
-- ================================================

CREATE OR REPLACE PROCEDURE adjust_airfare (
    p_route IN NUMBER
)
IS
    v_distance AIRLINE_ROUTES.distance%TYPE;
    v_new_fare AIRLINE_ROUTES.fare%TYPE;
BEGIN
    -- Fetch distance for the given route
    SELECT distance
    INTO v_distance
    FROM AIRLINE_ROUTES
    WHERE route_id = p_route;

    -- Apply fare conditions based on distance
    IF v_distance < 500 THEN
        v_new_fare := 190.98;
        UPDATE AIRLINE_ROUTES
        SET fare = v_new_fare
        WHERE route_id = p_route;
        DBMS_OUTPUT.PUT_LINE('Route ID    : ' || p_route);
        DBMS_OUTPUT.PUT_LINE('Distance    : ' || v_distance || ' km (< 500)');
        DBMS_OUTPUT.PUT_LINE('Fare updated to : ' || v_new_fare);

    ELSIF v_distance BETWEEN 501 AND 1000 THEN
        v_new_fare := 876;
        UPDATE AIRLINE_ROUTES
        SET fare = v_new_fare
        WHERE route_id = p_route;
        DBMS_OUTPUT.PUT_LINE('Route ID    : ' || p_route);
        DBMS_OUTPUT.PUT_LINE('Distance    : ' || v_distance || ' km (501-1000)');
        DBMS_OUTPUT.PUT_LINE('Fare updated to : ' || v_new_fare);

    ELSE
        DBMS_OUTPUT.PUT_LINE('Route ID    : ' || p_route);
        DBMS_OUTPUT.PUT_LINE('Distance    : ' || v_distance || ' km (> 1000)');
        DBMS_OUTPUT.PUT_LINE('Distance greater than 1000, fare not updated.');
    END IF;

    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: Route ID ' || p_route || ' not found.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
END;
/


-- ================================================
-- TEST CASES: Execute the Procedure
-- ================================================

DECLARE
BEGIN
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TEST CASE 1: Distance < 500 km');
    DBMS_OUTPUT.PUT_LINE(' Route 101 | Mumbai to Pune | 150 km');
    DBMS_OUTPUT.PUT_LINE('========================================');
    adjust_airfare(101);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TEST CASE 2: Distance < 500 km');
    DBMS_OUTPUT.PUT_LINE(' Route 103 | Chennai to Bangalore | 350 km');
    DBMS_OUTPUT.PUT_LINE('========================================');
    adjust_airfare(103);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TEST CASE 3: Distance BETWEEN 501-1000 km');
    DBMS_OUTPUT.PUT_LINE(' Route 107 | Delhi to Hyderabad | 750 km');
    DBMS_OUTPUT.PUT_LINE('========================================');
    adjust_airfare(107);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TEST CASE 4: Distance BETWEEN 501-1000 km');
    DBMS_OUTPUT.PUT_LINE(' Route 109 | Nagpur to Delhi | 900 km');
    DBMS_OUTPUT.PUT_LINE('========================================');
    adjust_airfare(109);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TEST CASE 5: Distance > 1000 km');
    DBMS_OUTPUT.PUT_LINE(' Route 105 | Mumbai to Delhi | 1400 km');
    DBMS_OUTPUT.PUT_LINE('========================================');
    adjust_airfare(105);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TEST CASE 6: Distance > 1000 km');
    DBMS_OUTPUT.PUT_LINE(' Route 108 | Bangalore to Kolkata | 1900 km');
    DBMS_OUTPUT.PUT_LINE('========================================');
    adjust_airfare(108);

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========================================');
    DBMS_OUTPUT.PUT_LINE(' TEST CASE 7: Invalid Route ID');
    DBMS_OUTPUT.PUT_LINE(' Route 999 does not exist');
    DBMS_OUTPUT.PUT_LINE('========================================');
    adjust_airfare(999);

END;
/


-- ================================================
-- VIEW UPDATED FARE TABLE
-- ================================================

SELECT route_id, origin, destination, distance, fare, airline
FROM AIRLINE_ROUTES;
