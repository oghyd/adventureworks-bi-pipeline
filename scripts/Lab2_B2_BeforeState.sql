USE sample_dw;

-- Snapshot the 3 customers we're about to modify
SELECT CustomerDwKey, CustomerKey, FullName, EmailAddress, 
       MaritalStatus, CountryRegion, ValidFrom, ValidTo, CurrentFlag
FROM dbo.Customers 
WHERE CustomerKey IN ('AW00011000', 'AW00011001', 'AW00011002')
ORDER BY CustomerKey;