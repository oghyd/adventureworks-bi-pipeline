USE AdventureWorksDW2022;

-- total rows from all 12 currency files
SELECT COUNT(*) AS TotalRows FROM dbo.NewFactCurrencyRate;

-- rows for VEB specifically
SELECT COUNT(*) AS VEB_Rows
FROM dbo.NewFactCurrencyRate fc
JOIN dbo.DimCurrency dc ON fc.CurrencyKey = dc.CurrencyKey
WHERE dc.CurrencyAlternateKey = 'VEB';