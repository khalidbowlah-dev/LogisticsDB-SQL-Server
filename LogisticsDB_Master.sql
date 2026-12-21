-- ============================================================
-- PROJECT: Logistics Management System Database (LogisticsDB)
-- AUTHOR:  Khaled Bowllah Moussa (Student ID: 230303931)
-- DBMS:    Microsoft SQL Server (T-SQL)
-- PURPOSE: Complete Master Script (Schema, Data, Views, 10 Triggers,
--          Function, Stored Procedure, Indexes, Data Analysis & Tests)
-- ============================================================

-- ============================================================
-- SECTION 1: SAFE DATABASE RESET & INITIALIZATION
-- ============================================================
USE master;
GO

IF DB_ID('LogisticsDB') IS NOT NULL
BEGIN
    ALTER DATABASE LogisticsDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE LogisticsDB;
END;
GO

CREATE DATABASE LogisticsDB;
GO

USE LogisticsDB;
GO

-- ============================================================
-- SECTION 2: TABLE DEFINITIONS (DDL - 8 TABLES)
-- ============================================================

-- Super-type PERSONNEL and Disjoint (d) Sub-types
CREATE TABLE PERSONNEL (
    Personnel_ID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Phone VARCHAR(25) NOT NULL,
    Role VARCHAR(20) NOT NULL CHECK (Role IN ('Driver', 'Dispatcher')),
    Hire_Date DATE NOT NULL
);

CREATE TABLE DRIVER (
    Personnel_ID INT PRIMARY KEY,
    License_Class VARCHAR(20) NOT NULL,
    Expiry_Date DATE NOT NULL,
    FOREIGN KEY (Personnel_ID) REFERENCES PERSONNEL(Personnel_ID)
);

CREATE TABLE DISPATCHER (
    Personnel_ID INT PRIMARY KEY,
    Office_Location VARCHAR(100) NOT NULL,
    FOREIGN KEY (Personnel_ID) REFERENCES PERSONNEL(Personnel_ID)
);

-- Super-type HEAVY_VEHICLE and Disjoint (d) Sub-types
CREATE TABLE HEAVY_VEHICLE (
    Vehicle_ID INT PRIMARY KEY,
    Brand VARCHAR(50) NOT NULL,
    Model VARCHAR(50) NOT NULL,
    Plate_Number VARCHAR(25) UNIQUE NOT NULL,
    Status VARCHAR(30) NOT NULL CHECK (Status IN ('Available', 'In Transit', 'Maintenance'))
);

CREATE TABLE FLATBED_TRUCK (
    Vehicle_ID INT PRIMARY KEY,
    Bed_Length DECIMAL(5, 2) NOT NULL,
    FOREIGN KEY (Vehicle_ID) REFERENCES HEAVY_VEHICLE(Vehicle_ID)
);

CREATE TABLE REFRIG_TRUCK (
    Vehicle_ID INT PRIMARY KEY,
    Max_Cooling_Temp DECIMAL(5, 2) NOT NULL,
    FOREIGN KEY (Vehicle_ID) REFERENCES HEAVY_VEHICLE(Vehicle_ID)
);

-- Transaction Entity TRANSIT_ROUTE
CREATE TABLE TRANSIT_ROUTE (
    Route_ID INT PRIMARY KEY,
    Driver_ID INT NOT NULL,
    Dispatcher_ID INT NOT NULL,
    Vehicle_ID INT NOT NULL,
    Departure_Date DATE NOT NULL,
    Expected_Arrival DATE NOT NULL,
    Total_Border_Fees DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    Status VARCHAR(30) NOT NULL CHECK (Status IN ('Scheduled', 'In Progress', 'Completed', 'Delayed')),
    FOREIGN KEY (Driver_ID) REFERENCES DRIVER(Personnel_ID),
    FOREIGN KEY (Dispatcher_ID) REFERENCES DISPATCHER(Personnel_ID),
    FOREIGN KEY (Vehicle_ID) REFERENCES HEAVY_VEHICLE(Vehicle_ID)
);

