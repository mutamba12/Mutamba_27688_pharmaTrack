# PharmaTrack – Explicit Cursor and Bulk Processing

**Student:** Alice Mutamba  
**Student ID:** 27688  
**Group:** B  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Project:** PharmaTrack – Pharmacy Inventory and Expiry Monitoring System  
**Database:** B_27688_ALICE_PHARMATRACK_DB

## 1. Implementation

The explicit cursor and bulk processing are implemented in:

`plsql/procedures/04_prc_build_category_snapshot.sql`

They are also included in the package body:

`plsql/packages/02_pkg_pharmatrack_sales_body.sql`

## 2. Cursor declaration

The procedure declares `C_CATEGORY_SUMMARY` to retrieve each ATC category's total sales, average sales, and record count.

## 3. Bulk processing

The implementation uses:

- `OPEN` to open the explicit cursor.
- `FETCH ... BULK COLLECT INTO` to retrieve records in batches.
- `LIMIT 100` to control the batch size.
- `FORALL` to insert the collected records efficiently.
- `CLOSE` to close the cursor.

## 4. Transaction and exception handling

The procedure creates a savepoint before processing. If an error occurs, it closes the cursor when necessary and rolls back to the savepoint.

## 5. Verification

The procedure was tested successfully. It inserted eight category snapshot records, one for each ATC category. A rollback test confirmed that the inserted records could be undone.

**Conclusion:** The procedure demonstrates explicit cursor processing, BULK COLLECT, FORALL, exception handling, and transaction control in Oracle PL/SQL.