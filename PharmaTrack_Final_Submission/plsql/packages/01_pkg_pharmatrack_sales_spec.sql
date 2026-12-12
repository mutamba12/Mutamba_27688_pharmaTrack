SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL(
  2      'PACKAGE',
  3      'PKG_PHARMATRACK_SALES',
  4      'ALICE_ADMIN'
  5  )
  6  FROM DUAL;

  CREATE OR REPLACE EDITIONABLE PACKAGE "ALICE_ADMIN"."PKG_PHARMATRACK_SALES" AS

    -- Public functions
    FUNCTION F_CATEGORY_EXISTS (
        P_CATEGORY_CODE IN ATC_CATEGORY.CATEGORY_CODE%TYPE
    ) RETURN NUMBER;

    FUNCTION F_GET_DAILY_TOTAL (
        P_SALES_DATE IN SALES_DATE.SALES_DATE%TYPE
    ) RETURN NUMBER;

    FUNCTION F_GET_CATEGORY_TOTAL (
        P_CATEGORY_CODE IN ATC_CATEGORY.CATEGORY_CODE%TYPE
    ) RETURN NUMBER;

    FUNCTION F_GET_MONTHLY_TOTAL (
        P_MONTH_NO IN CALENDAR_MONTH.MONTH_NO%TYPE,
        P_YEAR_ID  IN CALENDAR_YEAR.YEAR_ID%TYPE
    ) RETURN NUMBER;

    -- Public procedures
    PROCEDURE PRC_ADD_DAILY_SALE (
        P_SALES_DATE     IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
        P_CATEGORY_CODE  IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
        P_SALES_QUANTITY IN DAILY_CATEGORY_SALES.SALES_QUANTITY%TYPE,
        P_RESULT         OUT VARCHAR2
    );

    PROCEDURE PRC_UPDATE_DAILY_SALE (
        P_SALES_DATE     IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
        P_CATEGORY_CODE  IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
        P_SALES_QUANTITY IN OUT DAILY_CATEGORY_SALES.SALES_QUANTITY%TYPE,
        P_ROWS_UPDATED   OUT NUMBER
    );

    PROCEDURE PRC_DELETE_DAILY_SALE (
        P_SALES_DATE    IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
        P_CATEGORY_CODE IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
        P_ROWS_DELETED  OUT NUMBER
    );

    PROCEDURE PRC_BUILD_CATEGORY_SNAPSHOT (
        P_ROWS_INSERTED OUT NUMBER
    );

