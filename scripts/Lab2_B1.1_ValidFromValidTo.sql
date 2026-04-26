USE sample_dw;
ALTER TABLE dbo.Customers 
ADD ValidFrom DATE,
    ValidTo   DATE;
-- verify
EXEC sp_help 'dbo.Customers';