-- ============================================================
-- Student: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Course: INSY 8311 - Database Development with PL/SQL
-- Project: PharmaTrack
-- PDB: B_27688_ALICE_PHARMATRACK_DB
-- Script: 01_package_function_tests.sql
-- Purpose: Test package functions with valid and invalid inputs
-- ============================================================

SET SERVEROUTPUT ON;

PROMPT ==========================================
PROMPT PHASE V - PACKAGE FUNCTION TESTS
PROMPT ==========================================

-- TEST 1: Check whether an existing category exists.
DECLARE
    V_RESULT NUMBER;
BEGIN
    V_RESULT := PKG_PHARMATRACK_SALES.F_CATEGORY_EXISTS('N02BE');

    IF V_RESULT = 1 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: N02BE exists.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: Expected N02BE to exist.');
    END IF;
END;
/

-- TEST 2: Calculate daily sales for 08 October 2019.
DECLARE
    V_RESULT NUMBER;
BEGIN
    V_RESULT := PKG_PHARMATRACK_SALES.F_GET_DAILY_TOTAL(
        DATE '2019-10-08'
    );

    IF ABS(V_RESULT - 70.86) < 0.001 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Daily total = ' || V_RESULT);
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: Unexpected daily total = ' || V_RESULT);
    END IF;
END;
/

-- TEST 3: Calculate total sales for category N02BE.
DECLARE
    V_RESULT NUMBER;
BEGIN
    V_RESULT := PKG_PHARMATRACK_SALES.F_GET_CATEGORY_TOTAL('N02BE');

    IF ABS(V_RESULT - 63005.407) < 0.001 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: N02BE total = ' || V_RESULT);
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: Unexpected category total = ' || V_RESULT);
    END IF;
END;
/

-- TEST 4: Calculate October 2019 monthly sales.
DECLARE
    V_RESULT NUMBER;
BEGIN
    V_RESULT := PKG_PHARMATRACK_SALES.F_GET_MONTHLY_TOTAL(10, 2019);

    IF ABS(V_RESULT - 538.6) < 0.001 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: October 2019 total = ' || V_RESULT);
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL: Unexpected monthly total = ' || V_RESULT);
    END IF;
END;
/

-- TEST 5: Invalid category code.
BEGIN
    DECLARE
        V_RESULT NUMBER;
    BEGIN
        V_RESULT := PKG_PHARMATRACK_SALES.F_GET_CATEGORY_TOTAL('XXXXX');
        DBMS_OUTPUT.PUT_LINE('FAIL: Invalid category was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20115 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Invalid category rejected.');
            ELSE
                DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
            END IF;
    END;
END;
/

-- TEST 6: NULL category code.
BEGIN
    DECLARE
        V_RESULT NUMBER;
    BEGIN
        V_RESULT := PKG_PHARMATRACK_SALES.F_GET_CATEGORY_TOTAL(NULL);
        DBMS_OUTPUT.PUT_LINE('FAIL: NULL category was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20110 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: NULL category rejected.');
            ELSE
                DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
            END IF;
    END;
END;
/

PROMPT ==========================================
PROMPT FUNCTION TESTS COMPLETED
PROMPT ==========================================