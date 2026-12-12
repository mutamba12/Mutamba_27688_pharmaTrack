
/*
Student: Alice Mutamba
Student ID: 27688
Group: B
Project: PharmaTrack – Pharmacy Inventory and Expiry Monitoring System
Course: INSY 8311 – Database Development with PL/SQL
Script: 05_running_sales_total.sql
Purpose: Calculate cumulative daily sales using SUM() OVER.
PDB: B_27688_ALICE_PHARMATRACK_DB
*/

SELECT
    SALES_DATE,
    CATEGORY_CODE,
    SALES_QUANTITY,
    SUM(SALES_QUANTITY) OVER (
        PARTITION BY CATEGORY_CODE
        ORDER BY SALES_DATE
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RUNNING_TOTAL
FROM DAILY_CATEGORY_SALES
WHERE CATEGORY_CODE = 'N02BE'
  AND SALES_DATE BETWEEN DATE '2019-10-01' AND DATE '2019-10-08'
ORDER BY SALES_DATE;
