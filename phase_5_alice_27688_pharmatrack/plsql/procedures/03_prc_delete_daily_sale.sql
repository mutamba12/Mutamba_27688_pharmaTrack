SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL(
  2      'PROCEDURE',
  3      'PRC_DELETE_DAILY_SALE',
  4      'ALICE_ADMIN'
  5  )
  6  FROM DUAL;

  CREATE OR REPLACE EDITIONABLE PROCEDURE "ALICE_ADMIN"."PRC_DELETE_DAILY_SALE" (
    P_SALES_DATE    IN DAILY_CATEGORY_SALES.SALES_DATE%TYPE,
    P_CATEGORY_CODE IN DAILY_CATEGORY_SALES.CATEGORY_CODE%TYPE,
    P_ROWS_DELETED  OUT NUMBER
)
IS
BEGIN
    P_ROWS_DELETED := 0;

    IF P_SALES_DATE IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20040,
            'Sales date cannot be NULL.'
        );
    END IF;

    IF P_CATEGORY_CODE IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20041,
            'Category code cannot be NULL.'
        );
    END IF;

    IF F_CATEGORY_EXISTS(P_CATEGORY_CODE) = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20042,
            'The specified ATC category does not exist.'
        );
    END IF;

    DELETE FROM DAILY_CATEGORY_SALES
    WHERE SALES_DATE = TRUNC(P_SALES_DATE)
      AND CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

    P_ROWS_DELETED := SQL%ROWCOUNT;

    IF P_ROWS_DELETED = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20043,
            'No sales record exists for the specified date and category.'
        );
    END IF;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20044,
            'Invalid sales data format.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20045,
                'Deleting daily sales failed: ' || SQLERRM
            );
        END IF;
END PRC_DELETE_DAILY_SALE;

SQL> 
SQL> SPOOL OFF
