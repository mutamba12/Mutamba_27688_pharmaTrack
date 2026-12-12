# PharmaTrack – Pharmacy Inventory and Expiry Monitoring System

## INSY 8311 – Database Development with PL/SQL

| Project Information | Details |
|---|---|
| Project Title | PharmaTrack – Pharmacy Inventory and Expiry Monitoring System |
| Student | Alice Mutamba |
| Student ID | 27688 |
| Group | B |
| Institution | Adventist University of Central Africa (AUCA) |
| Course | INSY 8311 – Database Development with PL/SQL |
| Instructor | Eric Maniraguha |
| Database | Oracle Database 19c |
| Pluggable Database (PDB) | B_27688_ALICE_PHARMATRACK_DB |
| Main Schema | ALICE_ADMIN |
| Academic Year | 2026–2027 |

---

# 1. Project Overview

PharmaTrack is a proposed pharmacy database solution designed to support pharmacy sales analysis, inventory management, and medicine expiry monitoring.

The project uses Oracle Database 19c and PL/SQL to demonstrate relational database design, data loading, database programming, security controls, auditing, and performance analysis.

The current implemented database focuses on historical pharmacy sales data. It provides normalized calendar and medicine-category sales tables, reporting views, PL/SQL functions and procedures, auditing, and restrictions on selected database operations.

The proposed future extension is to include medicine products, stock quantities, suppliers, batches, expiry dates, and stock alerts.

## 1.1 Problem Statement

Pharmacies need reliable systems to organize medicine-related information, monitor sales, maintain accurate records, and reduce errors in daily operations.

When information is stored in separate spreadsheets or handled manually, it can be difficult to maintain consistency, analyze sales, and identify operational problems.

PharmaTrack demonstrates how a structured Oracle database can improve data organization, reporting, data integrity, and controlled access.

## 1.2 Project Objectives

The main objectives are:

1. Design a normalized relational database.
2. Create and configure an Oracle 19c Pluggable Database.
3. Import and clean the pharmacy sales dataset.
4. Implement relational constraints and reporting views.
5. Develop PL/SQL procedures, functions, packages, and analytical queries.
6. Implement triggers, security rules, and audit logging.
7. Examine query execution and database performance.
8. Connect the database to the selected innovation platform, Oracle APEX, where the live connection is demonstrated.
9. Document the complete database development process.

---

# 2. Business Context and Process Modeling

## 2.1 Proposed Organization

The project uses Tercera Pharmacy Ltd, located in Kigali, Rwanda, as its proposed case organization.

The business process is a proposed model for academic database development. It should not be interpreted as a report of an actual pharmacy visit.

## 2.2 Business Process

The initial business process focuses on:

- Medicine purchasing.
- Receiving medicines.
- Recording inventory information.
- Managing medicine-related records.
- Supporting sales and reporting.

**Process modeling tool:** BPMN.io.

**Phase I process diagram:** `business_process_diagram.PNG`, included in the Phase I documentation.

The original diagram should also be included in the repository under `docs/business_process/`.

---

# 3. Data Source and Dataset

## 3.1 Dataset Information

| Item | Description |
|---|---|
| Dataset | Salesdaily |
| File | salesdaily.csv |
| Observations | 2,106 daily records |
| Sales measures | 8 ATC category measures |
| Raw file size | Approximately 117,854 bytes |
| Format | CSV |
| Main date range | 02 January 2014 – 08 October 2019 |
| Source | Kaggle – Pharma Sales Data |
| Source link | https://www.kaggle.com/datasets/milanzdravkovic/pharma-sales-data |

The dataset contains daily sales observations for eight ATC categories:

- M01AB
- M01AE
- N02BA
- N02BE
- N05B
- N05C
- R03
- R06

The raw dataset is preserved at:

`data/raw/salesdaily.csv`

The dataset card should be available at:

`data/dataset_card.md`

The dataset's original licence and permitted usage should be checked against the source page and documented in the dataset card before final submission.

## 3.2 Dataset Processing

The processing pipeline includes:

