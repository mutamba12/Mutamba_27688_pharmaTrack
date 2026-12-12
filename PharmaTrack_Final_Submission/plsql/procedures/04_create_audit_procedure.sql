
-- Student Name: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Project: PharmaTrack - Pharmacy Inventory and Expiry Monitoring System
-- Phase VI: Autonomous Audit Logging Procedure

CREATE OR REPLACE PROCEDURE PRC_LOG_PHARMATRACK_AUDIT (
    P_OPERATION IN VARCHAR2,
    P_RESULT IN VARCHAR2,
    P_DETAILS IN VARCHAR2
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO PHARMATRACK_AUDIT_LOG (
        DB_USERNAME,
        EVENT_TIMESTAMP,
        TABLE_NAME,
        OPERATION_TYPE,
        RESULT,
        DETAILS
    )
    VALUES (
        SYS_CONTEXT('USERENV', 'SESSION_USER'),
        SYSTIMESTAMP,
        'DAILY_CATEGORY_SALES',
        UPPER(P_OPERATION),
        UPPER(P_RESULT),
        P_DETAILS
    );

    COMMIT;

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/
SHOW ERRORS PROCEDURE PRC_LOG_PHARMATRACK_AUDIT;
