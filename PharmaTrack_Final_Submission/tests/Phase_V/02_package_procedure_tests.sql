-- ============================================================
-- Student: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Course: INSY 8311 - Database Development with PL/SQL
-- Project: PharmaTrack
-- PDB: B_27688_ALICE_PHARMATRACK_DB
-- Script: 02_package_procedure_tests.sql
-- Purpose: Test package procedures and transaction control
-- ============================================================

SET SERVEROUTPUT ON;

PROMPT ==========================================
PROMPT PHASE V - PACKAGE PROCEDURE TESTS
PROMPT ==========================================

-- TEST 1: Update an existing daily sales record.
-- The SAVEPOINT and ROLLBACK preserve the original data.
SAVEPOINT BEFORE_UPDATE_TEST;

DECLARE
    V_QUANTITY DAILY_CATEGORY_SALES.SALES_QUANTITY%TYPE := 999;
    V_ROWS NUMBER;
BEGIN
    PKG_PHARMATRACK_SALES.PRC_UPDATE_DAILY_SALE(
        DATE '2019-10-08',
        'M01AB',
        V_QUANTITY,
        V_ROWS
    );

    DBMS_OUTPUT.PUT_LINE('Rows updated: ' || V_ROWS);
    DBMS_OUTPUT.PUT_LINE('Previous quantity: ' || V_QUANTITY);
END;
/

ROLLBACK TO BEFORE_UPDATE_TEST;

-- TEST 2: Delete an existing daily sales record.
-- Rollback restores the deleted record.
SAVEPOINT BEFORE_DELETE_TEST;

DECLARE
    V_ROWS NUMBER;
BEGIN
    PKG_PHARMATRACK_SALES.PRC_DELETE_DAILY_SALE(
        DATE '2019-10-08',
        'M01AB',
        V_ROWS
    );

    DBMS_OUTPUT.PUT_LINE('Rows deleted: ' || V_ROWS);
END;
/

ROLLBACK TO BEFORE_DELETE_TEST;

-- TEST 3: Reject a duplicate daily sales record.
BEGIN
    DECLARE
        V_RESULT VARCHAR2(200);
    BEGIN
        PKG_PHARMATRACK_SALES.PRC_ADD_DAILY_SALE(
            DATE '2019-10-08',
            'M01AB',
            100,
            V_RESULT
        );

        DBMS_OUTPUT.PUT_LINE('FAIL: Duplicate record was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20121 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Duplicate record rejected.');
            ELSE
                DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
            END IF;
    END;
END;
/

-- TEST 4: Reject an invalid category.
BEGIN
    DECLARE
        V_RESULT VARCHAR2(200);
    BEGIN
        PKG_PHARMATRACK_SALES.PRC_ADD_DAILY_SALE(
            DATE '2019-10-08',
            'XXXXX',
            100,
            V_RESULT
        );

        DBMS_OUTPUT.PUT_LINE('FAIL: Invalid category was accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20104 THEN
                DBMS_OUTPUT.PUT_LINE('PASS: Invalid category rejected.');
            ELSE
                DBMS_OUTPUT.PUT_LINE('UNEXPECTED ERROR: ' || SQLERRM);
            END IF;
    END;
END;
/

-- TEST 5: Build category snapshots and roll back the test.
SAVEPOINT BEFORE_SNAPSHOT_TEST;

DECLARE
    V_ROWS NUMBER;
BEGIN
    PKG_PHARMATRACK_SALES.PRC_BUILD_CATEGORY_SNAPSHOT(V_ROWS);

    DBMS_OUTPUT.PUT_LINE('Snapshot rows inserted: ' || V_ROWS);

    IF V_ROWS = 8 THEN
        DBMS_OUTPUT.PUT_LINE('PASS: Eight category snapshots created.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('CHECK: Expected 8 snapshot rows.');
    END IF;
END;
/

ROLLBACK TO BEFORE_SNAPSHOT_TEST;

PROMPT ==========================================
PROMPT PROCEDURE TESTS COMPLETED
PROMPT ==========================================

-- No COMMIT is issued. Test changes are rolled back.