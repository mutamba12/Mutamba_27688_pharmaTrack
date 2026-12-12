SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL('VIEW', 'VW_MONTHLY_CATEGORY_SUMMARY')
  2  FROM DUAL;

  CREATE OR REPLACE FORCE EDITIONABLE VIEW "ALICE_ADMIN"."VW_MONTHLY_CATEGORY_SUMMARY" ("YEAR_ID", "MONTH_NO", "MONTH_NAME", "CATEGORY_CODE", "SALES_DAYS", "TOTAL_QUANTITY", "AVERAGE_QUANTITY") AS
  SELECT
    d.year_id,
    d.month_no,
    m.month_name,
    s.category_code,
    COUNT(*) AS sales_days,
    SUM(s.sales_quantity) AS total_quantity,
    AVG(s.sales_quantity) AS average_quantity
FROM daily_category_sales s
JOIN sales_date d
    ON s.sales_date = d.sales_date
JOIN calendar_month m
    ON d.month_no = m.month_no
GROUP BY
    d.year_id,
    d.month_no,
    m.month_name,
    s.category_code

SQL> 
SQL> SPOOL OFF
