/*
    Gym Management Database
    SQL Server (T-SQL)
    Fictional sample data for learning and portfolio use.
*/
IF DB_ID(N'GymManagementDB') IS NULL
    CREATE DATABASE GymManagementDB;
GO
USE GymManagementDB;
GO

DROP TABLE IF EXISTS TrainingSessions;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Subscriptions;
DROP TABLE IF EXISTS MembershipPlans;
DROP TABLE IF EXISTS Trainers;
DROP TABLE IF EXISTS Members;
GO

CREATE TABLE Members (
    MemberID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NULL,
    Email NVARCHAR(120) NULL UNIQUE,
    JoinDate DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE)
);

CREATE TABLE Trainers (
    TrainerID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Specialization NVARCHAR(80) NOT NULL,
    Phone NVARCHAR(20) NULL
);

CREATE TABLE MembershipPlans (
    PlanID INT IDENTITY(1,1) PRIMARY KEY,
    PlanName NVARCHAR(60) NOT NULL UNIQUE,
    DurationMonths INT NOT NULL CHECK (DurationMonths > 0),
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0)
);

CREATE TABLE Subscriptions (
    SubscriptionID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID INT NOT NULL,
    PlanID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    SubscriptionStatus NVARCHAR(20) NOT NULL DEFAULT 'Active'
        CHECK (SubscriptionStatus IN ('Active','Expired','Cancelled')),
    CONSTRAINT CK_Subscriptions_Dates CHECK (EndDate >= StartDate),
    CONSTRAINT FK_Subscriptions_Members FOREIGN KEY (MemberID)
        REFERENCES Members(MemberID),
    CONSTRAINT FK_Subscriptions_Plans FOREIGN KEY (PlanID)
        REFERENCES MembershipPlans(PlanID)
);

CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriptionID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    PaymentMethod NVARCHAR(20) NOT NULL
        CHECK (PaymentMethod IN ('Cash','Card','Transfer')),
    PaymentStatus NVARCHAR(20) NOT NULL DEFAULT 'Paid'
        CHECK (PaymentStatus IN ('Paid','Pending','Refunded')),
    CONSTRAINT FK_Payments_Subscriptions FOREIGN KEY (SubscriptionID)
        REFERENCES Subscriptions(SubscriptionID)
);

CREATE TABLE TrainingSessions (
    SessionID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID INT NOT NULL,
    TrainerID INT NOT NULL,
    SessionDate DATETIME2 NOT NULL,
    SessionType NVARCHAR(60) NOT NULL,
    DurationMinutes INT NOT NULL CHECK (DurationMinutes > 0),
    SessionStatus NVARCHAR(20) NOT NULL DEFAULT 'Scheduled'
        CHECK (SessionStatus IN ('Scheduled','Completed','Cancelled')),
    CONSTRAINT FK_TrainingSessions_Members FOREIGN KEY (MemberID)
        REFERENCES Members(MemberID),
    CONSTRAINT FK_TrainingSessions_Trainers FOREIGN KEY (TrainerID)
        REFERENCES Trainers(TrainerID)
);
GO

INSERT INTO Members (FullName, Phone, Email, JoinDate) VALUES
(N'Ahmed Ali',N'01020000001',N'ahmed.member@example.com','2026-09-01'),
(N'Mariam Hassan',N'01020000002',N'mariam.member@example.com','2026-09-05'),
(N'Omar Samy',N'01020000003',N'omar.member@example.com','2026-10-10'),
(N'Nour Adel',N'01020000004',N'nour.member@example.com','2026-10-15');

INSERT INTO Trainers (FullName, Specialization, Phone) VALUES
(N'Khaled Mostafa',N'Strength Training',N'01030000001'),
(N'Salma Tarek',N'Fitness',N'01030000002'),
(N'Mahmoud Hany',N'Cardio',N'01030000003');

INSERT INTO MembershipPlans (PlanName, DurationMonths, Price) VALUES
(N'One Month',1,500.00),
(N'Three Months',3,1350.00),
(N'Six Months',6,2400.00);

INSERT INTO Subscriptions (MemberID, PlanID, StartDate, EndDate, SubscriptionStatus) VALUES
(1,2,'2026-09-01','2026-11-30','Expired'),
(2,1,'2026-12-01','2026-12-31','Active'),
(3,3,'2026-10-10','2027-04-09','Active'),
(4,1,'2026-10-15','2026-11-14','Expired');

INSERT INTO Payments (SubscriptionID, PaymentDate, Amount, PaymentMethod, PaymentStatus) VALUES
(1,'2026-09-01',1350.00,'Cash','Paid'),
(2,'2026-12-01',500.00,'Card','Paid'),
(3,'2026-10-10',2400.00,'Transfer','Paid'),
(4,'2026-10-15',500.00,'Cash','Paid');

INSERT INTO TrainingSessions
(MemberID, TrainerID, SessionDate, SessionType, DurationMinutes, SessionStatus) VALUES
(1,1,'2026-11-20T17:00:00',N'Strength',60,'Completed'),
(2,2,'2026-12-05T18:00:00',N'Fitness',45,'Scheduled'),
(3,3,'2026-12-06T16:30:00',N'Cardio',30,'Scheduled'),
(4,2,'2026-11-10T19:00:00',N'Fitness',45,'Completed');
GO

-- 1. List members and their subscription details.
SELECT m.FullName, p.PlanName, s.StartDate, s.EndDate, s.SubscriptionStatus
FROM Members AS m
JOIN Subscriptions AS s ON s.MemberID = m.MemberID
JOIN MembershipPlans AS p ON p.PlanID = s.PlanID
ORDER BY m.FullName;

-- 2. Show all payments with member names.
SELECT m.FullName, pay.PaymentDate, pay.Amount, pay.PaymentMethod, pay.PaymentStatus
FROM Payments AS pay
JOIN Subscriptions AS s ON s.SubscriptionID = pay.SubscriptionID
JOIN Members AS m ON m.MemberID = s.MemberID
ORDER BY pay.PaymentDate DESC;

-- 3. Count active subscriptions.
SELECT COUNT(*) AS ActiveSubscriptions
FROM Subscriptions
WHERE SubscriptionStatus = 'Active';

-- 4. Total paid amount by payment method.
SELECT PaymentMethod, SUM(Amount) AS TotalPaid
FROM Payments
WHERE PaymentStatus = 'Paid'
GROUP BY PaymentMethod;

-- 5. Training schedule with trainer and member.
SELECT ts.SessionDate, m.FullName AS MemberName,
       t.FullName AS TrainerName, ts.SessionType,
       ts.DurationMinutes, ts.SessionStatus
FROM TrainingSessions AS ts
JOIN Members AS m ON m.MemberID = ts.MemberID
JOIN Trainers AS t ON t.TrainerID = ts.TrainerID
ORDER BY ts.SessionDate;
GO
