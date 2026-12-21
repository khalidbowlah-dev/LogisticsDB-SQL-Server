-- ============================================================
-- STEP 4: DATA ANALYSIS QUERIES & TRIGGER VERIFICATION TESTS
-- ============================================================
USE LogisticsDB;
GO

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
IF EXISTS (SELECT 1 FROM TRANSIT_ROUTE WHERE Route_ID = 407)
    DELETE FROM TRANSIT_ROUTE WHERE Route_ID = 407;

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
GO

-- ============================================================
-- TRIGGER & PROCEDURE VIOLATION TESTS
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
