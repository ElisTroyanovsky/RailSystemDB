-- ==========================================
-- 1. DATABASE CREATION
-- ==========================================
CREATE DATABASE IsraelTrainSystemDB;
GO
USE IsraelTrainSystemDB;
GO

-- ==========================================
-- 2. SCHEMA DEFINITION
-- ==========================================

-- Infrastructure: Stations
CREATE TABLE Station (
                         StationID INT IDENTITY(1,1) PRIMARY KEY,
                         Name VARCHAR(255) NOT NULL,
                         City VARCHAR(255),
                         Street VARCHAR(255),
                         HouseNum VARCHAR(50),
                         PlatformCount INT CHECK (PlatformCount > 0)
);

-- Rolling Stock: Trains
CREATE TABLE Train (
                       TrainID INT IDENTITY(1,1) PRIMARY KEY,
                       Model VARCHAR(255) NOT NULL,
                       ManufactureYear INT CHECK (ManufactureYear >= 1950)
);

-- Rolling Stock: Train Carriages (Weak Entity)
CREATE TABLE Train_Carriage (
                                TrainID INT,
                                CarriageNumber INT,
                                Type VARCHAR(100),
                                SeatCapacity INT CHECK (SeatCapacity >= 0),
                                PRIMARY KEY (TrainID, CarriageNumber),
                                FOREIGN KEY (TrainID) REFERENCES Train(TrainID) ON DELETE CASCADE
);

-- Personnel: Employees (Super-type)
CREATE TABLE Employee (
                          EmployeeID INT IDENTITY(1,1) PRIMARY KEY,
                          FirstName VARCHAR(255) NOT NULL,
                          LastName VARCHAR(255) NOT NULL,
                          JobTitle VARCHAR(100),
                          AccessLevel INT,
                          HireDate DATETIME DEFAULT GETDATE()
);

-- Personnel: Employee Phones (Multi-value attribute)
CREATE TABLE EmployeePhone (
                               EmployeeID INT,
                               PhoneNumber VARCHAR(50),
                               PRIMARY KEY (EmployeeID, PhoneNumber),
                               FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID) ON DELETE CASCADE
);

-- Personnel: Drivers (Sub-type of Employee)
CREATE TABLE Driver (
                        EmployeeID INT PRIMARY KEY,
                        LicenseNumber VARCHAR(100) UNIQUE NOT NULL,
                        LicenseExpiryDate DATE,
                        FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID) ON DELETE CASCADE
);

-- Personnel: Inspectors (Sub-type of Employee)
CREATE TABLE Inspector (
                           EmployeeID INT PRIMARY KEY,
                           TerminalDeviceID VARCHAR(100) UNIQUE NOT NULL,
                           FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID) ON DELETE CASCADE
);

-- Customers: Passengers
CREATE TABLE Passenger (
                           PassengerID INT IDENTITY(1,1) PRIMARY KEY,
                           FullName VARCHAR(255) NOT NULL,
                           Email VARCHAR(255) UNIQUE
);

-- Operations: Rides
CREATE TABLE Ride (
                      RideID INT IDENTITY(1,1) PRIMARY KEY,
                      TrainID INT NOT NULL,
                      DepartureStationID INT NOT NULL,
                      ArrivalStationID INT NOT NULL,
                      DepartureTime DATETIME NOT NULL,
                      ArrivalTime DATETIME,
                      CHECK (ArrivalTime > DepartureTime),
                      FOREIGN KEY (TrainID) REFERENCES Train(TrainID),
                      FOREIGN KEY (DepartureStationID) REFERENCES Station(StationID),
                      FOREIGN KEY (ArrivalStationID) REFERENCES Station(StationID)
);

-- Operations: Crew Assignments (N:M Relationship)
CREATE TABLE Crew_Assignment (
                                 EmployeeID INT,
                                 RideID INT,
                                 AssignmentRole VARCHAR(100),
                                 PRIMARY KEY (EmployeeID, RideID),
                                 FOREIGN KEY (EmployeeID) REFERENCES Employee(EmployeeID),
                                 FOREIGN KEY (RideID) REFERENCES Ride(RideID) ON DELETE CASCADE
);

