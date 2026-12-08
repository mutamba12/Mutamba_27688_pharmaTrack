SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL(
  2      'FUNCTION',
  3      'F_GET_MONTHLY_TOTAL',
  4      'ALICE_ADMIN'
  5  )
  6  FROM DUAL;

  CREATE OR REPLACE EDITIONABLE FUNCTION "ALICE_ADMIN"."F_GET_MONTHLY_TOTAL" (
    P_MONTH_NO IN CALENDAR_MONTH.MONTH_NO%TYPE,
    P_YEAR_ID  IN CALENDAR_YEAR.YEAR_ID%TYPE
)
RETURN NUMBER
IS
    V_TOTAL NUMBER;
    V_COUNT NUMBER;
BEGIN
    IF P_MONTH_NO IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20012,
            'Month number cannot be NULL.'
        );
    END IF;

    IF P_YEAR_ID IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20013,
            'Year cannot be NULL.'
        );
    END IF;

    SELECT COUNT(*)
    INTO V_COUNT
    FROM CALENDAR_MONTH
    WHERE MONTH_NO = P_MONTH_NO;

    IF V_COUNT = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20014,
            'The specified month does not exist.'
        );
    END IF;

    SELECT COUNT(*)
    INTO V_COUNT
    FROM CALENDAR_YEAR
    WHERE YEAR_ID = P_YEAR_ID;

    IF V_COUNT = 0 THEN
        RAISE_APPLICATION_ERROR(
            -20015,
            'The specified year does not exist.'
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
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20016,
            'Invalid month or year value.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20017,
                'Monthly sales calculation failed: ' || SQLERRM
            );
        END IF;
END F_GET_MONTHLY_TOTAL;

SQL> 
SQL> SPOOL OFF