1. Preserving the original CSV.
2. Loading data into the staging table.
3. Validating date values.
4. Checking weekday names.
5. Cleaning staging information.
6. Transforming the data into normalized relational tables.
7. Verifying row counts and relationships.

---

# 4. Database Design

## 4.1 Database Environment

| Component | Configuration |
|---|---|
| Database software | Oracle Database 19c |
| PDB | B_27688_ALICE_PHARMATRACK_DB |
| Schema | ALICE_ADMIN |
| Data tablespace | PHARMATRACK_DATA |
| Index tablespace | PHARMATRACK_IDX |
| Temporary tablespace | PHARMATRACK_TEMP |

## 4.2 Main Database Tables

| Table | Purpose |
|---|---|
| CALENDAR_YEAR | Stores calendar years |
| CALENDAR_MONTH | Stores calendar months |
| ATC_CATEGORY | Stores the eight sales categories |
| SALES_DATE | Stores sales dates and calendar references |
| DAILY_CATEGORY_SALES | Stores daily category sales quantities |
| STG_SALESDAILY | Holds imported raw staging data |
| PHASE_V_CATEGORY_SNAPSHOT | Stores category sales snapshots |
| HOLIDAYS | Stores dates used by restriction rules |
| PHARMATRACK_AUDIT_LOG | Stores audit events |

## 4.3 Database Results

The verified main dataset contains:

| Table | Verified rows |
|---|---:|
| STG_SALESDAILY | 2,106 |
| CALENDAR_YEAR | 6 |
| CALENDAR_MONTH | 12 |
| ATC_CATEGORY | 8 |
| SALES_DATE | 2,106 |
| DAILY_CATEGORY_SALES | 16,848 |

The normalized sales table contains 16,848 rows because each of the 2,106 dates has eight category measures.

## 4.4 Entity Relationship Diagram

The ERD is included in:

`docs/design/erd.png`

The data dictionary is included in:

`docs/design/data_dictionary.md`

The design documentation also covers normalization and data quality.

---

# 5. Database Installation and Execution

## 5.1 Requirements

- Windows operating system.
- Oracle Database 19c.
- SQL*Plus.
- SQL*Loader.
- Oracle SQL Developer (optional for graphical database access).
- The PharmaTrack project files.
- Access to the project PDB.

## 5.2 Connect to the Project PDB

Open Windows Command Prompt and connect using:

```cmd
sqlplus ALICE_ADMIN@//localhost:1521/b_27688_alice_pharmatrack_db
```

Enter the schema password when prompted.

Verify the connection:

```sql
SHOW USER;
SHOW CON_NAME;
```

Expected user:

`ALICE_ADMIN`

Expected PDB:

`B_27688_ALICE_PHARMATRACK_DB`

## 5.3 Database Setup Scripts

The database setup scripts are stored under:

`database/setup/`

They cover:

1. PDB creation.
2. Administrative user creation.
3. Tablespace creation.
4. Archive logging configuration.
5. Environment verification.

These setup scripts were developed during Phase III.

## 5.4 Database Table and View Scripts

The recovered table and view definitions are stored under:

`database/ddl/`

The table scripts are numbered 01–09, followed by the view scripts numbered 10–15.

They provide the database structure and reporting views.

The scripts are intended as database recreation documentation. Review tablespace dependencies, privileges, and execution order before using them in a new database.

## 5.5 Data Loading

The SQL*Loader control file is:

`database/loader/salesdaily.ctl`

The original dataset is:

`data/raw/salesdaily.csv`

The control file maps the CSV columns into the staging table.

The DML scripts are:

- `database/dml/06_clean_staging_data.sql`
- `database/dml/07_load_normalized_tables.sql`

The cleaning script validates dates and weekdays and prepares staging data.

The normalized loading script inserts calendar years, months, categories, sales dates, and unpivoted category sales.

**Important:** The loader and DML scripts are designed for a fresh, empty database. Do not execute them against an already populated project database. The loading script contains safety checks to prevent duplicate loading.

---

# 6. PL/SQL Development – Phase V

Phase V implements database programming and analytical functionality.

## 6.1 Procedures

The project includes:

