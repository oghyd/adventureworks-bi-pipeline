USE sample_dw;

INSERT INTO dbo.InternetSales 
  (CustomerDwKey, ProductKey, DateKey, OrderQuantity, SalesAmount, UnitPrice, DiscountAmount)
SELECT C.CustomerDwKey, FIS.ProductKey, FIS.OrderDateKey,
       FIS.OrderQuantity, FIS.SalesAmount, FIS.UnitPrice, FIS.DiscountAmount
FROM AdventureWorksDW2022.dbo.FactInternetSales AS FIS 
INNER JOIN AdventureWorksDW2022.dbo.DimCustomer AS Cust 
    ON FIS.CustomerKey = Cust.CustomerKey 
INNER JOIN sample_dw.dbo.Customers AS C
    ON C.CustomerKey = Cust.CustomerAlternateKey COLLATE French_CI_AS
WHERE C.ValidTo IS NULL;  -- only join to current customer rows

SELECT COUNT(*) AS InternetSalesRows FROM dbo.InternetSales;