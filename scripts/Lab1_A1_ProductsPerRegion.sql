USE AdventureWorks2022;

SELECT 
    cr.Name AS Region,
    SUM(sod.OrderQty) AS TotalProductsSold
FROM Sales.SalesOrderDetail        sod
JOIN Sales.SalesOrderHeader        soh ON sod.SalesOrderID    = soh.SalesOrderID
JOIN Sales.Customer                c   ON soh.CustomerID      = c.CustomerID
JOIN Person.Person                 p   ON c.PersonID          = p.BusinessEntityID
JOIN Person.BusinessEntityAddress  bea ON p.BusinessEntityID  = bea.BusinessEntityID
JOIN Person.Address                a   ON bea.AddressID       = a.AddressID
JOIN Person.StateProvince          sp  ON a.StateProvinceID   = sp.StateProvinceID
JOIN Person.CountryRegion          cr  ON sp.CountryRegionCode = cr.CountryRegionCode
GROUP BY cr.Name
ORDER BY TotalProductsSold DESC;