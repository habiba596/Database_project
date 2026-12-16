````markdown
# 🍽️ Restaurant Ordering System - Oracle Database Project

## 📌 Project Overview

This project implements a complete **Restaurant Ordering System** using Oracle Database. It is designed to demonstrate core database concepts including user management, roles, privileges, constraints, stored procedures, triggers, views, and transaction control (blocking & deadlocks).

The system manages menu items, customers, and orders, with an automated logging mechanism to track all changes made to the orders table.

---

## 👥 Team Members & Responsibilities

| Member |  Name   | Responsibilities                                                   |           Parts           |
| :----: | :-----: | :----------------------------------------------------------------- | :-----------------------: |
| **1**  |  Samy   | Privileges, modifying the account, and displaying session details  |          (a, c)           |
| **2**  |  Ganna  | Tables, constraints, and reference data; help User 2 insert orders | (b, data-entry part of a) |
| **3**  | Basmala | The three functions and the additional query                       |          (d, g)           |
| **4**  |  Adel   | The procedure, trigger, and their demonstrations                   |          (e, k)           |
| **5**  |  Taha   | The report and views                                               |          (f, h)           |
| **6**  | Habibah | Lead and document the blocking and deadlock demonstrations         |          (i, j)           |

---

## 🗄️ Database Schema

The system consists of four main tables:

1. **MenuItems**: Stores restaurant menu items (`ItemID`, `Name`, `Category`, `Price`, `IsAvailable`).
2. **Customers**: Stores customer information (`CustomerID`, `Name`, `Phone`).
3. **Orders**: The main transaction table (`OrderID`, `ItemID`, `CustomerID`, `OrderDate`, `Quantity`, `Total`, `Status`).
4. **Orders_LOG**: Audit log table that automatically records `INSERT` and `UPDATE` operations on the Orders table via a trigger.

---

## 🚀 How to Run the Project

### Prerequisites

1. **Oracle Database 12c or later** installed on your machine.
2. **Oracle SQL Developer** installed and configured.

### Step-by-Step Setup

#### 1. Connect to the Pluggable Database (PDB)

- Open **Oracle SQL Developer**.
- Create a new connection using:
  - **Username**: `SYSTEM` (or `SYS as SYSDBA`)
  - **Password**: Your system password
  - **Hostname**: `localhost`
  - **Port**: `1521`
  - **Service Name**: Your PDB name (e.g., `FREEPDB1`, `ORCLPDB`, or `XEPDB1`)
- **Important**: Always connect to a **PDB**, not `CDB$ROOT`, so that normal user names work correctly without the `C##` prefix.

#### 2. Run the Setup Scripts in Order

**Step 1: DBA Setup (Create Manager User & Role)**

- Open the file: `sys_conn.sql`
- Execute it using the **SYSTEM** connection (Press `F5` or click "Run Script").
- _This script creates `Manager_User` and `Manager_Role` with the necessary system privileges._

**Step 2: Manager Setup (Create USER1 & USER2)**

- Create a new connection in SQL Developer:
  - **Username**: `Manager_User`
  - **Password**: `123`
  - **Service Name**: Same PDB as above
- Open the file: `MANAGER conn.sql`
- Execute it using the **Manager_User** connection.
- _This script creates `USER1` (object owner) and `USER2` (data entry user) and grants them the required privileges._

**Step 3: USER1 Setup (Create Tables, Sequences, Data, Functions, Procedure, Trigger, Views)**

- Create a new connection:
  - **Username**: `USER1`
  - **Password**: `1234`
  - **Service Name**: Same PDB
- Open and execute the following files **in order** using the **USER1** connection:
  1. `user 1 conn.sql` — Creates tables, sequences, loads reference data, grants privileges to USER2, and creates the three functions.
  2. `procedure.sql` — Creates the `PLACE_ORDER` stored procedure.
  3. `Triggers.sql` — Creates the `TRG_ORDERS_LOG` trigger.
  4. `report_and_views.sql` — Creates the report block and the two views (`V_Orders_DETAILS`, `V_Orders_SUMMARY`).

**Step 4: USER2 Setup (Insert Sample Orders)**

- Create a new connection:
  - **Username**: `USER2`
  - **Password**: `123456`
  - **Service Name**: Same PDB
- Open the file: `user 2 conn.sql`
- Execute it using the **USER2** connection.
- _This script inserts 5 sample orders into the `Orders` table._

---

## 📁 Project Structure

```text
Database_project/
├── sys_conn.sql              # DBA: Creates Manager_User and Manager_Role
├── MANAGER conn.sql          # Manager: Creates USER1 and USER2
├── user 1 conn.sql           # USER1: Tables, sequences, data, functions, grants
├── user 2 conn.sql           # USER2: Inserts 5 sample orders
├── procedure.sql             # USER1: PLACE_ORDER procedure
├── Triggers.sql              # USER1: TRG_ORDERS_LOG trigger
└── report_and_views.sql      # USER1: Report block and views
```
````

---

## 📝 Notes

- All PL/SQL objects (functions, procedure, trigger, views) are owned by **USER1**.
- **USER2** has been granted the necessary object privileges to interact with the tables and execute the procedure.
- The `Orders_LOG` table is automatically populated by the trigger; no direct privileges are needed for USER2 on this table.
- For the blocking and deadlock demonstrations (Parts i & j), three separate sessions are required: one as `USER1`, one as `USER2`, and one as `Manager_User` (or `SYSTEM`) for monitoring.

```
