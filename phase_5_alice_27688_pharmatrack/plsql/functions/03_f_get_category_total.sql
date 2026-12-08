SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL(
  2      'FUNCTION',
  3      'F_GET_CATEGORY_TOTAL',
  4      'ALICE_ADMIN'
  5  )
  6  FROM DUAL;

  CREATE OR REPLACE EDITIONABLE FUNCTION "ALICE_ADMIN"."F_GET_CATEGORY_TOTAL" (
    P_CATEGORY_CODE IN ATC_CATEGORY.CATEGORY_CODE%TYPE
)
RETURN NUMBER
IS
    V_TOTAL NUMBER;
BEGIN
    IF P_CATEGORY_CODE IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20008,
            'Category code cannot be NULL.'
        );
    END IF;

    IF F_CATEGORY_EXISTS(P_CATEGORY_CODE) = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20009,
            'The specified ATC category does not exist.'
        );
    END IF;

    SELECT NVL(SUM(SALES_QUANTITY), 0)
    INTO V_TOTAL
    FROM DAILY_CATEGORY_SALES
    WHERE CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

    RETURN V_TOTAL;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20010,
            'Invalid category code format.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20011,
                'Category sales calculation failed: ' || SQLERRM
            );
        END IF;
END F_GET_CATEGORY_TOTAL;

SQL> 
SQL> SPOOL OFF
