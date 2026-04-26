/*****************************************************************************
 *  create_DataWarehouse.sql  (v3 - matches Lab 1 schema diagram)
 *  ------------------------------------------------------------
 *  Creates the sample_dw data warehouse used in Labs 1, 2, and 3.
 *
 *  Tables (matches the schema diagram in Lab 1, Section D):
 *    Customers, Products, Dates, InternetSales
 *
 *  Database files use SQL Server's default folder (always writable).
 *  Pre-allocation applied via ALTER DATABASE MODIFY FILE.
 *
 *  Run connected to master (or with no DB selected).
 *****************************************************************************/

USE master;
GO

/*-------------------------------------------------------------
  1. Drop if exists (idempotent re-runs)
-------------------------------------------------------------*/
IF DB_ID('sample_dw') IS NOT NULL
BEGIN
    PRINT 'Dropping existing sample_dw database...';
    ALTER DATABASE sample_dw SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE sample_dw;
END
GO

/*-------------------------------------------------------------
  2. Create the database in SQL Server's default data folder
-------------------------------------------------------------*/
CREATE DATABASE sample_dw;
GO

/*-------------------------------------------------------------
  3. Pre-allocate file sizes (Lab 1 D. -- prevent autogrowth)
-------------------------------------------------------------*/
ALTER DATABASE sample_dw
MODIFY FILE (NAME = N'sample_dw',     SIZE = 200MB, FILEGROWTH = 100MB, MAXSIZE = 2GB);

ALTER DATABASE sample_dw
MODIFY FILE (NAME = N'sample_dw_log', SIZE = 100MB, FILEGROWTH = 50MB,  MAXSIZE = 1GB);
GO

/*-------------------------------------------------------------
  4. Simple recovery (DW best practice)
-------------------------------------------------------------*/
ALTER DATABASE sample_dw SET RECOVERY SIMPLE;
GO

USE sample_dw;
GO

/*=============================================================
   DIMENSION TABLES (star schema -- fully denormalized)
=============================================================*/

/*-------------------------------------------------------------
  Customers
  - CustomerDwKey : surrogate key (Method 1: IDENTITY)
  - CustomerKey   : business key from source (e.g. 'AW00011000')
  - Geography flattened in
  - CurrentFlag : 1 = active, 0 = soft-deleted (Lab 2 SCD)
  - ValidFrom / ValidTo are added in Lab 2 via ALTER TABLE
-------------------------------------------------------------*/
CREATE TABLE dbo.Customers
(
    CustomerDwKey    INT IDENTITY(1,1) NOT NULL,
    CustomerKey      NVARCHAR(15)      NOT NULL,
    FullName         NVARCHAR(101)     NULL,
    EmailAddress     NVARCHAR(50)      NULL,
    BirthDate        DATE              NULL,
    MaritalStatus    NCHAR(1)          NULL,
    Gender           NVARCHAR(1)       NULL,
    Education        NVARCHAR(40)      NULL,
    Occupation       NVARCHAR(100)     NULL,
    City             NVARCHAR(30)      NULL,
    StateProvince    NVARCHAR(50)      NULL,
    CountryRegion    NVARCHAR(50)      NULL,
    Age              AS (DATEDIFF(YEAR, BirthDate, GETDATE())),
    CurrentFlag      BIT               NOT NULL DEFAULT 1,
    CONSTRAINT PK_Customers              PRIMARY KEY (CustomerDwKey),
    CONSTRAINT UQ_Customers_BusinessKey  UNIQUE      (CustomerKey)
);
GO

/*-------------------------------------------------------------
  Products
  - ProductKey : surrogate key (Method 1: IDENTITY)
  - Snowflake hierarchy from AW (DimProduct -> Subcategory -> Category)
    is FLATTENED into single columns here.
-------------------------------------------------------------*/
CREATE TABLE dbo.Products
(
    ProductKey       INT IDENTITY(1,1) NOT NULL,
    ProductName      NVARCHAR(50)      NOT NULL,
    Color            NVARCHAR(15)      NULL,
    Size             NVARCHAR(50)      NULL,
    SubcategoryName  NVARCHAR(50)      NULL,
    CategoryName     NVARCHAR(50)      NULL,
    CONSTRAINT PK_Products PRIMARY KEY (ProductKey)
);
GO

/*-------------------------------------------------------------
  Dates
  - DateKey : surrogate key (Method 2: PRESERVED KEY -- no IDENTITY)
              Loaded directly from AW.DimDate.DateKey.
-------------------------------------------------------------*/
CREATE TABLE dbo.Dates
(
    DateKey          INT          NOT NULL,
    FullDate         DATE         NOT NULL,
    MonthNumberName  NVARCHAR(15) NULL,
    CalendarQuarter  TINYINT      NULL,
    CalendarYear     SMALLINT     NULL,
    CONSTRAINT PK_Dates PRIMARY KEY (DateKey)
);
GO


/*=============================================================
   FACT TABLE
   Facts (measures): OrderQuantity, SalesAmount, UnitPrice, DiscountAmount
=============================================================*/
CREATE TABLE dbo.InternetSales
(
    SalesId          INT IDENTITY(1,1) NOT NULL,
    CustomerDwKey    INT          NOT NULL,
    ProductKey       INT          NOT NULL,
    DateKey          INT          NOT NULL,
    OrderQuantity    SMALLINT     NULL,
    SalesAmount      MONEY        NULL,
    UnitPrice        MONEY        NULL,
    DiscountAmount   FLOAT        NULL,
    CONSTRAINT PK_InternetSales            PRIMARY KEY (SalesId),
    CONSTRAINT FK_InternetSales_Customers  FOREIGN KEY (CustomerDwKey) REFERENCES dbo.Customers(CustomerDwKey),
    CONSTRAINT FK_InternetSales_Products   FOREIGN KEY (ProductKey)    REFERENCES dbo.Products(ProductKey),
    CONSTRAINT FK_InternetSales_Dates      FOREIGN KEY (DateKey)       REFERENCES dbo.Dates(DateKey)
);
GO

PRINT '====================================================';
PRINT '  sample_dw created successfully.';
PRINT '  Tables: dbo.Customers, dbo.Products, dbo.Dates,';
PRINT '          dbo.InternetSales';
PRINT '====================================================';
GO

-- Show where SQL Server placed the files
SELECT name, physical_name, size_mb = size/128, growth_mb = growth/128
FROM sample_dw.sys.database_files;
GO
