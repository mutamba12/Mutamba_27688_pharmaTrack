# 💊 Pharmacy Inventory and Expiry Monitoring System

### Oracle Database Development with PL/SQL | INSY 8311

<p align="center">
  **Phase III – Oracle Database Creation, Administration and Configuration**
</p>

---

## 👩‍💻 Project Information

| Detail | Description |
|---|---|
| **Project Title** | Pharmacy Inventory and Expiry Monitoring System |
| **Course Code** | INSY 8311 |
| **Course Name** | Database Development with PL/SQL |
| **Student Name** | Alice Mutamba |
| **Student ID** | 27688 |
| **Group** | B |
| **Instructor** | Eric Maniraguha |
| **Database Management System** | Oracle Database 19c |
| **Oracle Version** | 19.3.0.0.0 |
| **Project PDB** | `B_27688_ALICE_PHARMATRACK_DB` |
| **Administrator** | `ALICE_ADMIN` |

---

## 1. Project Overview

The **Pharmacy Inventory and Expiry Monitoring System (PharmaTrack)** is a database project designed to support the management of pharmacy inventory and medicine expiry information.

Pharmacies need reliable systems to manage medicine stock, monitor expiry dates, maintain accurate inventory records, and reduce losses caused by expired products. This project aims to establish a structured database environment that can support these operations.

The system is being developed using Oracle Database 19c and PL/SQL. It will provide a foundation for storing and managing pharmacy-related information and supporting inventory monitoring activities.

This repository documents the database development process and the implementation activities completed throughout the project phases.

---

## 2. Project Objectives

The main objectives are to:

- Develop a reliable database environment for pharmacy inventory management.
- Organize medicine and inventory information.
- Support monitoring of medicine expiry dates.
- Improve inventory record management.
- Establish secure database administration.
- Configure appropriate database storage structures.
- Provide a foundation for future PL/SQL development and Oracle APEX integration.

---

## 3. Technologies and Tools

| Technology | Purpose |
|---|---|
| Oracle Database 19c | Relational database management |
| SQL | Database creation, configuration and queries |
| PL/SQL | Procedural database programming |
| SQL*Plus | Executing SQL and administrative commands |
| Oracle Enterprise Manager Express | Database monitoring and administration |
| Oracle APEX | Planned application interface |
| GitHub | Source code and project documentation |
| Windows | Development environment |

---

## 4. Phase III – Database Creation and Configuration

Phase III focuses on establishing and configuring the Oracle database environment for PharmaTrack.

### Task 1: Pluggable Database (PDB) Creation

A dedicated Pluggable Database was created for the project.

**PDB name:**

`B_27688_ALICE_PHARMATRACK_DB`

The PDB was successfully opened in READ WRITE mode and its open state was saved.

### Task 2: Database Administrator Creation

The project administrator account is:

`ALICE_ADMIN`

The DBA role was granted to the account and verified using the Oracle data dictionary view `DBA_ROLE_PRIVS`.

### Task 3: Tablespace Creation and Configuration

Three tablespaces were created to organize database storage.

| Tablespace | Purpose | Initial Size |
|---|---|---:|
| PHARMATRACK_DATA | Stores permanent application data | 100 MB |
| PHARMATRACK_IDX | Stores database indexes | 50 MB |
| PHARMATRACK_TEMP | Supports temporary database operations | 50 MB |

**Additional configuration:**

- Automatic datafile extension enabled.
- `ALICE_ADMIN` default tablespace set to `PHARMATRACK_DATA`.
- Temporary tablespace set to `PHARMATRACK_TEMP`.
- Unlimited quotas granted on `PHARMATRACK_DATA` and `PHARMATRACK_IDX`.

### Task 4: Archive Log Mode Verification

The database archive log configuration was checked using SQL*Plus.

**Observed database log mode:** `NOARCHIVELOG`

The current configuration was documented as part of the database administration work.

### Task 5: Oracle Enterprise Manager Express

Oracle Enterprise Manager Express was accessed to verify database management availability.

**HTTPS port:** `5500`

**Access address:**

`https://localhost:5500/em`

The Enterprise Manager dashboard was successfully opened.

---

## 5. Database Architecture

The following is the logical structure of the configured database environment:

```text
Oracle Database 19c
       |
       |
    CDB Root
       |
       |
B_27688_ALICE_PHARMATRACK_DB
       |
       |
   ALICE_ADMIN
       |
       |
  +----+------------------+
  |           |           |
  |           |           |
PHARMATRACK  PHARMATRACK PHARMATRACK
   _DATA        _IDX        _TEMP
  100 MB       50 MB       50 MB
```

---

## 6. Repository Structure

The project files are organized as follows:

```text
alice_27688_pharmaTrack/
│
├── database/
│   └── setup/
│       ├── 01_create_pdb.sql
│       ├── 02_create_admin.sql
│       ├── 03_create_tablespaces.sql
│       ├── 04_archive_log_mode.sql
│       └── 05_verify.sql
│
├── screenshots/
│   ├── 01_pdb_created.png
│   ├── 02_admin_verified.png
│   ├── 03_tablespaces_verified.png
│   ├── 04_archive_log_verified.png
│   ├── 05_https_port_verified.png
│   └── 06_em_express_dashboard.png
│
└── README.md
```

*The screenshots folder should contain the actual captured evidence. The SQL scripts document the commands and verification procedures used in the project.*

---

## 7. Verification and Testing

The database configuration was checked using Oracle SQL queries and administrative commands.

| Component | Verification Method | Expected/Observed Result |
|---|---|---|
| PDB | `SHOW PDBS;` | READ WRITE |
| Administrator | `DBA_ROLE_PRIVS` | DBA |
| Data tablespace | `DBA_TABLESPACES` | ONLINE |
| Index tablespace | `DBA_TABLESPACES` | ONLINE |
| Temporary tablespace | `DBA_TABLESPACES` | ONLINE |
| Archive log | `ARCHIVE LOG LIST;` | NOARCHIVELOG |
| EM Express | `GETHTTPSPORT()` | 5500 |

---

## 8. Project Evidence

The `screenshots/` directory contains evidence of the Oracle database configuration activities.

Evidence includes:

1. Successful PDB creation and open status.
2. Administrator account and DBA privilege verification.
3. Permanent and temporary tablespace configuration.
4. Archive log mode verification.
5. EM Express HTTPS port verification.
6. Oracle Enterprise Manager Express dashboard.

---

## 9. Future Development

The next development activities will focus on:

- Designing the pharmacy database schema.
- Creating tables and defining primary and foreign keys.
- Importing and managing pharmacy inventory data.
- Developing PL/SQL procedures, functions, triggers and packages.
- Implementing medicine expiry monitoring.
- Developing an Oracle APEX user interface.
- Testing inventory management operations and reports.

---

## 10. Conclusion

Phase III established the Oracle Database 19c environment for the Pharmacy Inventory and Expiry Monitoring System.

The project PDB was created and opened successfully. The administrator account was configured, the required tablespaces were established, archive log mode was verified, and Oracle Enterprise Manager Express access was tested.

These activities provide the database administration and storage foundation for the next stages of the project, including schema development, PL/SQL programming, inventory management and expiry monitoring.

---

## 11. Author

**Alice Mutamba**  
Student ID: 27688  
Group B  
INSY 8311 – Database Development with PL/SQL  
Academic Project – AUCA

**Project Repository:**  
https://github.com/mutamba12/alice_27688_pharmaTrack
