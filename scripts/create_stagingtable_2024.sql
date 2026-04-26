USE sample_dw;
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg')
    EXEC('CREATE SCHEMA stg AUTHORIZATION dbo');
GO

IF OBJECT_ID('stg.CustomerInformation','U') IS NOT NULL
    DROP TABLE stg.CustomerInformation;
GO

CREATE TABLE stg.CustomerInformation 
(
    CustomerKey            INT             NOT NULL,
    GeographyKey           INT             NULL,
    CustomerAlternateKey   NVARCHAR(15)    NOT NULL,
    Title                  NVARCHAR(8)     NULL,
    FirstName              NVARCHAR(50)    NULL,
    MiddleName             NVARCHAR(50)    NULL,
    LastName               NVARCHAR(50)    NULL,
    NameStyle              BIT             NULL,
    BirthDate              DATE            NULL,
    MaritalStatus          NCHAR(1)        NULL,
    Suffix                 NVARCHAR(10)    NULL,
    Gender                 NVARCHAR(1)     NULL,
    EmailAddress           NVARCHAR(50)    NULL,
    YearlyIncome           MONEY           NULL,
    TotalChildren          TINYINT         NULL,
    NumberChildrenAtHome   TINYINT         NULL,
    EnglishEducation       NVARCHAR(40)    NULL,
    SpanishEducation       NVARCHAR(40)    NULL,
    FrenchEducation        NVARCHAR(40)    NULL,
    EnglishOccupation      NVARCHAR(100)   NULL,
    SpanishOccupation      NVARCHAR(100)   NULL,
    FrenchOccupation       NVARCHAR(100)   NULL,
    HouseOwnerFlag         NCHAR(1)        NULL,
    NumberCarsOwned        TINYINT         NULL,
    AddressLine1           NVARCHAR(120)   NULL,
    AddressLine2           NVARCHAR(120)   NULL,
    Phone                  NVARCHAR(20)    NULL,
    DateFirstPurchase      DATE            NULL,
    CommuteDistance        NVARCHAR(15)    NULL,
    CONSTRAINT PK_DimCustomer_CustomerKey PRIMARY KEY (CustomerKey)
);
GO

INSERT INTO stg.CustomerInformation
SELECT * FROM AdventureWorksDW2022.dbo.DimCustomer;
GO

ALTER TABLE stg.CustomerInformation
ADD City                       NVARCHAR(30) NULL,
    StateProvinceName          NVARCHAR(50) NULL,
    EnglishCountryRegionName   NVARCHAR(50) NULL;
GO

UPDATE s
SET s.City                     = g.City, 
    s.StateProvinceName        = g.StateProvinceName, 
    s.EnglishCountryRegionName = g.EnglishCountryRegionName
FROM stg.CustomerInformation AS s
INNER JOIN AdventureWorksDW2022.dbo.DimGeography AS g
    ON g.GeographyKey = s.GeographyKey;
GO

ALTER TABLE stg.CustomerInformation
ADD FullName AS (FirstName + ' ' + LastName);
GO

SELECT COUNT(*) FROM stg.CustomerInformation;