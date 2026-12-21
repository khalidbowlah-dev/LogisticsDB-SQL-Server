# LogisticsDB — Commercial Freight & Fleet Management System

A normalized relational database built in **Microsoft SQL Server (T-SQL)** for managing commercial freight operations, personnel specializations, heavy fleet assignments, transit routes, and customs cargo manifests.

## Architecture & Database Objects
Designed in **Third Normal Form (3NF)** from an Extended Entity-Relationship (EER) schema, the database enforces operational and structural integrity directly at the database layer:

- **8 Normalized Tables:** `PERSONNEL`, `DRIVER`, `DISPATCHER`, `HEAVY_VEHICLE`, `FLATBED_TRUCK`, `REFRIG_TRUCK`, `TRANSIT_ROUTE`, and `SHIPMENT_MANIFEST` (with two disjoint `(d)` specializations).
- **10 Triggers (`AFTER INSERT, UPDATE`):**
  - Automatic vehicle status transitions (`In Transit` / `Available`) via `trg_Update_Vehicle_Status`
  - Driver license expiration validation & route date verification
  - Multi-row route capacity limits (max **4 shipments** and max **25,000 kg** cargo weight per route)
  - Operating budget cap (blocks routes with border fees + `$450/day` reaching `$5,000+`)
  - 4 EER disjoint exclusivity triggers preventing cross-registration between `DRIVER`/`DISPATCHER` and `FLATBED_TRUCK`/`REFRIG_TRUCK`
- **3 Views:** `vw_Active_Route_Summary`, `vw_Fleet_Details`, and `vw_Personnel_Tenure`
- **1 Stored Procedure:** `sp_Dispatch_Route` (verifies truck availability before dispatch)
- **1 Scalar Function:** `dbo.fn_GetRouteTotalWeight` (computes total cargo weight per route)
- **4 Nonclustered Indexes:** Placed on `Driver_ID`, `Vehicle_ID`, `Route_ID`, and `Customs_Status` to optimize joins and customs filtering

## Repository Contents

| File | Description |
| :--- | :--- |
| `LogisticsDB_Master.sql` | Single master script that resets, builds, populates, and tests the entire database in one run |
| `01_Create_Tables.sql` | Database creation and DDL table definitions with PK/FK, `UNIQUE`, and `CHECK` constraints |
| `02_Insert_Data.sql` | Initial sample dataset across all 8 tables |
| `03_Views_Triggers_Procedures.sql` | All 3 views, 10 triggers, and the `sp_Dispatch_Route` stored procedure |
| `04_Demo_Queries.sql` | Analytical queries (driver workload, correlated subquery, customs alerts, route cost ranking) and rollback tests |
| `05_Functions_Indexes_Constraints.sql` | Scalar function, disjoint trigger sync, nonclustered indexes, and verification query |
| `LogisticsDB_EER.pdf` | Complete EER diagram (entities, 26 attributes, disjoint specializations, `1:N` relationships) |
| `logistics_final_report (2).pdf` | Full 4-page technical report covering schema design, query results, and engineering challenges |

## How to Run

### Quick Run (Recommended)
1. Open `LogisticsDB_Master.sql` in **SSMS** or **VS Code** (with the MSSQL extension).
2. Connect to your SQL Server instance (e.g., `localhost\SQLEXPRESS`) and execute the script.
3. The script cleanly resets `LogisticsDB`, creates all objects, loads sample data, and outputs all 12 analytical and dispatch verification result sets.

### Step-by-Step Execution
Run scripts `01_Create_Tables.sql` through `05_Functions_Indexes_Constraints.sql` in numerical order.

## Author
**Khaled Bowllah Moussa**  
Department of Computer Engineering — Istanbul Arel University
