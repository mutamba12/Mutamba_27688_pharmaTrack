
-- ============================================================
-- Project: PharmaTrack
-- Student: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Script: 07_load_normalized_tables.sql
-- Purpose: Load cleaned staging data into normalized tables
-- Database: Oracle 19c
-- ============================================================

WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
SET SERVEROUTPUT ON;
SET DEFINE OFF;
-- SAFETY CHECK: Validate staging data and empty target tables

DECLARE
    v_staging_rows NUMBER;
    v_missing_weekdays NUMBER;
    v_target_rows NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_staging_rows
    FROM STG_SALESDAILY;

    IF v_staging_rows <> 2106 THEN
        RAISE_APPLICATION_ERROR(
            -20071,
            'Expected 2106 staging rows. Found: ' || v_staging_rows
        );
    END IF;

    SELECT COUNT(*)
    INTO v_missing_weekdays
    FROM STG_SALESDAILY
    WHERE WEEKDAY_NAME IS NULL;

    IF v_missing_weekdays > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20072,
            'Run staging cleaning first. Missing weekdays: ' ||
            v_missing_weekdays
        );
    END IF;

    SELECT
        (SELECT COUNT(*) FROM CALENDAR_YEAR) +
        (SELECT COUNT(*) FROM CALENDAR_MONTH) +
        (SELECT COUNT(*) FROM ATC_CATEGORY) +
        (SELECT COUNT(*) FROM SALES_DATE) +
        (SELECT COUNT(*) FROM DAILY_CATEGORY_SALES)
    INTO v_target_rows
    FROM DUAL;

    IF v_target_rows > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20073,
            'Target tables are not empty. Loading cancelled.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Safety checks passed. Ready for fresh database loading.'
    );
END;
/
-- ------------------------------------------------------------
-- STEP 1: Load calendar years
-- ------------------------------------------------------------

INSERT INTO CALENDAR_YEAR (YEAR_ID)
SELECT DISTINCT TO_NUMBER(TRIM(YEAR_TEXT))
FROM STG_SALESDAILY
WHERE TRIM(YEAR_TEXT) IS NOT NULL;


-- ------------------------------------------------------------
-- STEP 2: Load calendar months
-- ------------------------------------------------------------

INSERT INTO CALENDAR_MONTH (MONTH_NO, MONTH_NAME)
SELECT DISTINCT
       TO_NUMBER(TRIM(MONTH_TEXT)),
       TO_CHAR(
           TO_DATE(TRIM(DATUM), 'MM/DD/YYYY'),
           'FMMonth',
           'NLS_DATE_LANGUAGE=ENGLISH'
       )
FROM STG_SALESDAILY
WHERE TRIM(MONTH_TEXT) IS NOT NULL;



-- ------------------------------------------------------------
-- STEP 3: Load ATC categories
-- ------------------------------------------------------------

INSERT INTO ATC_CATEGORY (CATEGORY_CODE)
SELECT 'M01AB' FROM DUAL UNION ALL
SELECT 'M01AE' FROM DUAL UNION ALL
SELECT 'N02BA' FROM DUAL UNION ALL
SELECT 'N02BE' FROM DUAL UNION ALL
SELECT 'N05B' FROM DUAL UNION ALL
SELECT 'N05C' FROM DUAL UNION ALL
SELECT 'R03' FROM DUAL UNION ALL
SELECT 'R06' FROM DUAL;



-- ------------------------------------------------------------
-- STEP 4: Load unique sales dates
-- ------------------------------------------------------------

INSERT INTO SALES_DATE (
    SALES_DATE,
    YEAR_ID,
    MONTH_NO,
    HOUR_SOURCE_VALUE,
    WEEKDAY_NAME
)
SELECT
    TO_DATE(TRIM(DATUM), 'MM/DD/YYYY'),
    TO_NUMBER(TRIM(YEAR_TEXT)),
    TO_NUMBER(TRIM(MONTH_TEXT)),
    TO_NUMBER(TRIM(HOUR_TEXT)),
    INITCAP(TRIM(WEEKDAY_NAME))
FROM STG_SALESDAILY;



-- ------------------------------------------------------------
-- STEP 5: Unpivot eight sales categories
-- ------------------------------------------------------------

INSERT INTO DAILY_CATEGORY_SALES (
    SALES_DATE,
    CATEGORY_CODE,
    SALES_QUANTITY
)
SELECT
    TO_DATE(TRIM(DATUM), 'MM/DD/YYYY'),
    CATEGORY_CODE,
    TO_NUMBER(
        TRIM(SALES_VALUE),
        '999999999999D999',
        'NLS_NUMERIC_CHARACTERS=''.,'''
    )
FROM STG_SALESDAILY
UNPIVOT (
    SALES_VALUE FOR CATEGORY_CODE IN (
        M01AB AS 'M01AB',
        M01AE AS 'M01AE',
        N02BA AS 'N02BA',
        N02BE AS 'N02BE',
        N05B AS 'N05B',
        N05C AS 'N05C',
        R03 AS 'R03',
        R06 AS 'R06'
    )
);



-- ------------------------------------------------------------
-- STEP 6: Verify loaded records
-- ------------------------------------------------------------

SELECT 'CALENDAR_YEAR' AS TABLE_NAME, COUNT(*) AS ROW_COUNT
FROM CALENDAR_YEAR
UNION ALL
SELECT 'CALENDAR_MONTH', COUNT(*) FROM CALENDAR_MONTH
UNION ALL
SELECT 'ATC_CATEGORY', COUNT(*) FROM ATC_CATEGORY
UNION ALL
SELECT 'SALES_DATE', COUNT(*) FROM SALES_DATE
UNION ALL
SELECT 'DAILY_CATEGORY_SALES', COUNT(*) FROM DAILY_CATEGORY_SALES;

-- ------------------------------------------------------------
-- STEP 7: Check invalid foreign key references
-- ------------------------------------------------------------

SELECT COUNT(*) AS INVALID_SALES_DATE_REFERENCES
FROM DAILY_CATEGORY_SALES d
WHERE NOT EXISTS (
    SELECT 1
    FROM SALES_DATE s
    WHERE s.SALES_DATE = d.SALES_DATE
);

SELECT COUNT(*) AS INVALID_CATEGORY_REFERENCES
FROM DAILY_CATEGORY_SALES d
WHERE NOT EXISTS (
    SELECT 1
    FROM ATC_CATEGORY c
    WHERE c.CATEGORY_CODE = d.CATEGORY_CODE
);

-- Review results before committing.
-- COMMIT;
