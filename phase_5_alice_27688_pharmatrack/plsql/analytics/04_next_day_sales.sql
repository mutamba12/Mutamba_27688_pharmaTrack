
/*
Student: Alice Mutamba
Student ID: 27688
Group: B
Project: PharmaTrack – Pharmacy Inventory and Expiry Monitoring System
Course: INSY 8311 – Database Development with PL/SQL
Script: 04_next_day_sales.sql
Purpose: Compare daily sales with next-day sales using LEAD().
PDB: B_27688_ALICE_PHARMATRACK_DB
*/

SELECT
    SALES_DATE,
    CATEGORY_CODE,
    SALES_QUANTITY,
    NEXT_DAY_SALES,
    NEXT_DAY_SALES - SALES_QUANTITY AS NEXT_DAY_DIFFERENCE
FROM (
    SELECT
        SALES_DATE,
        CATEGORY_CODE,
        SALES_QUANTITY,
        LEAD(SALES_QUANTITY) OVER (
            PARTITION BY CATEGORY_CODE
            ORDER BY SALES_DATE
        ) AS NEXT_DAY_SALES
    FROM DAILY_CATEGORY_SALES
    WHERE SALES_DATE BETWEEN DATE '2019-10-01'
                         AND DATE '2019-10-09'
)
WHERE SALES_DATE BETWEEN DATE '2019-10-01'
                     AND DATE '2019-10-08'
ORDER BY CATEGORY_CODE, SALES_DATE;

