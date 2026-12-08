SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL(
  2      'FUNCTION',
  3      'F_GET_DAILY_TOTAL',
  4      'ALICE_ADMIN'
  5  )
  6  FROM DUAL;

  CREATE OR REPLACE EDITIONABLE FUNCTION "ALICE_ADMIN"."F_GET_DAILY_TOTAL" (
    P_SALES_DATE IN SALES_DATE.SALES_DATE%TYPE
)
RETURN NUMBER
IS
    V_TOTAL NUMBER;
    V_DATE_EXISTS NUMBER;
BEGIN
    IF P_SALES_DATE IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Sales date cannot be NULL.'
        );
    END IF;

    SELECT COUNT(*)
    INTO V_DATE_EXISTS
    FROM SALES_DATE
    WHERE SALES_DATE = TRUNC(P_SALES_DATE);

    IF V_DATE_EXISTS = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'The specified sales date does not exist.'
        );
    END IF;

    SELECT NVL(SUM(SALES_QUANTITY), 0)
    INTO V_TOTAL
    FROM DAILY_CATEGORY_SALES
    WHERE SALES_DATE = TRUNC(P_SALES_DATE);

    RETURN V_TOTAL;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Invalid sales date value.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20007,
                'Daily sales calculation failed: ' || SQLERRM
            );
        END IF;
END F_GET_DAILY_TOTAL;

SQL> 
SQL> SPOOL OFF
