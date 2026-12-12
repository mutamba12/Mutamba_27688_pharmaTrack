SQL> 
SQL> SELECT DBMS_METADATA.GET_DDL('VIEW', 'VW_SALES_DETAIL')
  2  FROM DUAL;

  CREATE OR REPLACE FORCE EDITIONABLE VIEW "ALICE_ADMIN"."VW_SALES_DETAIL" ("SALES_DATE", "YEAR_ID", "MONTH_NAME", "WEEKDAY_NAME", "CATEGORY_CODE", "SALES_QUANTITY") AS
  SELECT
    d.sales_date,
    y.year_id,
    m.month_name,
    d.weekday_name,
    c.category_code,
    s.sales_quantity
FROM daily_category_sales s
JOIN sales_date d
    ON s.sales_date = d.sales_date
JOIN calendar_year y
    ON d.year_id = y.year_id
JOIN calendar_month m
    ON d.month_no = m.month_no
JOIN atc_category c
    ON s.category_code = c.category_code

SQL> 
SQL> SPOOL OFF
