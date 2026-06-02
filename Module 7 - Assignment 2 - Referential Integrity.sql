CREATE TABLE BuildingTypes (
    Type_Id INT PRIMARY KEY,
    Type_Name VARCHAR(255)
);

INSERT INTO BuildingTypes (Type_Id, Type_Name) VALUES
(1, 'Low to Medium-Rise Commercial'),
(2, 'High-Rise Commercial'),
(3, 'Multi-Family'),
(4, 'Industrial'),
(5, 'Mixed Use');


CREATE TABLE Buildings (
    Building_Id INT PRIMARY KEY,
    Building_Name VARCHAR(255),
    Address VARCHAR(255),
    Type_Id INT,
    FOREIGN KEY (Type_Id) REFERENCES BuildingTypes(Type_Id) ON UPDATE CASCADE
);

INSERT INTO Buildings (Building_Id, Building_Name, Address, Type_Id) VALUES
(101, 'Empire State Building', '350 5th Ave, New York, NY 10118', 2),
(102, 'Chrysler Building', '405 Lexington Ave, New York, NY 10174', 2),
(103, 'Apartment Complex A', '123 Main St, New York, NY 10001', 3),
(104, 'Factory B', '456 Industrial Rd, New York, NY 10002', 4),
(105, 'Mixed Use C', '789 Broadway, New York, NY 10003', 5);


CREATE TABLE EnergyConsumption (
    Consumption_Id INT PRIMARY KEY,
    Building_Id INT,
    Month DATE,
    Consumption_KWh DECIMAL(10, 2),
    FOREIGN KEY (Building_Id) REFERENCES Buildings(Building_Id) ON DELETE CASCADE
);

INSERT INTO EnergyConsumption (Consumption_Id, Building_Id, Month, Consumption_KWh) VALUES
(201, 101, '2023-10-01', 150000.00),
(202, 101, '2023-11-01', 160000.00),
(203, 102, '2023-10-01', 140000.00),
(204, 103, '2023-10-01', 50000.00),
(205, 104, '2023-10-01', 200000.00),
(206, 105, '2023-10-01', 100000.00);

CREATE TABLE ManagementMeetings (
    Meeting_Id INT PRIMARY KEY,
    Building_Id INT,
    Meeting_Date DATE,
    Notes TEXT,
    FOREIGN KEY (Building_Id) REFERENCES Buildings(Building_Id) ON DELETE CASCADE
);

INSERT INTO ManagementMeetings (MeetingId, BuildingId, MeetingDate, Notes) VALUES
(301, 101, '2023-11-15', 'Discussed energy efficiency improvements.'),
(302, 102, '2023-11-20', 'Review of energy consumption reports.'),
(303, 103, '2023-11-22', 'Discussed new insulation project.');

-- Demonstrating the ON UPDATE CASCADE (Combining Building Types) by updating BuildingTypes to combine Low to Medium-Rise and High-Rise Commercial

UPDATE BuildingTypes SET TypeName = 'Commercial' WHERE TypeId IN (1, 2);

SELECT * FROM BuildingTypes;

SELECT * FROM Buildings;

-- Demonstrate ON DELETE CASCADE (Deleting a Building)
DELETE FROM Buildings WHERE BuildingId = 104;

SELECT * FROM Buildings;

SELECT * FROM EnergyConsumption;
 
SELECT * from ManagementMeetings;
