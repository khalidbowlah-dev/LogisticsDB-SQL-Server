-- ============================================================
-- STEP 3: VIEWS (3), TRIGGERS (10) & STORED PROCEDURE (1)
-- ============================================================
USE LogisticsDB;
GO

-- View 1: Active Route & Cargo Summary
CREATE OR ALTER VIEW vw_Active_Route_Summary AS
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
CREATE OR ALTER VIEW vw_Fleet_Details AS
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
CREATE OR ALTER VIEW vw_Personnel_Tenure AS
SELECT 
    Personnel_ID,
    Name,
    Role,
    Hire_Date,
    DATEDIFF(YEAR, Hire_Date, GETDATE()) AS Years_Of_Service
FROM PERSONNEL;
GO

-- Trigger 1: Auto-Update Vehicle Status on Route Progress/Completion
CREATE OR ALTER TRIGGER trg_Update_Vehicle_Status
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

-- Trigger 2: Driver License Must Not Expire Before Route Arrival
CREATE OR ALTER TRIGGER trg_Check_Driver_License_Validity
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

-- Trigger 3: Arrival Cannot Be Earlier Than Departure
CREATE OR ALTER TRIGGER trg_Check_Route_Dates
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

-- Trigger 4: Max 4 Shipments per Route (COUNT)
CREATE OR ALTER TRIGGER trg_Limit_Shipments_Per_Route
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

-- Trigger 5: Max 25,000 KG Total Cargo Weight per Route (SUM)
CREATE OR ALTER TRIGGER trg_Limit_Route_Cargo_Weight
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

-- Trigger 6: Operating Cost Cap Under $5,000
CREATE OR ALTER TRIGGER trg_Limit_Route_Operating_Cost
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
CREATE OR ALTER TRIGGER trg_Enforce_Disjoint_Driver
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

CREATE OR ALTER TRIGGER trg_Enforce_Disjoint_Dispatcher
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

CREATE OR ALTER TRIGGER trg_Enforce_Disjoint_Flatbed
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

CREATE OR ALTER TRIGGER trg_Enforce_Disjoint_Refrig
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

-- Stored Procedure: Dispatch Route with Availability Validation
CREATE OR ALTER PROCEDURE sp_Dispatch_Route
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