-- Cargo Entity SHIPMENT_MANIFEST
CREATE TABLE SHIPMENT_MANIFEST (
    Shipment_ID INT PRIMARY KEY,
    Route_ID INT NOT NULL,
    Client_Name VARCHAR(100) NOT NULL,
    Cargo_Description VARCHAR(200) NOT NULL,
    Total_Weight_KG DECIMAL(10, 2) NOT NULL,
    Destination VARCHAR(100) NOT NULL,
    Customs_Status VARCHAR(30) NOT NULL CHECK (Customs_Status IN ('Pending', 'Cleared', 'Held')),
    FOREIGN KEY (Route_ID) REFERENCES TRANSIT_ROUTE(Route_ID)
);
GO

-- ============================================================
-- SECTION 3: SAMPLE DATA POPULATION (DML)
-- ============================================================
INSERT INTO PERSONNEL (Personnel_ID, Name, Phone, Role, Hire_Date) VALUES
(101, 'Ahmet Yilmaz',   '+90-532-111-0101', 'Driver',     '2022-03-15'),
(102, 'Mehmet Kaya',    '+90-532-111-0102', 'Driver',     '2021-07-01'),
(103, 'Omar Hassan',    '+90-532-111-0103', 'Driver',     '2023-01-10'),
(104, 'Burak Demir',    '+90-532-111-0104', 'Driver',     '2020-11-20'),
(105, 'Yusuf Ali',      '+90-532-111-0105', 'Driver',     '2024-02-05'),
(201, 'Selin Arslan',   '+90-533-222-0201', 'Dispatcher', '2021-05-12'),
(202, 'Emre Celik',     '+90-533-222-0202', 'Dispatcher', '2022-09-18'),
(203, 'Amina Farah',    '+90-533-222-0203', 'Dispatcher', '2023-06-25');

INSERT INTO DRIVER (Personnel_ID, License_Class, Expiry_Date) VALUES
(101, 'CE',  '2028-03-15'),
(102, 'CE',  '2027-07-01'),
(103, 'CE',  '2029-01-10'),
(104, 'C1E', '2027-11-20'),
(105, 'CE',  '2030-02-05');

INSERT INTO DISPATCHER (Personnel_ID, Office_Location) VALUES
(201, 'Main Port Operations Hub'),
(202, 'Central Logistics Terminal'),
(203, 'Border Customs Desk');

INSERT INTO HEAVY_VEHICLE (Vehicle_ID, Brand, Model, Plate_Number, Status) VALUES
(301, 'Sinotruk',      'HOWO TX 400', '34 LOG 101', 'Available'),
(302, 'Volvo',         'FH16 540',    '34 LOG 102', 'In Transit'),
(303, 'Mercedes-Benz', 'Actros 1848', '34 LOG 103', 'Maintenance'),
(304, 'Scania',        'R500 V8',     '34 LOG 201', 'In Transit'),
(305, 'MAN',           'TGX 18.510',  '34 LOG 202', 'Available'),
(306, 'DAF',           'XF 480',      '34 LOG 203', 'In Transit');

INSERT INTO FLATBED_TRUCK (Vehicle_ID, Bed_Length) VALUES
(301, 13.60),
(302, 13.60),
(303, 12.50);

INSERT INTO REFRIG_TRUCK (Vehicle_ID, Max_Cooling_Temp) VALUES
(304, -25.00),
(305, -20.00),
(306, -18.50);

INSERT INTO TRANSIT_ROUTE (Route_ID, Driver_ID, Dispatcher_ID, Vehicle_ID, Departure_Date, Expected_Arrival, Total_Border_Fees, Status) VALUES
(401, 101, 201, 301, '2026-10-05', '2026-10-09', 850.00,  'Completed'),
(402, 102, 201, 304, '2026-10-12', '2026-10-15', 1120.50, 'In Progress'),
(403, 103, 202, 302, '2026-10-14', '2026-10-18', 940.00,  'In Progress'),
(404, 101, 203, 305, '2026-10-20', '2026-10-23', 675.00,  'Scheduled'),
(405, 104, 202, 306, '2026-10-11', '2026-10-16', 1350.00, 'Delayed'),
(406, 105, 203, 301, '2026-10-22', '2026-10-26', 780.00,  'Scheduled');