-- Operations: Tickets (N:M Relationship)
CREATE TABLE Ticket (
                        TicketID INT IDENTITY(1,1) PRIMARY KEY,
                        PassengerID INT NOT NULL,
                        RideID INT NOT NULL,
                        SeatNumber VARCHAR(50) NOT NULL,
                        Price DECIMAL(10,2) CHECK (Price > 0),
                        PurchaseDate DATETIME DEFAULT GETDATE(),
                        FOREIGN KEY (PassengerID) REFERENCES Passenger(PassengerID),
                        FOREIGN KEY (RideID) REFERENCES Ride(RideID) ON DELETE CASCADE
);
GO

-- ==========================================
-- 3. DATA POPULATION
-- ==========================================

-- Insert 5 Stations
INSERT INTO Station (Name, City, Street, HouseNum, PlatformCount) VALUES
                                                                      ('Tel Aviv HaShalom', 'Tel Aviv', 'Derech HaShalom', '1', 4),
                                                                      ('Herzliya Railway Station', 'Herzliya', 'Ben Zion Michaeli', '2', 3),
                                                                      ('Be''er Sheva Center', 'Be''er Sheva', 'Yitzhak Ben Zvi', '1', 4),
                                                                      ('Haifa Center HaShmona', 'Haifa', 'Derech Ha''Atzmaut', '65', 3),
                                                                      ('Jerusalem Yitzhak Navon', 'Jerusalem', 'Shazar', '1', 4);

-- Insert 5 Trains
INSERT INTO Train (Model, ManufactureYear) VALUES
                                               ('Siemens Desiro HC', 2020),
                                               ('Bombardier Twindexx', 2015),
                                               ('Alstom Coradia', 2018),
                                               ('Hyundai Rotem', 2022),
                                               ('Hitachi AT300', 2019);

-- Insert 5 Train Carriages
INSERT INTO Train_Carriage (TrainID, CarriageNumber, Type, SeatCapacity) VALUES
                                                                             (1, 1, 'First Class', 40),
                                                                             (1, 2, 'Passenger', 80),
                                                                             (1, 3, 'Dining', 30),
                                                                             (2, 1, 'Passenger', 100),
                                                                             (3, 1, 'Passenger', 70);

-- Insert 11 Employees
INSERT INTO Employee (FirstName, LastName, JobTitle, AccessLevel, HireDate) VALUES
                                                                                ('Avi', 'Cohen', 'Driver', 2, '2015-05-10'),          -- ID 1
                                                                                ('Yossi', 'Levi', 'Inspector', 1, '2020-11-20'),        -- ID 2
                                                                                ('Sarah', 'Mizrachi', 'Train Manager', 3, '2010-08-15'),-- ID 3
                                                                                ('Moshe', 'Peretz', 'Driver', 2, '2018-02-01'),         -- ID 4
                                                                                ('Rachel', 'Katz', 'Inspector', 1, '2022-01-10'),       -- ID 5
                                                                                ('David', 'Ben-Gurion', 'Driver', 2, '2020-01-01'),     -- ID 6
                                                                                ('Eli', 'Ohana', 'Driver', 2, '2021-03-15'),            -- ID 7
                                                                                ('Ron', 'Levy', 'Driver', 2, '2019-11-20'),             -- ID 8
                                                                                ('Dana', 'Cohen', 'Inspector', 1, '2023-05-10'),        -- ID 9
                                                                                ('Michal', 'Golan', 'Inspector', 1, '2021-08-22'),      -- ID 10
                                                                                ('Gal', 'Friedman', 'Inspector', 1, '2022-12-01');      -- ID 11

-- Insert Employee Phones
INSERT INTO EmployeePhone (EmployeeID, PhoneNumber) VALUES
                                                        (1, '050-1112233'),
                                                        (1, '054-9998877'), -- Avi has two numbers
                                                        (2, '052-4445566'),
                                                        (3, '053-7778899'),
                                                        (4, '050-1234567');

-- Insert 5 Drivers (Linked to EmployeeIDs 1, 4, 6, 7, 8)
INSERT INTO Driver (EmployeeID, LicenseNumber, LicenseExpiryDate) VALUES
                                                                      (1, 'DRV-10045', '2028-05-10'),
                                                                      (4, 'DRV-20099', '2029-02-01'),
                                                                      (6, 'DRV-30011', '2030-01-01'),
                                                                      (7, 'DRV-30022', '2031-03-15'),
                                                                      (8, 'DRV-30033', '2029-11-20');

