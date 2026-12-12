
-- Student Name: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Project: PharmaTrack - Pharmacy Inventory and Expiry Monitoring System
-- Phase VI: Controlled Test Clock

CREATE OR REPLACE PACKAGE PKG_PHARMATRACK_TEST_CLOCK AS

    PROCEDURE SET_TEST_DATE(P_DATE IN DATE);

    PROCEDURE CLEAR_TEST_DATE;

    FUNCTION GET_EFFECTIVE_DATE
        RETURN DATE;

END PKG_PHARMATRACK_TEST_CLOCK;
/

CREATE OR REPLACE PACKAGE BODY PKG_PHARMATRACK_TEST_CLOCK AS

    G_TEST_DATE DATE := NULL;

    PROCEDURE SET_TEST_DATE(P_DATE IN DATE)
    IS
    BEGIN
        IF SYS_CONTEXT('USERENV', 'SESSION_USER') <> 'ALICE_ADMIN' THEN
            RAISE_APPLICATION_ERROR(
                -20060,
                'Only ALICE_ADMIN can set the test date.'
            );
        END IF;

        IF P_DATE IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20061,
                'Test date cannot be NULL.'
            );
        END IF;

        G_TEST_DATE := TRUNC(P_DATE);
    END SET_TEST_DATE;

    PROCEDURE CLEAR_TEST_DATE
    IS
    BEGIN
        G_TEST_DATE := NULL;
    END CLEAR_TEST_DATE;

    FUNCTION GET_EFFECTIVE_DATE
        RETURN DATE
    IS
    BEGIN
        RETURN NVL(G_TEST_DATE, TRUNC(SYSDATE));
    END GET_EFFECTIVE_DATE;

END PKG_PHARMATRACK_TEST_CLOCK;
/

SHOW ERRORS PACKAGE PKG_PHARMATRACK_TEST_CLOCK;
SHOW ERRORS PACKAGE BODY PKG_PHARMATRACK_TEST_CLOCK;
