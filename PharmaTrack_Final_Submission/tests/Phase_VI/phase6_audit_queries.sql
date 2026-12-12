
-- ============================================================
-- Student: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Project: PharmaTrack - Pharmacy Inventory and Expiry Monitoring System
-- Course: INSY 8311 Database Development with PL/SQL
-- File: phase6_audit_queries.sql
-- Purpose: Audit verification and Phase VI security checks
-- ============================================================

-- 1. Confirm current PDB
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS PDB_NAME
FROM DUAL;

-- 2. Display all audit records
SELECT
    AUDIT_ID,
    DB_USERNAME,
    EVENT_TIMESTAMP,
    TABLE_NAME,
    OPERATION_TYPE,
    RESULT,
    DETAILS
FROM PHARMATRACK_AUDIT_LOG
ORDER BY AUDIT_ID;

-- 3. Count allowed and denied operations
SELECT
    OPERATION_TYPE,
    RESULT,
    COUNT(*) AS TOTAL_ATTEMPTS
FROM PHARMATRACK_AUDIT_LOG
GROUP BY OPERATION_TYPE, RESULT
ORDER BY OPERATION_TYPE, RESULT;

-- 4. Audit summary by database user
SELECT
    DB_USERNAME,
    COUNT(*) AS TOTAL_ATTEMPTS,
    SUM(CASE WHEN RESULT = 'ALLOWED' THEN 1 ELSE 0 END)
        AS ALLOWED_ATTEMPTS,
    SUM(CASE WHEN RESULT = 'DENIED' THEN 1 ELSE 0 END)
        AS DENIED_ATTEMPTS
FROM PHARMATRACK_AUDIT_LOG
GROUP BY DB_USERNAME;

-- 5. Display denied operations only
SELECT
    AUDIT_ID,
    DB_USERNAME,
    EVENT_TIMESTAMP,
    OPERATION_TYPE,
    RESULT,
    DETAILS
FROM PHARMATRACK_AUDIT_LOG
WHERE RESULT = 'DENIED'
ORDER BY EVENT_TIMESTAMP DESC;

-- 6. Verify total sales records
SELECT COUNT(*) AS TOTAL_SALES_RECORDS
FROM DAILY_CATEGORY_SALES;