-- Insert 5 Inspectors (Linked to EmployeeIDs 2, 5, 9, 10, 11)
INSERT INTO Inspector (EmployeeID, TerminalDeviceID) VALUES
                                                         (2, 'TERM-5501'),
                                                         (5, 'TERM-5502'),
                                                         (9, 'TERM-5503'),
                                                         (10, 'TERM-5504'),
                                                         (11, 'TERM-5505');

-- Insert 5 Passengers
INSERT INTO Passenger (FullName, Email) VALUES
                                            ('Omer Adam', 'omera@gmail.com'),
                                            ('Noa Golan', 'noagolani@gmail.com'),
                                            ('Daniel Ohana', 'danieloo@gmail.com'),
                                            ('Maya Avraham', 'mayaavraa@gmail.com'),
                                            ('Itai Friedman', 'itai41k@gmail.com');

-- Insert 5 Rides
INSERT INTO Ride (TrainID, DepartureStationID, ArrivalStationID, DepartureTime, ArrivalTime) VALUES
                                                                                                 (1, 1, 3, '2026-03-10 08:00:00', '2026-03-10 09:30:00'),
                                                                                                 (2, 2, 1, '2026-03-10 07:30:00', '2026-03-10 07:50:00'),
                                                                                                 (3, 1, 5, '2026-03-10 10:00:00', '2026-03-10 10:45:00'),
                                                                                                 (4, 4, 1, '2026-03-10 06:00:00', '2026-03-10 07:15:00'),
                                                                                                 (5, 5, 2, '2026-03-10 12:00:00', '2026-03-10 13:00:00');

-- Insert 5 Crew Assignments
INSERT INTO Crew_Assignment (EmployeeID, RideID, AssignmentRole) VALUES
                                                                     (1, 1, 'Main Driver'),
                                                                     (2, 1, 'Ticket Inspector'),
                                                                     (3, 1, 'Train Manager'),
                                                                     (4, 2, 'Main Driver'),
                                                                     (5, 2, 'Ticket Inspector');

-- Insert 5 Tickets
INSERT INTO Ticket (PassengerID, RideID, SeatNumber, Price, PurchaseDate) VALUES
                                                                              (1, 1, 'A12', 45.50, '2026-03-01 14:00:00'),
                                                                              (2, 1, 'A13', 45.50, '2026-03-02 09:15:00'),
                                                                              (3, 2, 'B05', 18.00, '2026-03-05 18:30:00'),
                                                                              (4, 3, 'C22', 30.00, '2026-03-08 11:00:00'),
                                                                              (5, 4, 'D01', 35.50, '2026-03-09 08:45:00');
GO

-- ==========================================
-- 4. DATA MANIPULATION (UPDATE & DELETE)
-- ==========================================

-- Insert a temporary passenger for manipulation demonstration
INSERT INTO Passenger (FullName, Email)
VALUES (' Eitan Vodolaz', 'vodolaz@gmail.com');

-- Update ticket prices by adding 5 for early purchases
UPDATE Ticket
SET Price = Price + 5
WHERE PurchaseDate < '2026-03-05';

-- Delete the temporary passenger safely
DELETE FROM Passenger
WHERE Email = 'vodolaz@gmail.com';
GO

-- ==========================================
-- 5. ADVANCED OBJECTS (VIEWS, FUNCTIONS, PROCEDURES)
-- ==========================================

-- Creates a comprehensive view of the ride schedule including train models and station names
CREATE VIEW RideScheduleView AS
SELECT
    R.RideID,
    T.Model AS TrainModel,
    S_Dep.Name AS Departure,
    S_Arr.Name AS Arrival,
    R.DepartureTime,
    R.ArrivalTime
FROM Ride R
         JOIN Train T ON R.TrainID = T.TrainID
         JOIN Station S_Dep ON R.DepartureStationID = S_Dep.StationID
         JOIN Station S_Arr ON R.ArrivalStationID = S_Arr.StationID;
GO

-- Creates a function to calculate the total revenue generated by a specific ride ID
CREATE FUNCTION GetRideRevenue (@RideID INT)
    RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Total DECIMAL(10,2);
    SELECT @Total = SUM(Price) FROM Ticket WHERE RideID = @RideID;
    RETURN ISNULL(@Total, 0);
END;
GO

-- Procedure containing a transaction that safely registers a passenger and issues a ticket
CREATE PROCEDURE SellTicketTransaction
    @FullName VARCHAR(255),
    @Email VARCHAR(255),
    @RideID INT,
    @SeatNumber VARCHAR(50),
    @Price DECIMAL(10,2)
