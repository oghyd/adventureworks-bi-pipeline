USE sample_dw;
GO

INSERT INTO dbo.Customers 
(CustomerKey, FullName,
 EmailAddress, BirthDate, MaritalStatus, 
 Gender, Education, Occupation,
 City, StateProvince, CountryRegion) 
SELECT
 C.CustomerAlternateKey,
 COALESCE(C.FirstName+' ','') + COALESCE(C.LastName,'') AS FullName, 
 C.EmailAddress, C.BirthDate, C.MaritalStatus,
 C.Gender, C.EnglishEducation, C.EnglishOccupation, 
 G.City, G.StateProvinceName, G.EnglishCountryRegionName
FROM AdventureWorksDW2022.dbo.DimCustomer AS C
INNER JOIN AdventureWorksDW2022.dbo.DimGeography AS G 
ON C.GeographyKey = G.GeographyKey;