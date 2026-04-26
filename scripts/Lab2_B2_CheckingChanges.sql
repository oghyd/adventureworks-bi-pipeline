USE sample_dw;

-- AW00011000 — Type 1: should be 1 row, email = 'jon24.updated@...'
SELECT CustomerDwKey, CustomerKey, FullName, EmailAddress, 
       MaritalStatus, CountryRegion, ValidFrom, ValidTo, CurrentFlag
FROM dbo.Customers WHERE CustomerKey = 'AW00011000';

-- AW00011001 — Type 2: should be 2 rows, one Australia + one France
SELECT CustomerDwKey, CustomerKey, FullName, MaritalStatus, 
       CountryRegion, ValidFrom, ValidTo, CurrentFlag
FROM dbo.Customers WHERE CustomerKey = 'AW00011001'
ORDER BY CustomerDwKey;

-- AW00011002 — Type 2: should be 2 rows, M and S
SELECT CustomerDwKey, CustomerKey, FullName, MaritalStatus, 
       CountryRegion, ValidFrom, ValidTo, CurrentFlag
FROM dbo.Customers WHERE CustomerKey = 'AW00011002'
ORDER BY CustomerDwKey;

-- Total
SELECT COUNT(*) AS TotalCustomerRows FROM dbo.Customers;
-- Expected: 18,486