- PRC_ADD_DAILY_SALE
- PRC_UPDATE_DAILY_SALE
- PRC_DELETE_DAILY_SALE
- PRC_BUILD_CATEGORY_SNAPSHOT

## 6.2 Functions

The project includes:

- F_CATEGORY_EXISTS
- F_GET_DAILY_TOTAL
- F_GET_CATEGORY_TOTAL
- F_GET_MONTHLY_TOTAL

## 6.3 Package

The project includes:

`PKG_PHARMATRACK_SALES`

The package groups sales-related functions and procedures and includes input validation.

## 6.4 Cursor and Collection Processing

The project demonstrates explicit cursor processing, BULK COLLECT, and FORALL.

## 6.5 Analytical SQL

The project demonstrates:

- RANK()
- ROW_NUMBER()
- LAG()
- LEAD()
- SUM() OVER

These analytical functions support ranking, sequencing, comparison, and running-total calculations.

## 6.6 Testing

The Phase V tests are stored under:

`tests/Phase_V/`

Screenshots are stored under:

`screenshots/Phase_V/`

The tests demonstrate package functionality, sales calculations, procedure operations, exception handling, and transaction rollback.

---

# 7. Security, Triggers, Auditing and Performance – Phase VI

## 7.1 Business Rule Enforcement

Phase VI implements restrictions on DML operations affecting `DAILY_CATEGORY_SALES`.

The restriction function evaluates weekdays and configured holiday dates using the project's rules.

The implementation includes test-clock support for controlled testing.

## 7.2 Triggers

The project includes triggers that:

- Audit permitted database operations.
- Reject restricted-day DML operations.
- Record denied attempts.

The restricted operation raises application error ORA-20051.

## 7.3 Audit Logging

The audit table is:

`PHARMATRACK_AUDIT_LOG`

The audit procedure is:

`PRC_LOG_PHARMATRACK_AUDIT`

The audit implementation uses an autonomous transaction so that audit records can be preserved independently of the calling transaction.

## 7.4 User Privileges

The project creates the restricted user:

`PHARMATRACK_EMP`

The user has SELECT access to the daily sales table but does not have DML privileges on that table.

The implementation demonstrates least-privilege access.

## 7.5 SQL Injection Test

The project includes a bind-variable test to demonstrate safer handling of user-supplied values.

## 7.6 Performance Analysis

Performance evidence is stored under:

`docs/phase6_performance_comparison.txt`

Trace and TKPROF reports are stored under:

`trace/`

The performance comparison examines:

- A selective date/category query.
- An aggregate category-sales query.
- Logical reads.
- Physical reads.
- Execution plans.
- CPU and elapsed time.

The selective query demonstrated an index unique scan, while the aggregate query used a full table scan and aggregation operations.

---

# 8. Innovation – Oracle APEX

## 8.1 Selected Innovation

The innovation selected in Phase 0 is Oracle Application Express (Oracle APEX).

Oracle APEX is intended to provide a browser-based interface for interacting with the PharmaTrack Oracle database.

## 8.2 Proposed Application Features

The application can provide:

- Sales summaries.
- Category-based reporting.
- Date-based sales searches.
- Controlled data access.
- Future medicine inventory and expiry monitoring.

## 8.3 Integration

The intended integration is a live connection to the PharmaTrack Oracle database.

Business rules should remain enforced in PL/SQL rather than being implemented only in the user interface.

The final submission should include:

- Oracle APEX version.
- Database connection information, excluding passwords.
- Application screenshots.
- Demonstration instructions.
- Evidence that the application connects to the actual project database.

**Implementation status:** The Phase 0 innovation selection is Oracle APEX. A live APEX application and its successful connection must be demonstrated and documented before claiming the innovation is fully implemented.

Innovation documentation should be stored under:

`innovation/`

Never publish database passwords or other credentials in the repository.

---

# 9. Data Pipeline

The complete data pipeline should be represented visually in:

`docs/pipeline/data_pipeline.png`

The diagram should show:

