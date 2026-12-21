USE LogisticsDB;
GO

-- 1. Insert PERSONNEL (5 Drivers + 3 Dispatchers)
INSERT INTO PERSONNEL (Personnel_ID, Name, Phone, Role, Hire_Date) VALUES
(101, 'Ahmet Yilmaz',   '+90-532-111-0101', 'Driver',     '2022-03-15'),
(102, 'Mehmet Kaya',    '+90-532-111-0102', 'Driver',     '2021-07-01'),
(103, 'Omar Hassan',    '+90-532-111-0103', 'Driver',     '2023-01-10'),
(104, 'Burak Demir',    '+90-532-111-0104', 'Driver',     '2020-11-20'),
(105, 'Yusuf Ali',      '+90-532-111-0105', 'Driver',     '2024-02-05'),
(201, 'Selin Arslan',   '+90-533-222-0201', 'Dispatcher', '2021-05-12'),
(202, 'Emre Celik',     '+90-533-222-0202', 'Dispatcher', '2022-09-18'),
(203, 'Amina Farah',    '+90-533-222-0203', 'Dispatcher', '2023-06-25');

-- 2. Insert Disjoint Sub-types: DRIVER and DISPATCHER
INSERT INTO DRIVER (Personnel_ID, License_Class, Expiry_Date) VALUES
(101, 'CE', '2028-03-15'),
(102, 'CE', '2027-07-01'),
(103, 'CE', '2029-01-10'),
(104, 'C1E', '2027-11-20'),
(105, 'CE', '2030-02-05');

INSERT INTO DISPATCHER (Personnel_ID, Office_Location) VALUES
(201, 'Main Port Operations Hub'),
(202, 'Central Logistics Terminal'),
(203, 'Border Customs Desk');

-- 3. Insert HEAVY_VEHICLE (3 Flatbeds + 3 Refrigerated Trucks)
INSERT INTO HEAVY_VEHICLE (Vehicle_ID, Brand, Model, Plate_Number, Status) VALUES
(301, 'Sinotruk',      'HOWO TX 400', '34 LOG 101', 'Available'),
(302, 'Volvo',         'FH16 540',    '34 LOG 102', 'In Transit'),
(303, 'Mercedes-Benz', 'Actros 1848', '34 LOG 103', 'Maintenance'),
(304, 'Scania',        'R500 V8',     '34 LOG 201', 'In Transit'),
(305, 'MAN',           'TGX 18.510',  '34 LOG 202', 'Available'),
(306, 'DAF',           'XF 480',      '34 LOG 203', 'In Transit');

-- 4. Insert Disjoint Sub-types: FLATBED_TRUCK and REFRIG_TRUCK
INSERT INTO FLATBED_TRUCK (Vehicle_ID, Bed_Length) VALUES
(301, 13.60),
(302, 13.60),
(303, 12.50);

INSERT INTO REFRIG_TRUCK (Vehicle_ID, Max_Cooling_Temp) VALUES
(304, -25.00),
(305, -20.00),
(306, -18.50);

-- 5. Insert TRANSIT_ROUTE (demonstrates 1:N relationships)
INSERT INTO TRANSIT_ROUTE (Route_ID, Driver_ID, Dispatcher_ID, Vehicle_ID, Departure_Date, Expected_Arrival, Total_Border_Fees, Status) VALUES
(401, 101, 201, 301, '2026-10-05', '2026-10-09', 850.00,  'Completed'),
(402, 102, 201, 304, '2026-10-12', '2026-10-15', 1120.50, 'In Progress'),
(403, 103, 202, 302, '2026-10-14', '2026-10-18', 940.00,  'In Progress'),
(404, 101, 203, 305, '2026-10-20', '2026-10-23', 675.00,  'Scheduled'),
(405, 104, 202, 306, '2026-10-11', '2026-10-16', 1350.00, 'Delayed'),
(406, 105, 203, 301, '2026-10-22', '2026-10-26', 780.00,  'Scheduled');

-- 6. Insert SHIPMENT_MANIFEST (multiple manifests per route for 1:N cargo consolidation)
INSERT INTO SHIPMENT_MANIFEST (Shipment_ID, Route_ID, Client_Name, Cargo_Description, Total_Weight_KG, Destination, Customs_Status) VALUES
(501, 401, 'Atlas Steel Co.',      'Structural Steel Beams',       14500.00, 'Ankara Industrial Zone', 'Cleared'),
(502, 401, 'Anatolia Builders',    'Reinforced Concrete Panels',    9200.00, 'Ankara Industrial Zone', 'Cleared'),
(503, 402, 'FreshCold Foods',      'Frozen Seafood Containers',    11800.00, 'Sofia Distribution Hub', 'Cleared'),
(504, 402, 'MedPharm Logistics',   'Temperature-Controlled Vaccines', 3400.00, 'Sofia Distribution Hub', 'Pending'),
(505, 403, 'Bosphorus Machinery',  'Excavator Hydraulic Parts',    16200.00, 'Izmir Port Terminal',    'Cleared'),
(506, 404, 'Nordic Dairy Group',   'Chilled Cheese Pallets',        8900.00, 'Thessaloniki Depot',     'Pending'),
(507, 404, 'Aegean Organics',      'Fresh Produce Crates',          6100.00, 'Thessaloniki Depot',     'Pending'),
(508, 405, 'EuroMeat Trading',     'Frozen Poultry Stock',         15400.00, 'Bucharest Cold Storage', 'Held'),
(509, 406, 'Global Solar Energy',  'Photovoltaic Panel Frames',    10500.00, 'Mersin Free Zone',       'Pending'),
(510, 406, 'Marmara Cables',       'High-Voltage Copper Reels',     8750.00, 'Mersin Free Zone',       'Pending');
GO