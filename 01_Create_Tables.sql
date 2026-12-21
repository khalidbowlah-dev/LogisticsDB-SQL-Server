-- Step 1: Create and select the database
CREATE DATABASE LogisticsDB;
GO

USE LogisticsDB;
GO

-- Step 2: Super-type PERSONNEL and its Disjoint Sub-types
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

-- Step 3: Super-type HEAVY_VEHICLE and its Disjoint Sub-types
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

-- Step 4: Transaction Entity TRANSIT_ROUTE (links Driver, Dispatcher, and Heavy_Vehicle)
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

-- Step 5: SHIPMENT_MANIFEST (linked to Transit_Route)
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