1. Data source and raw CSV.
2. Data quality assessment.
3. UNF-to-3NF normalization, ERD, and data dictionary.
4. PDB, user, and tablespace setup.
5. Staging data import and cleaning.
6. Normalized table loading.
7. PL/SQL functions, procedures, packages, and analytical queries.
8. Triggers, security, and auditing.
9. Oracle APEX integration.
10. Final reports and database results.

The pipeline diagram should reflect the actual implementation and clearly identify future extensions.

---

# 10. Challenges and Lessons Learned

The project involved several database development challenges:

1. Configuring and connecting to the correct Oracle PDB.
2. Organizing the database schema and tablespaces.
3. Loading and validating CSV data.
4. Correcting staging-column mapping issues.
5. Maintaining referential integrity during normalization.
6. Developing reusable PL/SQL packages.
7. Implementing triggers and auditing.
8. Controlling database privileges.
9. Comparing query execution plans and performance.
10. Organizing scripts, evidence, and documentation for final submission.

The project reinforced the importance of data validation, transaction management, database security, documentation, and repeatable deployment procedures.

---

# 11. Future Improvements

Future versions of PharmaTrack can include:

- Medicine product master records.
- Supplier management.
- Purchase orders and receiving.
- Medicine batch tracking.
- Expiry-date monitoring.
- Stock quantity management.
- Low-stock alerts.
- Expiry notifications.
- User roles for pharmacists and administrators.
- A complete Oracle APEX application.
- Automated reporting and dashboards.

These are future extensions and should not be confused with the currently implemented historical sales schema.

---

# 12. Repository Structure

The final repository should be organized as follows:

```text
PharmaTrack_Final_Submission/
│
├── README.md
├── data/
│   ├── dataset_card.md
│   └── raw/
│       └── salesdaily.csv
│
├── database/
│   ├── setup/
│   ├── ddl/
│   ├── dml/
│   └── loader/
│
├── docs/
│   ├── design/
│   │   ├── erd.png
│   │   ├── data_dictionary.md
│   │   ├── normalization.md
│   │   └── data_quality_report.md
│   ├── business_process/
│   ├── pipeline/
│   │   └── data_pipeline.png
│   ├── phase6_performance_comparison.txt
│   └── presentation/
│
├── plsql/
│   ├── functions/
│   ├── procedures/
│   ├── packages/
│   ├── cursors/
│   ├── analytics/
│   └── triggers/
│
├── tests/
│   ├── Phase_V/
│   └── Phase_VI/
│
├── screenshots/
│   ├── Phase_III/
│   ├── Phase_IV/
│   ├── Phase_V/
│   └── Phase_VI/
│
├── innovation/
│
└── trace/
```

This structure is the target organization. Only mark folders and files as complete when they have actually been copied into the final repository.

---

# 13. Final Demonstration Plan

The final project demonstration should follow this order:

1. Open the GitHub repository and explain the README.
2. Connect to the Oracle PDB.
3. Display the connected user and PDB name.
4. Execute a PL/SQL function or procedure and show its result.
5. Demonstrate a restricted DML operation.
6. Show the corresponding audit record.
7. Demonstrate the restricted user's access permissions.
8. Demonstrate the live Oracle APEX application, if completed.
9. Explain the data pipeline and database design.
10. Discuss project challenges and future improvements.

All demonstrations should use the student's own Oracle PDB and project data.

---

# 14. References

Kaggle. (n.d.). *Pharma sales data*. https://www.kaggle.com/datasets/milanzdravkovic/pharma-sales-data

Oracle. (n.d.). *Oracle Database 19c documentation*. https://docs.oracle.com/en/database/oracle/oracle-database/19/

Oracle. (n.d.). *Oracle Application Express documentation*. https://docs.oracle.com/en/database/oracle/apex/

Object Management Group. (n.d.). *Business Process Model and Notation (BPMN)*. https://www.omg.org/spec/BPMN/

---

# 15. Academic Declaration

This repository documents the development of PharmaTrack for the INSY 8311 Database Development with PL/SQL course.

The project demonstrates database design, Oracle administration, data processing, PL/SQL programming, security, auditing, and performance analysis.

The documentation distinguishes completed implementation from proposed future functionality and is intended to support the final project presentation and live database demonstration.
