USE sample_dw;
GO

-- Clear all tables (children first because of FKs, but here we have no rows in fact yet)
DELETE FROM dbo.InternetSales;
DELETE FROM dbo.Customers;
DELETE FROM dbo.Products;
DELETE FROM dbo.Dates;

-- Reset IDENTITY counters back to 0 (so first inserted row gets key = 1)
DBCC CHECKIDENT ('dbo.Customers',     RESEED, 0);
DBCC CHECKIDENT ('dbo.Products',      RESEED, 0);
DBCC CHECKIDENT ('dbo.InternetSales', RESEED, 0);
-- dbo.Dates has no IDENTITY (uses preserved key), nothing to reset