INSERT INTO SHIPMENT_MANIFEST (Shipment_ID, Route_ID, Client_Name, Cargo_Description, Total_Weight_KG, Destination, Customs_Status) VALUES
(501, 401, 'Atlas Steel Co.',      'Structural Steel Beams',          14500.00, 'Ankara Industrial Zone', 'Cleared'),
(502, 401, 'Anatolia Builders',    'Reinforced Concrete Panels',       9200.00, 'Ankara Industrial Zone', 'Cleared'),
(503, 402, 'FreshCold Foods',      'Frozen Seafood Containers',       11800.00, 'Sofia Distribution Hub', 'Cleared'),
(504, 402, 'MedPharm Logistics',   'Temperature-Controlled Vaccines',  3400.00, 'Sofia Distribution Hub', 'Pending'),
(505, 403, 'Bosphorus Machinery',  'Excavator Hydraulic Parts',       16200.00, 'Izmir Port Terminal',    'Cleared'),
(506, 404, 'Nordic Dairy Group',   'Chilled Cheese Pallets',           8900.00, 'Thessaloniki Depot',     'Pending'),
(507, 404, 'Aegean Organics',      'Fresh Produce Crates',             6100.00, 'Thessaloniki Depot',     'Pending'),
(508, 405, 'EuroMeat Trading',     'Frozen Poultry Stock',            15400.00, 'Bucharest Cold Storage', 'Held'),
(509, 406, 'Global Solar Energy',  'Photovoltaic Panel Frames',       10500.00, 'Mersin Free Zone',       'Pending'),
(510, 406, 'Marmara Cables',       'High-Voltage Copper Reels',        8750.00, 'Mersin Free Zone',       'Pending');
GO

-- ============================================================
-- SECTION 4: VIEWS (3 VIEWS INCLUDING CALCULATED TENURE VIEW)
-- ============================================================

-- View 1: Active Route & Cargo Summary
CREATE VIEW vw_Active_Route_Summary AS
SELECT 
    tr.Route_ID,
    p_drv.Name AS Driver_Name,
    p_dsp.Name AS Dispatcher_Name,
    hv.Brand + ' ' + hv.Model AS Truck,
    hv.Plate_Number,
    tr.Departure_Date,
    tr.Expected_Arrival,
    tr.Status AS Route_Status,
    COUNT(sm.Shipment_ID) AS Total_Shipments,
    SUM(ISNULL(sm.Total_Weight_KG, 0)) AS Total_Cargo_KG
FROM TRANSIT_ROUTE tr
INNER JOIN PERSONNEL p_drv ON tr.Driver_ID = p_drv.Personnel_ID
INNER JOIN PERSONNEL p_dsp ON tr.Dispatcher_ID = p_dsp.Personnel_ID
INNER JOIN HEAVY_VEHICLE hv ON tr.Vehicle_ID = hv.Vehicle_ID
LEFT JOIN SHIPMENT_MANIFEST sm ON tr.Route_ID = sm.Route_ID
GROUP BY 
    tr.Route_ID, p_drv.Name, p_dsp.Name, hv.Brand, hv.Model, 
    hv.Plate_Number, tr.Departure_Date, tr.Expected_Arrival, tr.Status;
GO

-- View 2: Fleet Specialization Details (Flatbed vs Refrigerated)
CREATE VIEW vw_Fleet_Details AS
SELECT 
    hv.Vehicle_ID,
    hv.Brand,
    hv.Model,
    hv.Plate_Number,
    hv.Status,
    CASE 
        WHEN f.Vehicle_ID IS NOT NULL THEN 'Flatbed Truck'
        WHEN r.Vehicle_ID IS NOT NULL THEN 'Refrigerated Truck'
        ELSE 'Unclassified'
    END AS Vehicle_Type,
    f.Bed_Length,
    r.Max_Cooling_Temp
FROM HEAVY_VEHICLE hv
LEFT JOIN FLATBED_TRUCK f ON hv.Vehicle_ID = f.Vehicle_ID
LEFT JOIN REFRIG_TRUCK r ON hv.Vehicle_ID = r.Vehicle_ID;
GO