AS
BEGIN
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @NewPassengerID INT;

        INSERT INTO Passenger (FullName, Email)
        VALUES (@FullName, @Email);

        SET @NewPassengerID = SCOPE_IDENTITY();

        INSERT INTO Ticket (PassengerID, RideID, SeatNumber, Price)
        VALUES (@NewPassengerID, @RideID, @SeatNumber, @Price);

        COMMIT TRANSACTION;
        PRINT 'Success: Passenger added and ticket sold!';
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        PRINT 'Error: Transaction declined.';
        THROW;
    END CATCH
END;
GO

-- ==========================================
-- 6. DATA RETRIEVAL (QUERIES / SELECTS)
-- ==========================================

-- Retrieves the top 3 most profitable departure and arrival station pairs based on ticket sales
SELECT TOP 3
    S_Dep.Name AS DepartureStation,
    S_Arr.Name AS ArrivalStation,
    SUM(T.Price) AS TotalRevenue,
    COUNT(T.TicketID) AS TicketsSold
FROM Ticket T
         JOIN Ride R ON T.RideID = R.RideID
         JOIN Station S_Dep ON R.DepartureStationID = S_Dep.StationID
         JOIN Station S_Arr ON R.ArrivalStationID = S_Arr.StationID
GROUP BY S_Dep.Name, S_Arr.Name
ORDER BY TotalRevenue DESC;

-- Finds passengers who paid more than the overall average ticket price across the system
SELECT
    P.FullName,
    P.Email,
    T.SeatNumber,
    T.Price
FROM Passenger P
         JOIN Ticket T ON P.PassengerID = T.PassengerID
WHERE T.Price > (SELECT AVG(Price) FROM Ticket)
ORDER BY T.Price DESC;

-- Calculates daily revenue and filters only for days where total revenue exceeds 40
SELECT
    CONVERT(DATE, PurchaseDate) AS SaleDate,
    SUM(Price) AS DailyRevenue,
    COUNT(*) AS TicketsCount
FROM Ticket
GROUP BY CONVERT(DATE, PurchaseDate)
HAVING SUM(Price) > 40
ORDER BY SaleDate;

-- Lists all stations and the count of departing rides from each, including stations with no rides
SELECT
    S.Name AS StationName,
    COUNT(R.RideID) AS DepartingRidesCount
FROM Station S
         LEFT JOIN Ride R ON S.StationID = R.DepartureStationID
GROUP BY S.Name
ORDER BY DepartingRidesCount ASC;

-- Identifies unique passengers whose ticket price is strictly greater than all ticket prices for Ride 2
SELECT DISTINCT
    P.FullName,
    P.Email
FROM Passenger P
         JOIN Ticket T ON P.PassengerID = T.PassengerID
WHERE T.Price > ALL (
    SELECT Price
    FROM Ticket
    WHERE RideID = 2
);

-- Shows the maximum ticket price paid by each passenger using a correlated subquery
SELECT P.FullName, T1.Price AS MaxTicketPrice
FROM Passenger P
         JOIN Ticket T1 ON P.PassengerID = T1.PassengerID
WHERE T1.Price = (
    SELECT MAX(Price)
    FROM Ticket T2
    WHERE T2.PassengerID = T1.PassengerID
);

-- Finds pairs of rides that share the exact same departure station using a self join
SELECT
    R1.RideID AS Ride_A,
    R2.RideID AS Ride_B,
    S.Name AS SharedDepartureStation
FROM Ride R1
         JOIN Ride R2 ON R1.DepartureStationID = R2.DepartureStationID AND R1.RideID < R2.RideID
         JOIN Station S ON R1.DepartureStationID = S.StationID;

-- Retrieves rides that either depart within a specific date range or lack an arrival time
SELECT RideID, DepartureTime, ArrivalTime
FROM Ride
WHERE (DepartureTime BETWEEN '2026-03-01' AND '2026-03-31')
   OR ArrivalTime IS NULL;

-- Tests the previously created GetRideRevenue function
SELECT dbo.GetRideRevenue(1) AS TotalForRide1;

-- Tests the previously created stored procedure and transaction
EXEC SellTicketTransaction 'Ben Cohen', 'ben@gmail.com', 1, 'F12', 50.00;


