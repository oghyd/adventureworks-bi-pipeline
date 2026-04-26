USE sample_dw;

SELECT CustomerDwKey, CustomerKey, EmailAddress, MaritalStatus, 
       CountryRegion, ValidFrom, ValidTo, CurrentFlag
FROM dbo.Customers
WHERE CustomerKey IN ('AW00011000','AW00011001','AW00011002')
ORDER BY CustomerKey, CustomerDwKey;

SELECT COUNT(*) AS Total FROM dbo.Customers;