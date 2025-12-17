/* ========= 1) Create DB ========= */
IF DB_ID('EnergyDB') IS NULL
    CREATE DATABASE EnergyDB;
GO
USE EnergyDB;
GO

/* ========= 2) Drop tables if exist (rerun safe) ========= */
IF OBJECT_ID('dbo.Households','U') IS NOT NULL DROP TABLE dbo.Households;
IF OBJECT_ID('dbo.TariffPlans','U') IS NOT NULL DROP TABLE dbo.TariffPlans;
IF OBJECT_ID('dbo.Regions','U') IS NOT NULL DROP TABLE dbo.Regions;
GO

/* ========= 3) Create tables ========= */
CREATE TABLE dbo.Regions (
    RegionID   INT         NOT NULL PRIMARY KEY,
    RegionName NVARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE dbo.TariffPlans (
    TariffID   INT           NOT NULL PRIMARY KEY,
    PlanName   NVARCHAR(50)  NOT NULL,
    Rate_EUR   DECIMAL(10,4) NOT NULL,   -- cost per kWh
    Currency   CHAR(3)       NOT NULL DEFAULT 'EUR'
);

CREATE TABLE dbo.Households (
    HouseholdID   INT          NOT NULL PRIMARY KEY,
    HouseholdType NVARCHAR(30) NOT NULL,     -- Apartment / House / Villa ...
    RegionID      INT          NOT NULL,
    TariffID      INT          NOT NULL,
    CONSTRAINT FK_Households_Regions
        FOREIGN KEY (RegionID) REFERENCES dbo.Regions(RegionID),
    CONSTRAINT FK_Households_Tariffs
        FOREIGN KEY (TariffID) REFERENCES dbo.TariffPlans(TariffID)
);
GO

/* ========= 4) Insert sample data ========= */
INSERT INTO dbo.Regions (RegionID, RegionName) VALUES
(1, N'North'),
(2, N'South'),
(3, N'East'),
(4, N'West'),
(5, N'Central');

INSERT INTO dbo.TariffPlans (TariffID, PlanName, Rate_EUR, Currency) VALUES
(1, N'Standard', 0.2300, 'EUR'),
(2, N'Economy',  0.1800, 'EUR'),
(3, N'Premium',  0.3000, 'EUR');

/* 50 households: simple but enough for Top10 + slicers */
;WITH n AS (
    SELECT TOP (50) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS HouseholdID
    FROM sys.all_objects
)
INSERT INTO dbo.Households (HouseholdID, HouseholdType, RegionID, TariffID)
SELECT
    HouseholdID,
    CASE
        WHEN HouseholdID % 3 = 0 THEN N'Apartment'
        WHEN HouseholdID % 3 = 1 THEN N'House'
        ELSE N'Villa'
    END AS HouseholdType,
    ((HouseholdID - 1) % 5) + 1 AS RegionID,
    CASE
        WHEN HouseholdID % 3 = 0 THEN 2
        WHEN HouseholdID % 3 = 1 THEN 1
        ELSE 3
    END AS TariffID
FROM n;
GO


use EnergyDB
SELECT  * FROM dbo.Regions;
SELECT  * FROM dbo.TariffPlans;
SELECT  * FROM dbo.Households;
GO

USE EnergyDB;
GO

-- لو عايز تصفر وتعيد تعبئة (اختياري)
 TRUNCATE TABLE dbo.Households;

;WITH n AS (
    SELECT TOP (50) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS HouseholdID
    FROM sys.all_objects
)
INSERT INTO dbo.Households (HouseholdID, HouseholdType, RegionID, TariffID)
SELECT
    HouseholdID,
    CASE (HouseholdID % 3)
        WHEN 0 THEN 'Apartment'
        WHEN 1 THEN 'House'
        ELSE 'Villa'
    END AS HouseholdType,
    ((HouseholdID - 1) % 5) + 1 AS RegionID,   -- 1..5
    ((HouseholdID - 1) % 3) + 1 AS TariffID    -- 1..3
FROM n;
GO

SELECT * FROM dbo.Households ORDER BY HouseholdID;


CREATE TABLE FactConsumption (
    FactID INT IDENTITY PRIMARY KEY,
    HouseholdID INT,
    RegionID INT,
    TariffID INT,
    Consumption_kWh FLOAT,
    ConsumptionDate DATE
);
INSERT INTO FactConsumption (HouseholdID, RegionID, TariffID, Consumption_kWh, ConsumptionDate)
SELECT
    h.HouseholdID,
    h.RegionID,
    h.TariffID,
    f.Consumption_kWh,
    f.[Date]
FROM RawConsumption f
JOIN Households h
    ON h.HouseholdID = (ABS(CHECKSUM(f.[Date])) % 50) + 1;



