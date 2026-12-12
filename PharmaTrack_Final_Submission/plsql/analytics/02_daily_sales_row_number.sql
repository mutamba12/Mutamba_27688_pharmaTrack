
/*
Student: Alice Mutamba
Student ID: 27688
Group: B
Project: PharmaTrack – Pharmacy Inventory and Expiry Monitoring System
Course: INSY 8311 – Database Development with PL/SQL
Script: 02_daily_sales_row_number.sql
Purpose: Rank daily category sales using ROW_NUMBER().
PDB: B_27688_ALICE_PHARMATRACK_DB
*/

SELECT
    SALES_DATE,
    CATEGORY_CODE,
    SALES_QUANTITY,
    ROW_NUMBER() OVER (
        PARTITION BY SALES_DATE
        ORDER BY SALES_QUANTITY DESC
    ) AS DAILY_RANK
FROM DAILY_CATEGORY_SALES
WHERE SALES_DATE = DATE '2019-10-08'
ORDER BY DAILY_RANK;
