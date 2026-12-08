SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL(
  2      'PROCEDURE',
  3      'PRC_ADD_DAILY_SALE',
  4      'ALICE_ADMIN'
  5  )
  6  FROM DUAL;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "ALICE_ADMIN"."PRC_ADD_DAILY_SALE" (
    P_SALES_DATE     IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
    P_CATEGORY_CODE  IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
    P_SALES_QUANTITY IN DAILY_CATEGORY_SALES.SALES_QUANTITY%TYPE,
    P_RESULT         OUT VARCHAR2
)
IS
    V_COUNT NUMBER;
BEGIN
    IF P_SALES_DATE IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20020,
            'Sales date cannot be NULL.'
        );
    END IF;

    IF P_CATEGORY_CODE IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20021,
            'Category code cannot be NULL.'
        );
    END IF;

    IF P_SALES_QUANTITY IS NULL OR P_SALES_QUANTITY < 0 THEN
        RAISE_APPLICATION_ERROR(
            -20022,
            'Sales quantity must be zero or greater.'
        );
    END IF;

    SELECT COUNT(*)
    INTO V_COUNT
    FROM SALES_DATE
    WHERE SALES_DATE = TRUNC(P_SALES_DATE);

    IF V_COUNT = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20023,
            'The specified sales date does not exist.'
        );
    END IF;

    IF F_CATEGORY_EXISTS(P_CATEGORY_CODE) = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20024,
            'The specified ATC category does not exist.'
        );
    END IF;

    SELECT COUNT(*)
    INTO V_COUNT
    FROM DAILY_CATEGORY_SALES
    WHERE SALES_DATE = TRUNC(P_SALES_DATE)
      AND CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

    IF V_COUNT > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20025,
            'A sales record already exists for this date and category.'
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
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(
            -20025,
            'A sales record already exists for this date and category.'
        );

    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20026,
            'Invalid sales data format.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20027,
                'Adding daily sales failed: ' || SQLERRM
            );
        END IF;
END PRC_ADD_DAILY_SALE;

SQL> 
SQL> SPOOL OFF
