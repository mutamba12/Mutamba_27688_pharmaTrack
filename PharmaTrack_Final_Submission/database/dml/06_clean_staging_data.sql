
-- ============================================================
-- Project: PharmaTrack
-- Student: Alice Mutamba
-- Student ID: 27688
-- Group: B
-- Script: 06_clean_staging_data.sql
-- Purpose: Clean and validate staging data
-- ============================================================

SET SERVEROUTPUT ON;
SET DEFINE OFF;

-- Step 1: Preserve weekday values from the old staging layout.
UPDATE STG_SALESDAILY
SET WEEKDAY_NAME = TRIM(RAW_INDEX)
WHERE WEEKDAY_NAME IS NULL
  AND UPPER(TRIM(RAW_INDEX)) IN
      ('MONDAY', 'TUESDAY', 'WEDNESDAY',
       'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY');

-- Step 2: Validate staging dates.
DECLARE
    v_invalid_dates NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_invalid_dates
    FROM STG_SALESDAILY
    WHERE DATUM IS NULL
       OR VALIDATE_CONVERSION(
              TRIM(DATUM) AS DATE,
              'MM/DD/YYYY'
          ) = 0;

    IF v_invalid_dates > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20061,
            'Invalid or missing dates found: ' || v_invalid_dates
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('Date validation passed.');
END;
/

-- Step 3: Check that weekday names match their dates.
DECLARE
    v_invalid_weekdays NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_invalid_weekdays
    FROM STG_SALESDAILY
    WHERE WEEKDAY_NAME IS NULL
       OR UPPER(TRIM(WEEKDAY_NAME)) <>
          UPPER(TRIM(
              TO_CHAR(
                  TO_DATE(TRIM(DATUM), 'MM/DD/YYYY'),
                  'FMDay',
                  'NLS_DATE_LANGUAGE=ENGLISH'
              )
          ));

    IF v_invalid_weekdays > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20062,
            'Invalid or mismatched weekday names: ' ||
            v_invalid_weekdays
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('Weekday validation passed.');
END;
/

-- Step 4: Assign sequential row numbers where RAW_INDEX is empty.
MERGE INTO STG_SALESDAILY s
USING (
    SELECT ROWID AS rid,
           ROW_NUMBER() OVER (
               ORDER BY TO_DATE(TRIM(DATUM), 'MM/DD/YYYY')
           ) AS rn
    FROM STG_SALESDAILY
) x
ON (s.ROWID = x.rid)

WHEN MATCHED THEN
    UPDATE SET s.RAW_INDEX = TO_CHAR(x.rn)
    WHERE s.RAW_INDEX IS NULL
       OR UPPER(TRIM(s.RAW_INDEX)) IN
          ('MONDAY', 'TUESDAY', 'WEDNESDAY',
           'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY');
-- Step 5: Display cleaning results.
SELECT
    COUNT(*) AS TOTAL_STAGING_ROWS,
    COUNT(RAW_INDEX) AS ROWS_WITH_INDEX,
    COUNT(WEEKDAY_NAME) AS ROWS_WITH_WEEKDAY,
    COUNT(DISTINCT TRIM(DATUM)) AS DISTINCT_DATES
FROM STG_SALESDAILY;

-- Step 6: Check for missing category values.
SELECT
    COUNT(*) AS ROWS_WITH_MISSING_CATEGORY_VALUES
FROM STG_SALESDAILY
WHERE M01AB IS NULL
   OR M01AE IS NULL
   OR N02BA IS NULL
   OR N02BE IS NULL
   OR N05B IS NULL
   OR N05C IS NULL
   OR R03 IS NULL
   OR R06 IS NULL;

-- Do not commit automatically.
-- Review the results before deciding whether to COMMIT.
