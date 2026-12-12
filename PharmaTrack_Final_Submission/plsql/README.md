# PHASE V – PL/SQL PROGRAMMING AND ANALYTICS

## Project: PharmaTrack – Pharmacy Inventory and Expiry Monitoring System

**Student Name:** Alice Mutamba  
**Student ID:** 27688  
**Group:** B  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Institution:** Adventist University of Central Africa (AUCA)  
**Instructor:** Eric Maniraguha  
**Database:** Oracle Database 19c  
**PDB:** B_27688_ALICE_PHARMATRACK_DB  
**Schema:** ALICE_ADMIN  

---

## 1. Introduction

Phase V implements advanced PL/SQL programming and analytical operations for the PharmaTrack project. The implementation uses Oracle PL/SQL procedures, functions, a package, explicit cursors, bulk processing, exception handling, transaction control, and analytical window functions.

The project uses the `salesdaily.csv` dataset, containing 2,106 daily observations and eight ATC medicine sales categories.

The purpose of this phase is to demonstrate how PL/SQL can automate sales data operations, validate input, calculate sales information, generate category summaries, and support analytical reporting.

**Scope note:** The current database implementation focuses on sales and calendar analytics. It does not yet contain medicine batch, stock balance, or expiry-date management tables.

## 2. Database Objects

The Phase V implementation uses the following principal tables:

| Table | Purpose |
|---|---|
| DAILY_CATEGORY_SALES | Stores daily sales quantities by ATC category |
| SALES_DATE | Stores sales dates and calendar information |
| ATC_CATEGORY | Stores the eight ATC sales categories |
| PHASE_V_CATEGORY_SNAPSHOT | Stores generated category sales summaries |

The snapshot table contains:
- CATEGORY_CODE
- TOTAL_SALES
- AVERAGE_SALES
- RECORD_COUNT
- SNAPSHOT_DATE

Its primary key is CATEGORY_CODE and SNAPSHOT_DATE. It also contains a foreign key to ATC_CATEGORY and check constraints for non-negative summary values.

## 3. PL/SQL Procedures

Four procedures were implemented.

### 3.1 PRC_ADD_DAILY_SALE

Purpose: Inserts a daily sales record.

Parameters:
- IN: Sales date
- IN: Category code
- IN: Sales quantity
- OUT: Result message

Validation includes null values, negative quantities, valid sales dates, valid categories, and duplicate records.

### 3.2 PRC_UPDATE_DAILY_SALE

Purpose: Updates an existing daily sales quantity.

Parameters:
- IN: Sales date
- IN: Category code
- IN OUT: Sales quantity
- OUT: Number of rows updated

The procedure uses `SELECT FOR UPDATE` to lock the selected record before updating it.

### 3.3 PRC_DELETE_DAILY_SALE

Purpose: Deletes a daily sales record using its sales date and category code.

The procedure validates the supplied values and handles cases where the requested record does not exist.

### 3.4 PRC_BUILD_CATEGORY_SNAPSHOT

Purpose: Calculates and inserts category-level sales summaries into PHASE_V_CATEGORY_SNAPSHOT.

It uses an explicit cursor, BULK COLLECT, and FORALL for bulk processing.

All procedures include exception handling. The procedures do not commit automatically; transaction control remains with the calling session.

## 4. PL/SQL Functions

Four functions were implemented.

| Function | Purpose |
|---|---|
| F_CATEGORY_EXISTS | Checks whether an ATC category exists |
| F_GET_DAILY_TOTAL | Calculates total sales for a particular date |
| F_GET_CATEGORY_TOTAL | Calculates total sales for a category |
| F_GET_MONTHLY_TOTAL | Calculates total sales for a selected month and year |

### 4.1 Function Test Results

| Test | Expected/Actual Result |
|---|---|
| F_CATEGORY_EXISTS('N02BE') | 1 |
| F_GET_DAILY_TOTAL(08-OCT-2019) | 70.86 |
| F_GET_CATEGORY_TOTAL('N02BE') | 63,005.407 |
| F_GET_MONTHLY_TOTAL(10, 2019) | 538.6 |
| Invalid category | Rejected with an application error |
| NULL category | Rejected with an application error |

The tests confirmed that the functions return the expected values and handle invalid inputs.

## 5. PL/SQL Package

The package is named:

`PKG_PHARMATRACK_SALES`

It contains the four public functions and four public procedures described above.

It also contains a private validation helper:

`PRC_VALIDATE_SALE_INPUT`

The private helper centralizes validation of sales input before processing.

The package specification defines the public interface, while the package body contains the implementation.

Both the package specification and body compiled successfully.

## 6. Explicit Cursor and Bulk Processing

The procedure `PRC_BUILD_CATEGORY_SNAPSHOT` demonstrates explicit cursor processing.

The cursor retrieves category-level sales information, including:
- Category code
- Total sales
- Average sales
- Number of sales records

The procedure uses:

- `OPEN` to open the cursor.
- `FETCH` to retrieve records.
- `BULK COLLECT` to collect multiple records into collections.
- `FORALL` to perform bulk inserts.
- `CLOSE` to close the cursor.

The procedure generated eight category snapshot records during testing, one for each ATC category.

A rollback test confirmed that the generated snapshot records could be undone successfully.

## 7. Analytical Window Functions

Five analytical SQL queries were implemented in `plsql/analytics/`.

| Script | Analytical Function | Purpose |
|---|---|---|
| 01_category_sales_ranking.sql | RANK() | Ranks categories by total sales |
| 02_daily_sales_row_number.sql | ROW_NUMBER() | Numbers sales records within each date |
| 03_previous_day_sales.sql | LAG() | Retrieves the previous day's sales |
| 04_next_day_sales.sql | LEAD() | Retrieves the next day's sales |
| 05_running_sales_total.sql | SUM() OVER | Calculates cumulative sales |

These queries support comparisons, rankings, and trend analysis.

## 8. Exception Handling

Exception handling was implemented in the PL/SQL functions and procedures.

The implementation validates:
- Missing or NULL inputs
- Invalid category codes
- Invalid dates
- Negative sales quantities
- Duplicate sales records
- Missing sales records
- Invalid month and year values

Application errors are raised using `RAISE_APPLICATION_ERROR` with appropriate error codes and messages.

## 9. Transaction Control

Transaction control was tested using:

- `SAVEPOINT`
- `ROLLBACK`
- `COMMIT` policy

The procedures do not commit automatically. This allows the caller to decide whether to commit or roll back a transaction.

Testing demonstrated that:
1. A sales record could be updated and then restored using ROLLBACK.
2. A sales record could be deleted and then restored using ROLLBACK.
3. A temporary sales record could be inserted and then removed using ROLLBACK.
4. Snapshot records could be generated and then removed using ROLLBACK.
5. Duplicate and invalid records were rejected.

## 10. Testing and Verification

Two reusable package test scripts were created:

- `tests/Phase_V/01_package_function_tests.sql`
- `tests/Phase_V/02_package_procedure_tests.sql`

Both scripts executed successfully in SQL*Plus.

### 10.1 Final Database Integrity Verification

After the test scripts completed, the following verification queries were executed.

**Original sales record:**

```sql
SELECT SALES_DATE, CATEGORY_CODE