-- View 3: Personnel Experience View (Calculated Years of Service)
CREATE VIEW vw_Personnel_Tenure AS
SELECT 
    Personnel_ID,
    Name,
    Role,
    Hire_Date,
    DATEDIFF(YEAR, Hire_Date, GETDATE()) AS Years_Of_Service
FROM PERSONNEL;
GO

-- ============================================================
-- SECTION 5: TRIGGERS (10 TRIGGERS: AUTOMATION, DISJOINT & LIMITS)
-- ============================================================

-- Trigger 1: Auto-Update Vehicle Status on Route Progress/Completion
CREATE TRIGGER trg_Update_Vehicle_Status
ON TRANSIT_ROUTE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE hv
    SET hv.Status = 'In Transit'
    FROM HEAVY_VEHICLE hv
    INNER JOIN inserted i ON hv.Vehicle_ID = i.Vehicle_ID
    WHERE i.Status = 'In Progress';

    UPDATE hv
    SET hv.Status = 'Available'
    FROM HEAVY_VEHICLE hv
    INNER JOIN inserted i ON hv.Vehicle_ID = i.Vehicle_ID
    WHERE i.Status = 'Completed';
END;
GO

-- Trigger 2: Cross-Table Check - Driver License Must Not Expire Before Route Arrival
CREATE TRIGGER trg_Check_Driver_License_Validity
ON TRANSIT_ROUTE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN DRIVER d ON i.Driver_ID = d.Personnel_ID
        WHERE i.Departure_Date > d.Expiry_Date OR i.Expected_Arrival > d.Expiry_Date
    )
    BEGIN
        RAISERROR('License Violation: Assigned driver license expires before route completion.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Trigger 3: Date Constraint - Arrival Cannot Be Earlier Than Departure
CREATE TRIGGER trg_Check_Route_Dates
ON TRANSIT_ROUTE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE Expected_Arrival < Departure_Date OR Departure_Date < '2020-01-01'
    )
    BEGIN
        RAISERROR('Date Violation: Expected arrival cannot precede departure date (min departure: 2020-01-01).', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Trigger 4: Aggregate COUNT Constraint - Max 4 Shipments per Route
CREATE TRIGGER trg_Limit_Shipments_Per_Route
ON SHIPMENT_MANIFEST
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT Route_ID
        FROM SHIPMENT_MANIFEST
        WHERE Route_ID IN (SELECT DISTINCT Route_ID FROM inserted)
        GROUP BY Route_ID
        HAVING COUNT(Shipment_ID) > 4
    )
    BEGIN
        RAISERROR('Route Capacity Violation: A single transit route cannot exceed 4 shipment manifests.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Trigger 5: Aggregate SUM Constraint - Max 25,000 KG Total Cargo Weight per Route
CREATE TRIGGER trg_Limit_Route_Cargo_Weight
ON SHIPMENT_MANIFEST
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT Route_ID
        FROM SHIPMENT_MANIFEST
        WHERE Route_ID IN (SELECT DISTINCT Route_ID FROM inserted)
        GROUP BY Route_ID
        HAVING SUM(Total_Weight_KG) > 25000.00
    )
    BEGIN
        RAISERROR('Payload Limit Violation: Combined cargo weight on a route cannot exceed 25,000 kg.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Trigger 6: Financial Cost Constraint - Operating Cost Must Stay Under $5,000
-- Formula: Border Fees + (Transit Days * $450 daily truck operating cost) < $5,000
CREATE TRIGGER trg_Limit_Route_Operating_Cost
ON TRANSIT_ROUTE
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted
        WHERE (Total_Border_Fees + (DATEDIFF(DAY, Departure_Date, Expected_Arrival) * 450.00)) >= 5000.00
    )
    BEGIN
        RAISERROR('Budget Violation: Estimated route operating cost must remain under $5,000.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Triggers 7-10: EER Disjoint (d) Exclusivity Rules (INSERT & UPDATE)
CREATE TRIGGER trg_Enforce_Disjoint_Driver
ON DRIVER
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i INNER JOIN DISPATCHER d ON i.Personnel_ID = d.Personnel_ID)
    BEGIN
        RAISERROR('Disjoint Violation: A Dispatcher cannot also be registered as a Driver.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

CREATE TRIGGER trg_Enforce_Disjoint_Dispatcher
ON DISPATCHER
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i INNER JOIN DRIVER d ON i.Personnel_ID = d.Personnel_ID)
    BEGIN
        RAISERROR('Disjoint Violation: A Driver cannot also be registered as a Dispatcher.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

CREATE TRIGGER trg_Enforce_Disjoint_Flatbed
ON FLATBED_TRUCK
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i INNER JOIN REFRIG_TRUCK r ON i.Vehicle_ID = r.Vehicle_ID)
    BEGIN
        RAISERROR('Disjoint Violation: A Refrigerated Truck cannot also be a Flatbed Truck.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

CREATE TRIGGER trg_Enforce_Disjoint_Refrig
ON REFRIG_TRUCK
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i INNER JOIN FLATBED_TRUCK f ON i.Vehicle_ID = f.Vehicle_ID)
    BEGIN
        RAISERROR('Disjoint Violation: A Flatbed Truck cannot also be a Refrigerated Truck.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- ============================================================
-- SECTION 6: SCALAR FUNCTION, STORED PROCEDURE & INDEXES
-- ============================================================
CREATE FUNCTION dbo.fn_GetRouteTotalWeight (@Route_ID INT)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @TotalWeight DECIMAL(10, 2);

    SELECT @TotalWeight = ISNULL(SUM(Total_Weight_KG), 0.00)
    FROM SHIPMENT_MANIFEST
    WHERE Route_ID = @Route_ID;

    RETURN @TotalWeight;
END;
GO

CREATE PROCEDURE sp_Dispatch_Route
    @Route_ID INT,
    @Driver_ID INT,
    @Dispatcher_ID INT,
    @Vehicle_ID INT,
    @Departure_Date DATE,
    @Expected_Arrival DATE,
    @Border_Fees DECIMAL(10, 2)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (
        SELECT 1 FROM HEAVY_VEHICLE
        WHERE Vehicle_ID = @Vehicle_ID AND Status = 'Available'
    )
    BEGIN
        RAISERROR('Dispatch Failed: Selected vehicle is not currently Available.', 16, 1);
        RETURN;
    END

    INSERT INTO TRANSIT_ROUTE (
        Route_ID, Driver_ID, Dispatcher_ID, Vehicle_ID,
        Departure_Date, Expected_Arrival, Total_Border_Fees, Status
    )
    VALUES (
        @Route_ID, @Driver_ID, @Dispatcher_ID, @Vehicle_ID,
        @Departure_Date, @Expected_Arrival, @Border_Fees, 'In Progress'
    );

    PRINT 'Route dispatched successfully. Vehicle status automatically updated to In Transit.';
END;
GO

CREATE NONCLUSTERED INDEX IX_TransitRoute_Driver   ON TRANSIT_ROUTE (Driver_ID);
CREATE NONCLUSTERED INDEX IX_TransitRoute_Vehicle  ON TRANSIT_ROUTE (Vehicle_ID);
CREATE NONCLUSTERED INDEX IX_Shipment_Route        ON SHIPMENT_MANIFEST (Route_ID);
CREATE NONCLUSTERED INDEX IX_Shipment_Customs      ON SHIPMENT_MANIFEST (Customs_Status);
GO

-- ============================================================
-- SECTION 7: DATA ANALYSIS & LIVE VERIFICATION QUERIES (12 RESULTS)
-- ============================================================

-- 1. VIEW DEMO: Active Route & Cargo Summary
SELECT * FROM vw_Active_Route_Summary
ORDER BY Route_ID;

-- 2. VIEW DEMO: Fleet Specialization (Flatbed vs Refrigerated)
SELECT * FROM vw_Fleet_Details
ORDER BY Vehicle_ID;

-- 3. DATA ANALYSIS 1: Calculated View Ordered by Years of Service
SELECT * FROM vw_Personnel_Tenure
ORDER BY Years_Of_Service DESC, Hire_Date ASC;

-- 4. DATA ANALYSIS 2: Grouped Workload by Driver (Ordered by Cargo DESC)
SELECT 
    Driver_Name,
    COUNT(Route_ID) AS Total_Routes,
    SUM(Total_Shipments) AS Total_Shipments,
    SUM(Total_Cargo_KG) AS Total_Cargo_KG
FROM vw_Active_Route_Summary
GROUP BY Driver_Name
ORDER BY Total_Cargo_KG DESC;

-- 5. DATA ANALYSIS 3: Average Cargo Weight & Border Fees by Vehicle Category (ORDER BY DESC)
SELECT 
    vf.Vehicle_Type,
    CAST(AVG(sm.Total_Weight_KG) AS DECIMAL(10, 2)) AS Avg_Shipment_Weight_KG,
    CAST(AVG(tr.Total_Border_Fees) AS DECIMAL(10, 2)) AS Avg_Border_Fees_USD
FROM SHIPMENT_MANIFEST sm
INNER JOIN TRANSIT_ROUTE tr ON sm.Route_ID = tr.Route_ID
INNER JOIN vw_Fleet_Details vf ON tr.Vehicle_ID = vf.Vehicle_ID
GROUP BY vf.Vehicle_Type
ORDER BY Avg_Shipment_Weight_KG DESC;

-- 6. DATA ANALYSIS 4: Correlated Subquery (Shipments Heavier Than Their Own Vehicle Type's Average)
SELECT 
    sm.Shipment_ID,
    sm.Client_Name,
    vf.Vehicle_Type,
    sm.Total_Weight_KG
FROM SHIPMENT_MANIFEST sm
INNER JOIN TRANSIT_ROUTE tr ON sm.Route_ID = tr.Route_ID
INNER JOIN vw_Fleet_Details vf ON tr.Vehicle_ID = vf.Vehicle_ID
WHERE sm.Total_Weight_KG > (
    SELECT AVG(sm2.Total_Weight_KG)
    FROM SHIPMENT_MANIFEST sm2
    INNER JOIN TRANSIT_ROUTE tr2 ON sm2.Route_ID = tr2.Route_ID
    INNER JOIN vw_Fleet_Details vf2 ON tr2.Vehicle_ID = vf2.Vehicle_ID
    WHERE vf2.Vehicle_Type = vf.Vehicle_Type
)
ORDER BY vf.Vehicle_Type, sm.Total_Weight_KG DESC;

-- 7. DATA ANALYSIS 5: Route Border Fees vs. Number of Shipments (COUNT)
SELECT 
    tr.Route_ID,
    p.Name AS Driver_Name,
    COUNT(sm.Shipment_ID) AS Num_Shipments,
    tr.Total_Border_Fees
FROM TRANSIT_ROUTE tr
INNER JOIN PERSONNEL p ON tr.Driver_ID = p.Personnel_ID
LEFT JOIN SHIPMENT_MANIFEST sm ON tr.Route_ID = sm.Route_ID
GROUP BY tr.Route_ID, p.Name, tr.Total_Border_Fees
ORDER BY Num_Shipments DESC, tr.Total_Border_Fees DESC;

-- 8. DATA ANALYSIS 6: Ranked Total Estimated Route Cost (ORDER BY DESC)
-- Formula: Border Fees + (Transit Days * $450/day) + (Total Cargo KG * $0.05/kg)
SELECT 
    tr.Route_ID,
    vf.Vehicle_Type,
    DATEDIFF(DAY, tr.Departure_Date, tr.Expected_Arrival) AS Transit_Days,
    tr.Total_Border_Fees,
    SUM(ISNULL(sm.Total_Weight_KG, 0)) AS Total_Cargo_KG,
    CAST(
        tr.Total_Border_Fees
        + (DATEDIFF(DAY, tr.Departure_Date, tr.Expected_Arrival) * 450.00)
        + (SUM(ISNULL(sm.Total_Weight_KG, 0)) * 0.05)
    AS DECIMAL(10, 2)) AS Estimated_Total_Cost_USD
FROM TRANSIT_ROUTE tr
INNER JOIN vw_Fleet_Details vf ON tr.Vehicle_ID = vf.Vehicle_ID
LEFT JOIN SHIPMENT_MANIFEST sm ON tr.Route_ID = sm.Route_ID
GROUP BY 
    tr.Route_ID, vf.Vehicle_Type, tr.Departure_Date,
    tr.Expected_Arrival, tr.Total_Border_Fees
ORDER BY Estimated_Total_Cost_USD DESC;

-- 9. OPERATIONAL REPORT: Customs Alert (Pending or Held Cargo)
SELECT 
    sm.Shipment_ID,
    sm.Client_Name,
    sm.Cargo_Description,
    sm.Destination,
    sm.Customs_Status,
    tr.Route_ID,
    hv.Plate_Number,
    p.Name AS Driver_Name
FROM SHIPMENT_MANIFEST sm
INNER JOIN TRANSIT_ROUTE tr ON sm.Route_ID = tr.Route_ID
INNER JOIN HEAVY_VEHICLE hv ON tr.Vehicle_ID = hv.Vehicle_ID
INNER JOIN PERSONNEL p ON tr.Driver_ID = p.Personnel_ID
WHERE sm.Customs_Status IN ('Pending', 'Held')
ORDER BY sm.Customs_Status, sm.Shipment_ID;

-- 10 & 11. STORED PROCEDURE + AUTO-STATUS TRIGGER TEST
EXEC sp_Dispatch_Route 
    @Route_ID = 407,
    @Driver_ID = 105,
    @Dispatcher_ID = 201,
    @Vehicle_ID = 301,
    @Departure_Date = '2026-11-01',
    @Expected_Arrival = '2026-11-05',
    @Border_Fees = 900.00;

SELECT Vehicle_ID, Brand, Model, Status AS Status_After_Dispatch
FROM HEAVY_VEHICLE WHERE Vehicle_ID = 301;

UPDATE TRANSIT_ROUTE SET Status = 'Completed' WHERE Route_ID = 407;

SELECT Vehicle_ID, Brand, Model, Status AS Status_After_Completion
FROM HEAVY_VEHICLE WHERE Vehicle_ID = 301;

-- 12. SCALAR FUNCTION VERIFICATION
SELECT 
    Route_ID,
    Status,
    dbo.fn_GetRouteTotalWeight(Route_ID) AS Total_Cargo_KG
FROM TRANSIT_ROUTE
ORDER BY Route_ID;
GO

-- ============================================================
-- SECTION 8: TRIGGER & PROCEDURE VIOLATION TESTS
-- (Highlight any single command inside /* ... */ and press Ctrl+Shift+E)
-- ============================================================
/*
-- TEST 1 (Payload SUM Limit via UPDATE * 1.5): Pushes Route 401 over 25,000 kg -> Blocked
UPDATE SHIPMENT_MANIFEST SET Total_Weight_KG = Total_Weight_KG * 1.5 WHERE Shipment_ID = 501;

-- TEST 2 (License Expiry Trigger): Driver 102 license expires 2027-07-01 -> Blocked
INSERT INTO TRANSIT_ROUTE VALUES (408, 102, 201, 305, '2027-08-01', '2027-08-05', 800.00, 'Scheduled');

-- TEST 3 (Date Validity Trigger): Arrival earlier than departure -> Blocked
INSERT INTO TRANSIT_ROUTE VALUES (409, 101, 201, 305, '2026-12-10', '2026-12-05', 800.00, 'Scheduled');

-- TEST 4 (Budget Cap Trigger): 10 days * $450 + $1,000 fees = $5,500 >= $5,000 -> Blocked
INSERT INTO TRANSIT_ROUTE VALUES (410, 101, 201, 305, '2026-12-01', '2026-12-11', 1000.00, 'Scheduled');

-- TEST 5 (Disjoint Trigger): Dispatcher 201 cannot also be a Driver -> Blocked
INSERT INTO DRIVER (Personnel_ID, License_Class, Expiry_Date) VALUES (201, 'CE', '2029-01-01');

-- TEST 6 (Stored Procedure Availability Check): Truck 303 is in Maintenance -> Blocked
EXEC sp_Dispatch_Route 411, 101, 202, 303, '2026-11-10', '2026-11-14', 500.00;
*/
