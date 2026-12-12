
-- Student Name: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Project: PharmaTrack - Pharmacy Inventory and Expiry Monitoring System
-- Phase VI: Audit and Restriction Triggers

-- SIMPLE TRIGGER 1: Audit permitted INSERT statements
CREATE OR REPLACE TRIGGER STRG_DCS_AUDIT_INSERT
AFTER INSERT ON DAILY_CATEGORY_SALES
BEGIN
    PRC_LOG_PHARMATRACK_AUDIT(
        'INSERT',
        'ALLOWED',
        'INSERT permitted by weekday and holiday policy.'
    );
END;
/

-- SIMPLE TRIGGER 2: Audit permitted UPDATE statements
CREATE OR REPLACE TRIGGER STRG_DCS_AUDIT_UPDATE
AFTER UPDATE ON DAILY_CATEGORY_SALES
BEGIN
    PRC_LOG_PHARMATRACK_AUDIT(
        'UPDATE',
        'ALLOWED',
        'UPDATE permitted by weekday and holiday policy.'
    );
END;
/

-- SIMPLE TRIGGER 3: Audit permitted DELETE statements
CREATE OR REPLACE TRIGGER STRG_DCS_AUDIT_DELETE
AFTER DELETE ON DAILY_CATEGORY_SALES
BEGIN
    PRC_LOG_PHARMATRACK_AUDIT(
        'DELETE',
        'ALLOWED',
        'DELETE permitted by weekday and holiday policy.'
    );
END;
/

-- COMPOUND TRIGGER: Block DML on weekdays and public holidays
CREATE OR REPLACE TRIGGER CTRG_DCS_DAY_RESTRICTION
FOR INSERT OR UPDATE OR DELETE ON DAILY_CATEGORY_SALES
COMPOUND TRIGGER

    BEFORE STATEMENT IS
        V_OPERATION VARCHAR2(10);
        V_CHECK_DATE DATE;
    BEGIN
        IF INSERTING THEN
            V_OPERATION := 'INSERT';
        ELSIF UPDATING THEN
            V_OPERATION := 'UPDATE';
        ELSIF DELETING THEN
            V_OPERATION := 'DELETE';
        END IF;

        V_CHECK_DATE :=
            PKG_PHARMATRACK_TEST_CLOCK.GET_EFFECTIVE_DATE();

        IF F_IS_RESTRICTED_DAY(V_CHECK_DATE) = 'Y' THEN

            PRC_LOG_PHARMATRACK_AUDIT(
                V_OPERATION,
                'DENIED',
                'DML rejected: changes are not permitted on weekdays or public holidays.'
            );

            RAISE_APPLICATION_ERROR(
                -20051,
                'PharmaTrack restriction: INSERT, UPDATE and DELETE are not permitted on weekdays or public holidays.'
            );
        END IF;
    END BEFORE STATEMENT;

END CTRG_DCS_DAY_RESTRICTION;
/

SHOW ERRORS TRIGGER STRG_DCS_AUDIT_INSERT;
SHOW ERRORS TRIGGER STRG_DCS_AUDIT_UPDATE;
SHOW ERRORS TRIGGER STRG_DCS_AUDIT_DELETE;
SHOW ERRORS TRIGGER CTRG_DCS_DAY_RESTRICTION;