END PKG_PHARMATRACK_SALES;
CREATE OR REPLACE EDITIONABLE PACKAGE BODY "ALICE_ADMIN"."PKG_PHARMATRACK_SALES" AS

    --------------------------------------------------
    -- PRIVATE PROCEDURE
    -- Validates sales input.
    --------------------------------------------------
    PROCEDURE PRC_VALIDATE_SALE_INPUT (
        P_SALES_DATE     IN DATE,
        P_CATEGORY_CODE  IN VARCHAR2,
        P_SALES_QUANTITY IN NUMBER
    )
    IS
        V_COUNT NUMBER;
    BEGIN
        IF P_SALES_DATE IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20100,
                'Sales date cannot be NULL.'
            );
        END IF;

        IF P_CATEGORY_CODE IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20101,
                'Category code cannot be NULL.'
            );
        END IF;

        IF P_SALES_QUANTITY IS NULL OR P_SALES_QUANTITY < 0 THEN
            RAISE_APPLICATION_ERROR(
                -20102,
                'Sales quantity must be zero or greater.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM SALES_DATE
        WHERE SALES_DATE = TRUNC(P_SALES_DATE);

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20103,
                'Sales date does not exist.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM ATC_CATEGORY
        WHERE CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20104,
                'ATC category does not exist.'
            );
        END IF;

    EXCEPTION
        WHEN VALUE_ERROR THEN
            RAISE_APPLICATION_ERROR(
                -20105,
                'Invalid sales input format.'
            );

        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20106,
                    'Private validation failed: ' || SQLERRM
                );
            END IF;
    END PRC_VALIDATE_SALE_INPUT;


    --------------------------------------------------
    -- FUNCTION 1: CATEGORY EXISTS
    --------------------------------------------------
    FUNCTION F_CATEGORY_EXISTS (
        P_CATEGORY_CODE IN ATC_CATEGORY.CATEGORY_CODE%TYPE
    )
    RETURN NUMBER
    IS
        V_COUNT NUMBER;
    BEGIN
        IF P_CATEGORY_CODE IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20110,
                'Category code cannot be NULL.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM ATC_CATEGORY
        WHERE CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

        IF V_COUNT > 0 THEN
            RETURN 1;
        END IF;

        RETURN 0;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20111,
                    'Category existence check failed: ' || SQLERRM
                );
            END IF;
    END F_CATEGORY_EXISTS;


    --------------------------------------------------
    -- FUNCTION 2: DAILY TOTAL
    --------------------------------------------------
    FUNCTION F_GET_DAILY_TOTAL (
        P_SALES_DATE IN SALES_DATE.SALES_DATE%TYPE
    )
    RETURN NUMBER
    IS
        V_TOTAL NUMBER;
        V_COUNT NUMBER;
    BEGIN
        IF P_SALES_DATE IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20112,
                'Sales date cannot be NULL.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM SALES_DATE
        WHERE SALES_DATE = TRUNC(P_SALES_DATE);

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20113,
                'Sales date does not exist.'
            );
        END IF;

        SELECT NVL(SUM(SALES_QUANTITY), 0)
        INTO V_TOTAL
        FROM DAILY_CATEGORY_SALES
        WHERE SALES_DATE = TRUNC(P_SALES_DATE);

        RETURN V_TOTAL;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20114,
                    'Daily total calculation failed: ' || SQLERRM
                );
            END IF;
    END F_GET_DAILY_TOTAL;


    --------------------------------------------------
    -- FUNCTION 3: CATEGORY TOTAL
    --------------------------------------------------
    FUNCTION F_GET_CATEGORY_TOTAL (
        P_CATEGORY_CODE IN ATC_CATEGORY.CATEGORY_CODE%TYPE
    )
    RETURN NUMBER
    IS
        V_TOTAL NUMBER;
    BEGIN
        IF F_CATEGORY_EXISTS(P_CATEGORY_CODE) = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20115,
                'ATC category does not exist.'
            );
        END IF;

        SELECT NVL(SUM(SALES_QUANTITY), 0)
        INTO V_TOTAL
        FROM DAILY_CATEGORY_SALES
        WHERE CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

        RETURN V_TOTAL;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20116,
                    'Category total calculation failed: ' || SQLERRM
                );
            END IF;
    END F_GET_CATEGORY_TOTAL;


    --------------------------------------------------
    -- FUNCTION 4: MONTHLY TOTAL
    --------------------------------------------------
    FUNCTION F_GET_MONTHLY_TOTAL (
        P_MONTH_NO IN CALENDAR_MONTH.MONTH_NO%TYPE,
        P_YEAR_ID  IN CALENDAR_YEAR.YEAR_ID%TYPE
    )
    RETURN NUMBER
    IS
        V_TOTAL NUMBER;
        V_COUNT NUMBER;
    BEGIN
        IF P_MONTH_NO IS NULL OR P_YEAR_ID IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20117,
                'Month and year cannot be NULL.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM CALENDAR_MONTH
        WHERE MONTH_NO = P_MONTH_NO;

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20118,
                'Month does not exist.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM CALENDAR_YEAR
        WHERE YEAR_ID = P_YEAR_ID;

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20119,
                'Year does not exist.'
            );
        END IF;

        SELECT NVL(SUM(D.SALES_QUANTITY), 0)
        INTO V_TOTAL
        FROM DAILY_CATEGORY_SALES D
        JOIN SALES_DATE S
            ON D.SALES_DATE = S.SALES_DATE
        WHERE S.MONTH_NO = P_MONTH_NO
          AND S.YEAR_ID = P_YEAR_ID;

        RETURN V_TOTAL;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20120,
                    'Monthly total calculation failed: ' || SQLERRM
                );
            END IF;
    END F_GET_MONTHLY_TOTAL;


    --------------------------------------------------
    -- PROCEDURE 1: ADD DAILY SALE
    --------------------------------------------------
    PROCEDURE PRC_ADD_DAILY_SALE (
        P_SALES_DATE     IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
        P_CATEGORY_CODE  IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
        P_SALES_QUANTITY IN DAILY_CATEGORY_SALES.SALES_QUANTITY%TYPE,
        P_RESULT         OUT VARCHAR2
    )
    IS
        V_COUNT NUMBER;
    BEGIN
        PRC_VALIDATE_SALE_INPUT(
            P_SALES_DATE,
            P_CATEGORY_CODE,
            P_SALES_QUANTITY
        );

        SELECT COUNT(*)
        INTO V_COUNT
        FROM DAILY_CATEGORY_SALES
        WHERE SALES_DATE = TRUNC(P_SALES_DATE)
          AND CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

        IF V_COUNT > 0 THEN
            RAISE_APPLICATION_ERROR(
                -20121,
                'Sales record already exists.'
            );
        END IF;

        INSERT INTO DAILY_CATEGORY_SALES (
            SALES_DATE,
            CATEGORY_CODE,
            SALES_QUANTITY
        )
        VALUES (
            TRUNC(P_SALES_DATE),
            UPPER(TRIM(P_CATEGORY_CODE)),
            P_SALES_QUANTITY
        );

        P_RESULT := 'Daily sales record inserted successfully.';

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20122,
                    'Package add sale failed: ' || SQLERRM
                );
            END IF;
    END PRC_ADD_DAILY_SALE;


    --------------------------------------------------
    -- PROCEDURE 2: UPDATE DAILY SALE
    --------------------------------------------------
    PROCEDURE PRC_UPDATE_DAILY_SALE (
        P_SALES_DATE     IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
        P_CATEGORY_CODE  IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
        P_SALES_QUANTITY IN OUT DAILY_CATEGORY_SALES.SALES_QUANTITY%TYPE,
        P_ROWS_UPDATED   OUT NUMBER
    )
    IS
        V_OLD_QUANTITY NUMBER;
    BEGIN
        P_ROWS_UPDATED := 0;

        IF P_SALES_QUANTITY IS NULL OR P_SALES_QUANTITY < 0 THEN
            RAISE_APPLICATION_ERROR(
                -20123,
                'Invalid new sales quantity.'
            );
        END IF;

        SELECT SALES_QUANTITY
        INTO V_OLD_QUANTITY
        FROM DAILY_CATEGORY_SALES
        WHERE SALES_DATE = TRUNC(P_SALES_DATE)
          AND CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE))
        FOR UPDATE;

        UPDATE DAILY_CATEGORY_SALES
        SET SALES_QUANTITY = P_SALES_QUANTITY
        WHERE SALES_DATE = TRUNC(P_SALES_DATE)
          AND CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

        P_ROWS_UPDATED := SQL%ROWCOUNT;
        P_SALES_QUANTITY := V_OLD_QUANTITY;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20124,
                'Sales record does not exist.'
            );

        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20125,
                    'Package update sale failed: ' || SQLERRM
                );
            END IF;
    END PRC_UPDATE_DAILY_SALE;


    --------------------------------------------------
    -- PROCEDURE 3: DELETE DAILY SALE
    --------------------------------------------------
    PROCEDURE PRC_DELETE_DAILY_SALE (
        P_SALES_DATE    IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
        P_CATEGORY_CODE IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
        P_ROWS_DELETED  OUT NUMBER
    )
    IS
    BEGIN
        P_ROWS_DELETED := 0;

        DELETE FROM DAILY_CATEGORY_SALES
        WHERE SALES_DATE = TRUNC(P_SALES_DATE)
          AND CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

        P_ROWS_DELETED := SQL%ROWCOUNT;

        IF P_ROWS_DELETED = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20126,
                'Sales record does not exist.'
            );
        END IF;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20199 AND -20100 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20127,
                    'Package delete sale failed: ' || SQLERRM
                );
            END IF;
    END PRC_DELETE_DAILY_SALE;


    --------------------------------------------------
    -- PROCEDURE 4: BUILD CATEGORY SNAPSHOT
    --------------------------------------------------
    PROCEDURE PRC_BUILD_CATEGORY_SNAPSHOT (
        P_ROWS_INSERTED OUT NUMBER
    )
    IS
        CURSOR C_CATEGORY_SUMMARY IS
            SELECT
                C.CATEGORY_CODE,
                NVL(SUM(D.SALES_QUANTITY), 0) AS TOTAL_SALES,
                NVL(AVG(D.SALES_QUANTITY), 0) AS AVERAGE_SALES,
                COUNT(D.SALES_DATE) AS RECORD_COUNT
            FROM ATC_CATEGORY C
            LEFT JOIN DAILY_CATEGORY_SALES D
                ON C.CATEGORY_CODE = D.CATEGORY_CODE
            GROUP BY C.CATEGORY_CODE
            ORDER BY C.CATEGORY_CODE;

        TYPE T_SNAPSHOT_TABLE IS TABLE OF
            C_CATEGORY_SUMMARY%ROWTYPE
            INDEX BY PLS_INTEGER;

        V_DATA T_SNAPSHOT_TABLE;
    BEGIN
        P_ROWS_INSERTED := 0;

        SAVEPOINT PKG_SNAPSHOT_SAVEPOINT;

        DELETE FROM PHASE_V_CATEGORY_SNAPSHOT
        WHERE TRUNC(SNAPSHOT_DATE) = TRUNC(SYSDATE);

        OPEN C_CATEGORY_SUMMARY;

        LOOP
            FETCH C_CATEGORY_SUMMARY
            BULK COLLECT INTO V_DATA
            LIMIT 100;

            EXIT WHEN V_DATA.COUNT = 0;

            FORALL I IN 1 .. V_DATA.COUNT
                INSERT INTO PHASE_V_CATEGORY_SNAPSHOT (
                    CATEGORY_CODE,
                    TOTAL_SALES,
                    AVERAGE_SALES,
                    RECORD_COUNT
                )
                VALUES (
                    V_DATA(I).CATEGORY_CODE,
                    V_DATA(I).TOTAL_SALES,
                    V_DATA(I).AVERAGE_SALES,
                    V_DATA(I).RECORD_COUNT
                );

            P_ROWS_INSERTED :=
                P_ROWS_INSERTED + SQL%ROWCOUNT;
        END LOOP;

        CLOSE C_CATEGORY_SUMMARY;

    EXCEPTION
        WHEN OTHERS THEN
            IF C_CATEGORY_SUMMARY%ISOPEN THEN
                CLOSE C_CATEGORY_SUMMARY;
            END IF;

            ROLLBACK TO PKG_SNAPSHOT_SAVEPOINT;

            RAISE_APPLICATION_ERROR(
                -20128,
                'Package snapshot failed: ' || SQLERRM
            );
    END PRC_BUILD_CATEGORY_SNAPSHOT;

END PKG_PHARMATRACK_SALES;

SQL> 
SQL> SPOOL OFF
