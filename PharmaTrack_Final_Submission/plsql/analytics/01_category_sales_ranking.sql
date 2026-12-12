
/*
Student: Alice Mutamba
Student ID: 27688
Group: B
Project: PharmaTrack – Pharmacy Inventory and Expiry Monitoring System
Course: INSY 8311 – Database Development with PL/SQL
Script: 01_category_sales_ranking.sql
Purpose: Rank ATC categories according to total sales.
PDB: B_27688_ALICE_PHARMATRACK_DB
*/

SELECT
    CATEGORY_CODE,
    SUM(SALES_QUANTITY) AS TOTAL_SALES,
    RANK() OVER (
        ORDER BY SUM(SALES_QUANTITY) DESC
    ) AS SALES_RANK
FROM DAILY_CATEGORY_SALES
GROUP BY CATEGORY_CODE
ORDER BY SALES_RANK;
