USE LogisticsDB;
GO

-- ============================================================
-- 1. COMPLETE EER DISJOINT (d) TRIGGERS FOR ALL REMAINING SUB-TYPES
--    (Upgraded to AFTER INSERT, UPDATE using CREATE OR ALTER)
-- ============================================================

-- Block a Driver from also being added as a Dispatcher
CREATE OR ALTER TRIGGER trg_Enforce_Disjoint_Dispatcher
ON DISPATCHER
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN DRIVER d ON i.Personnel_ID = d.Personnel_ID
    )
    BEGIN
        RAISERROR('Disjoint Violation: A Driver cannot also be registered as a Dispatcher.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Block a Refrigerated Truck from also being added as a Flatbed Truck
CREATE OR ALTER TRIGGER trg_Enforce_Disjoint_Flatbed
ON FLATBED_TRUCK
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN REFRIG_TRUCK r ON i.Vehicle_ID = r.Vehicle_ID
    )
    BEGIN
        RAISERROR('Disjoint Violation: A Refrigerated Truck cannot also be a Flatbed Truck.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- Block a Flatbed Truck from also being added as a Refrigerated Truck
CREATE OR ALTER TRIGGER trg_Enforce_Disjoint_Refrig
ON REFRIG_TRUCK
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM inserted i
        INNER JOIN FLATBED_TRUCK f ON i.Vehicle_ID = f.Vehicle_ID
    )
    BEGIN
        RAISERROR('Disjoint Violation: A Flatbed Truck cannot also be a Refrigerated Truck.', 16, 1);
        ROLLBACK TRANSACTION;
    END
END;
GO

-- ============================================================
-- 2. SCALAR FUNCTION: Calculate Total Cargo Weight for Any Route
-- ============================================================
CREATE OR ALTER FUNCTION dbo.fn_GetRouteTotalWeight (@Route_ID INT)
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

-- ============================================================
-- 3. PERFORMANCE INDEXES (Speed up Joins and Customs Filtering)
-- ============================================================
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_TransitRoute_Driver' AND object_id = OBJECT_ID('TRANSIT_ROUTE')
)
    CREATE NONCLUSTERED INDEX IX_TransitRoute_Driver ON TRANSIT_ROUTE (Driver_ID);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_TransitRoute_Vehicle' AND object_id = OBJECT_ID('TRANSIT_ROUTE')
)
    CREATE NONCLUSTERED INDEX IX_TransitRoute_Vehicle ON TRANSIT_ROUTE (Vehicle_ID);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Shipment_Route' AND object_id = OBJECT_ID('SHIPMENT_MANIFEST')
)
    CREATE NONCLUSTERED INDEX IX_Shipment_Route ON SHIPMENT_MANIFEST (Route_ID);

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_Shipment_Customs' AND object_id = OBJECT_ID('SHIPMENT_MANIFEST')
)
    CREATE NONCLUSTERED INDEX IX_Shipment_Customs ON SHIPMENT_MANIFEST (Customs_Status);
GO

-- ============================================================
-- 4. VERIFY THE FUNCTION WORKS
-- ============================================================
SELECT 
    Route_ID,
    Status,
    dbo.fn_GetRouteTotalWeight(Route_ID) AS Total_Cargo_KG
FROM TRANSIT_ROUTE
ORDER BY Route_ID;
GO
