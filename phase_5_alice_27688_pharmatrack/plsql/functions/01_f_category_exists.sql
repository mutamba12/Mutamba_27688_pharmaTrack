SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL(
  2      'FUNCTION',
  3      'F_CATEGORY_EXISTS',
  4      'ALICE_ADMIN'
  5  )
  6  FROM DUAL;

  CREATE OR REPLACE EDITIONABLE FUNCTION "ALICE_ADMIN"."F_CATEGORY_EXISTS" (
    P_CATEGORY_CODE IN ATC_CATEGORY.CATEGORY_CODE%TYPE
)
RETURN NUMBER
IS
    V_COUNT NUMBER;
BEGIN
    IF P_CATEGORY_CODE IS NULL THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Category code cannot be NULL.'
        );
    END IF;

    SELECT COUNT(*)
    INTO V_COUNT
    FROM ATC_CATEGORY
    WHERE CATEGORY_CODE = UPPER(TRIM(P_CATEGORY_CODE));

    IF V_COUNT > 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;

EXCEPTION
    WHEN VALUE_ERROR THEN
        RAISE_APPLICATION_ERROR(
            -20002,
            'Invalid category code format.'
        );

    WHEN OTHERS THEN
        IF SQLCODE BETWEEN -20099 AND -20000 THEN
            RAISE;
        ELSE
            RAISE_APPLICATION_ERROR(
                -20003,
                'Category validation failed: ' || SQLERRM
            );
        END IF;
END F_CATEGORY_EXISTS;

SQL> 
SQL> SPOOL OFF
